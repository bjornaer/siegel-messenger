//! The Light Phone tool's calls end to end, against the local stack (like core-api's e2e):
//!   SIEGEL_TEST_SERVER_URL=http://localhost:58080 cargo test -p core-jni
//! Plain #[test]s: `call` blocks on the core's own runtime, as the tool's threads do.

use std::sync::mpsc;
use std::time::Duration;

use serde_json::{Value, json};
use siegel_core::Siegel;

fn otp_from_db() -> String {
    let out = std::process::Command::new("docker")
        .args([
            "compose",
            "exec",
            "-T",
            "postgres",
            "psql",
            "-U",
            "postgres",
            "-d",
            "siegel",
            "-tAc",
            "SELECT code FROM otps ORDER BY expires_at DESC LIMIT 1",
        ])
        .output()
        .expect("docker");
    String::from_utf8(out.stdout).unwrap().trim().to_string()
}

fn ok(v: Value) -> Value {
    assert!(v.get("error").is_none(), "{v}");
    v["ok"].clone()
}

fn user(url: &str, tag: &str) -> (Siegel, String) {
    let n = std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .unwrap()
        .as_nanos()
        % 100_000_000;
    let dir = std::env::temp_dir().join(format!("siegel-jni-{tag}-{n}"));
    std::fs::create_dir_all(&dir).unwrap();
    let s = Siegel::open(dir.join("core.db").to_str().unwrap(), &[5; 32], url).unwrap();
    assert_eq!(ok(s.call("isRegistered", &Value::Null)), json!(false));
    let phone = format!("+347{n:08}");
    ok(s.call("requestOtp", &json!({"phone": phone})));
    ok(s.call("verify", &json!({"phone": phone, "otp": otp_from_db()})));
    ok(s.call("setDisplayName", &json!({"name": format!("{tag} light")})));
    let name = format!("{tag}{n}");
    ok(s.call("setUsername", &json!({"username": name})));
    (s, name)
}

fn wait_for(rx: &mpsc::Receiver<Value>, kind: &str) {
    loop {
        let e = rx
            .recv_timeout(Duration::from_secs(15))
            .expect("event in time");
        if e["type"] == kind {
            return;
        }
    }
}

#[test]
fn sign_up_chat_both_ways_and_accept_a_request() {
    let Ok(url) = std::env::var("SIEGEL_TEST_SERVER_URL") else {
        return;
    };
    let (ana, _) = user(&url, "ana");
    let (bea, bea_name) = user(&url, "bea");
    let (tx, rx) = mpsc::channel();
    bea.stream(move |e| {
        let _ = tx.send(e);
    });

    let chat = ok(ana.call("startChat", &json!({"username": bea_name})));
    let sent = ok(ana.call(
        "sendText",
        &json!({"groupId": chat, "text": "hello from a Light Phone"}),
    ));
    assert_eq!(sent["kind"], "text");
    wait_for(&rx, "message");

    let chats = ok(bea.call("chats", &Value::Null));
    let c = &chats[0];
    assert_eq!(
        (c["request"].clone(), c["unread"].clone()),
        (json!(true), json!(1))
    );
    let gid = c["groupId"].as_str().unwrap().to_string();
    ok(bea.call("accept", &json!({"groupId": gid})));
    let ms = ok(bea.call("messages", &json!({"groupId": gid})));
    let last = ms.as_array().unwrap().last().unwrap();
    assert_eq!(last["text"], "hello from a Light Phone");
    assert_eq!(last["senderName"], "ana light");
    ok(bea.call("markRead", &json!({"groupId": gid})));
    assert_eq!(ok(bea.call("chats", &Value::Null))[0]["unread"], 0);

    ok(bea.call("sendText", &json!({"groupId": gid, "text": "hi back"})));
    bea.stop();
    for _ in 0..50 {
        let ms = ok(ana.call("messages", &json!({"groupId": chat})));
        if ms
            .as_array()
            .unwrap()
            .iter()
            .any(|m| m["text"] == "hi back")
        {
            return;
        }
        let (tx, rx) = mpsc::channel();
        ana.stream(move |e| {
            let _ = tx.send(e);
        });
        let _ = rx.recv_timeout(Duration::from_millis(500));
        ana.stop();
    }
    panic!("the reply never arrived");
}

#[test]
fn errors_come_back_as_codes() {
    let dir = std::env::temp_dir().join(format!("siegel-jni-err-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let s = Siegel::open(
        dir.join("core.db").to_str().unwrap(),
        &[5; 32],
        "http://127.0.0.1:9",
    )
    .unwrap();
    assert_eq!(
        s.call("nope", &Value::Null),
        json!({"error": "unknown_method"})
    );
    assert_eq!(
        s.call("messages", &json!({"groupId": "zz"})),
        json!({"error": "invalid_argument"})
    );
    assert_eq!(
        ok(s.call("chats", &Value::Null)),
        json!([]),
        "nothing yet, no error"
    );
    assert_eq!(
        s.call("startChat", &json!({"username": "ana"}))["error"],
        "not_registered"
    );
}
