//! The core for the Light Phone tool (`tool/`): LightOS tools are Kotlin only and may not use
//! reflection, so no JNA/UniFFI. Three JNI calls: `open`, `call` (a method name and JSON
//! arguments, JSON back: `{"ok": …}` or `{"error": "<code>"}`) and `stream`/`stop` (events as
//! JSON to a Kotlin listener while the tool is open). Bytes (IDs) travel as hex.
//!
//! Text only for now: attachments come through as their kind ("photo", "voice"…).

use std::sync::{Arc, Mutex, OnceLock};

use core_api::{ChatMessage, ContactState, CoreError, Event, Platform, SiegelCore, Status};
use serde_json::{Value, json};
use tokio::runtime::Runtime;

fn rt() -> &'static Runtime {
    static RT: OnceLock<Runtime> = OnceLock::new();
    RT.get_or_init(|| Runtime::new().expect("tokio runtime"))
}

pub struct Siegel {
    core: Arc<SiegelCore>,
    stream: Mutex<Option<tokio::task::JoinHandle<()>>>,
}

pub fn hex(b: &[u8]) -> String {
    b.iter().map(|x| format!("{x:02x}")).collect()
}

fn unhex(s: &str) -> Result<Vec<u8>, CoreError> {
    let bad = || CoreError {
        code: "invalid_argument".into(),
    };
    if !s.len().is_multiple_of(2) {
        return Err(bad());
    }
    (0..s.len())
        .step_by(2)
        .map(|i| u8::from_str_radix(&s[i..i + 2], 16).map_err(|_| bad()))
        .collect()
}

fn arg<'a>(a: &'a Value, k: &str) -> Result<&'a str, CoreError> {
    a.get(k).and_then(Value::as_str).ok_or(CoreError {
        code: "invalid_argument".into(),
    })
}

fn status(s: Status) -> &'static str {
    match s {
        Status::Failed => "failed",
        Status::Sending => "sending",
        Status::Sent => "sent",
        Status::Delivered => "delivered",
        Status::Read | Status::Opened => "read",
    }
}

impl Siegel {
    pub fn open(db_path: &str, db_key: &[u8], server_url: &str) -> Result<Self, CoreError> {
        Ok(Self {
            core: Arc::new(SiegelCore::open(db_path, db_key, server_url)?),
            stream: Mutex::new(None),
        })
    }

    /// Who sent it, as the chat shows them: their name, else @username.
    fn sender(&self, account: &[u8], members: &[core_api::GroupMember]) -> Option<String> {
        if let Some(m) = members.iter().find(|m| m.account == account) {
            return m
                .display_name
                .clone()
                .or(m.username.clone().map(|u| format!("@{u}")));
        }
        let c = self.core.contact(account)?;
        c.display_name.or(c.username.map(|u| format!("@{u}")))
    }

    fn message(&self, m: &ChatMessage, members: &[core_api::GroupMember]) -> Value {
        let kind = if m.event.is_some() {
            "event"
        } else if m.key_change {
            "keyChange"
        } else if let Some(a) = &m.attachment {
            match () {
                _ if a.sticker => "sticker",
                _ if a.voice_note => "voice",
                _ if a.mime_type.starts_with("image/") => "photo",
                _ if a.mime_type.starts_with("video/") => "video",
                _ if a.mime_type.starts_with("audio/") => "audio",
                _ => "file",
            }
        } else {
            "text"
        };
        json!({
            "id": hex(&m.message_id),
            "groupId": hex(&m.group_id),
            "sender": hex(&m.sender_account),
            "senderName": if m.outgoing { None } else { self.sender(&m.sender_account, members) },
            "sentAt": m.sent_at,
            "text": m.text,
            "outgoing": m.outgoing,
            "status": status(m.status),
            "edited": m.edited,
            "deleted": m.deleted,
            "kind": kind,
            "fileName": m.attachment.as_ref().map(|a| a.file_name.clone()),
        })
    }

    fn chats(&self) -> Result<Value, CoreError> {
        let mut out = Vec::new();
        for c in self.core.conversations()? {
            let members = if c.is_group {
                self.core.group_info(&c.group_id).ok()
            } else {
                None
            };
            let last = self.core.messages(&c.group_id, 1)?.pop();
            let ms = members.as_ref().map_or(&[][..], |g| &g.members[..]);
            let last = last.map(|m| self.message(&m, ms));
            let unread = self.core.unread(&c.group_id)?;
            if c.is_group {
                out.push(json!({
                    "groupId": hex(&c.group_id),
                    "isGroup": true,
                    "title": members.as_ref().map(|g| g.name.clone()),
                    "request": c.invite,
                    "left": c.left,
                    "unread": unread,
                    "last": last,
                }));
                continue;
            }
            let contact = self.core.contact(&c.peer_account);
            if matches!(&contact, Some(k) if k.state == ContactState::Blocked) {
                continue;
            }
            out.push(json!({
                "groupId": hex(&c.group_id),
                "isGroup": false,
                "title": contact.as_ref().and_then(|k| k.display_name.clone()),
                "username": contact.as_ref().and_then(|k| k.username.clone()),
                "request": contact.as_ref().is_none_or(|k| k.state != ContactState::Accepted),
                "left": false,
                "unread": unread,
                "last": last,
            }));
        }
        Ok(Value::Array(out))
    }

    fn messages(&self, group_id: &[u8], limit: u32) -> Result<Value, CoreError> {
        let g = self.core.group_info(group_id).ok();
        let ms = g.as_ref().map_or(&[][..], |g| &g.members[..]);
        Ok(Value::Array(
            self.core
                .messages(group_id, limit)?
                .iter()
                .map(|m| self.message(m, ms))
                .collect(),
        ))
    }

    /// One method, by name: what the tool's screens need.
    pub fn call(&self, method: &str, a: &Value) -> Value {
        match rt().block_on(self.run(method, a)) {
            Ok(v) => json!({ "ok": v }),
            Err(e) => json!({ "error": e.code }),
        }
    }

    async fn run(&self, method: &str, a: &Value) -> Result<Value, CoreError> {
        let c = &self.core;
        let group = || unhex(arg(a, "groupId")?);
        Ok(match method {
            "isRegistered" => json!(c.is_registered()),
            "requestOtp" => json!(
                c.request_otp(arg(a, "phone")?, "", Platform::LightOs)
                    .await?
            ),
            "verify" => {
                let pin = a.get("pin").and_then(Value::as_str).unwrap_or("");
                json!(
                    c.verify(arg(a, "phone")?, arg(a, "otp")?, pin, Platform::LightOs)
                        .await?
                )
            }
            "displayName" => json!(c.display_name()),
            "setDisplayName" => {
                c.set_display_name(arg(a, "name")?)?;
                Value::Null
            }
            "username" => json!(c.username()),
            "setUsername" => {
                c.set_username(arg(a, "username")?).await?;
                Value::Null
            }
            "chats" => self.chats()?,
            "messages" => {
                let limit = a.get("limit").and_then(Value::as_u64).unwrap_or(200) as u32;
                self.messages(&group()?, limit)?
            }
            "sendText" => {
                let m = c.send_text(&group()?, arg(a, "text")?, None).await?;
                self.message(&m, &[])
            }
            "startChat" => json!(hex(&c.start_chat(arg(a, "username")?).await?)),
            "accept" => {
                let g = group()?;
                match c.conversations()?.into_iter().find(|x| x.group_id == g) {
                    Some(x) if x.is_group => c.accept_invite(&g).await?,
                    _ => c.accept(&g).await?,
                }
                Value::Null
            }
            "markRead" => {
                c.mark_read(&group()?).await?;
                Value::Null
            }
            "resumeSending" => {
                c.resume_sending().await?;
                Value::Null
            }
            _ => {
                return Err(CoreError {
                    code: "unknown_method".into(),
                });
            }
        })
    }

    /// Events while the tool is open; reconnects after a drop until `stop`.
    pub fn stream(&self, on_event: impl Fn(Value) + Send + Sync + 'static) {
        self.stop();
        let core = self.core.clone();
        let on_event = Arc::new(on_event);
        let task = rt().spawn(async move {
            let mut wait = 1;
            loop {
                let f = on_event.clone();
                let res = core.run_stream(move |e| f(event(e))).await;
                if matches!(&res, Err(e) if e.code == "not_registered" || e.code == "wiped") {
                    return;
                }
                tokio::time::sleep(std::time::Duration::from_secs(wait)).await;
                wait = (wait * 2).min(60);
            }
        });
        *self.stream.lock().unwrap() = Some(task);
    }

    pub fn stop(&self) {
        if let Some(t) = self.stream.lock().unwrap().take() {
            t.abort();
        }
    }
}

fn event(e: Event) -> Value {
    match e {
        Event::ConversationStarted {
            group_id, request, ..
        } => json!({"type": "chat", "groupId": hex(&group_id), "request": request}),
        Event::Message(m) => json!({"type": "message", "groupId": hex(&m.group_id)}),
        Event::Updated { group_id } => json!({"type": "updated", "groupId": hex(&group_id)}),
        Event::Typing { group_id, .. } => json!({"type": "typing", "groupId": hex(&group_id)}),
        Event::Deregistered => json!({"type": "deregistered"}),
        _ => json!({"type": "other"}),
    }
}

// --- JNI: the Kotlin side is `SiegelNative` in tool/src/main/kotlin/schlk/siegel/light/Siegel.kt
// (package schlk.siegel.light: Light's generated code can't take a package starting with `in`).

mod jni_glue {
    use super::*;
    use jni::JNIEnv;
    use jni::objects::{GlobalRef, JByteArray, JClass, JObject, JString, JValue};
    use jni::sys::{jlong, jstring};

    fn text(env: &mut JNIEnv, s: &JString) -> String {
        env.get_string(s).map(Into::into).unwrap_or_default()
    }

    fn out(env: &mut JNIEnv, s: String) -> jstring {
        env.new_string(s)
            .map(|j| j.into_raw())
            .unwrap_or(std::ptr::null_mut())
    }

    fn handle<'a>(h: jlong) -> &'a Siegel {
        // SAFETY: `h` came from `open` and lives until the process ends (one per tool).
        unsafe { &*(h as *const Siegel) }
    }

    /// The core for this tool, or 0 (the error code goes to `lastError`).
    #[unsafe(no_mangle)]
    pub extern "system" fn Java_schlk_siegel_light_SiegelNative_open(
        mut env: JNIEnv,
        _: JClass,
        db_path: JString,
        db_key: JByteArray,
        server: JString,
    ) -> jlong {
        let (path, server) = (text(&mut env, &db_path), text(&mut env, &server));
        let key = env.convert_byte_array(&db_key).unwrap_or_default();
        match Siegel::open(&path, &key, &server) {
            Ok(s) => Box::into_raw(Box::new(s)) as jlong,
            Err(_) => 0,
        }
    }

    #[unsafe(no_mangle)]
    pub extern "system" fn Java_schlk_siegel_light_SiegelNative_call(
        mut env: JNIEnv,
        _: JClass,
        h: jlong,
        method: JString,
        args: JString,
    ) -> jstring {
        let (method, args) = (text(&mut env, &method), text(&mut env, &args));
        let args = serde_json::from_str(&args).unwrap_or(Value::Null);
        let res = handle(h).call(&method, &args);
        out(&mut env, res.to_string())
    }

    /// Calls `listener.onEvent(String)` for each event, from the core's threads.
    #[unsafe(no_mangle)]
    pub extern "system" fn Java_schlk_siegel_light_SiegelNative_stream(
        env: JNIEnv,
        _: JClass,
        h: jlong,
        listener: JObject,
    ) {
        let (Ok(vm), Ok(listener)) = (env.get_java_vm(), env.new_global_ref(listener)) else {
            return;
        };
        let listener: GlobalRef = listener;
        handle(h).stream(move |e| {
            let Ok(mut env) = vm.attach_current_thread() else {
                return;
            };
            if let Ok(s) = env.new_string(e.to_string()) {
                let _ = env.call_method(
                    &listener,
                    "onEvent",
                    "(Ljava/lang/String;)V",
                    &[JValue::Object(&s)],
                );
            }
        });
    }

    #[unsafe(no_mangle)]
    pub extern "system" fn Java_schlk_siegel_light_SiegelNative_stop(
        _: JNIEnv,
        _: JClass,
        h: jlong,
    ) {
        handle(h).stop();
    }
}
