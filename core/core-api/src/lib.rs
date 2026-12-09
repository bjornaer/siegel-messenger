//! The only public surface of the Rust core (CLI-01). The Flutter app and the iOS
//! notification extension call this; nothing else touches keys or storage.

use std::path::Path;
use std::sync::Mutex;

use core_crypto::IdentityKey;
use core_net::{Client, pb};
use core_store::{SqlCipher, Store};
use prost::Message as _;

mod chat;
pub(crate) mod contacts;
mod devices;
mod discovery;
mod groups;
mod links;
mod media;
mod messages;
mod reports;
mod rt;
mod stickers;
mod stream;
mod sync;
mod view_once;
pub use chat::{ChatMessage, Event};
pub use core_crypto::pin::{unwrap as unwrap_db_key, wrap as wrap_db_key};
pub use core_net::pb::{AccountServiceExportResponse as ServerData, ExportedDevice, LinkPreview};
pub use core_store::{Contact, ContactState, Conversation, Status};
pub use devices::DeviceInfo;
pub use discovery::Found;
pub use groups::{
    GROUP_ADDS, GroupEvent, GroupEventKind, GroupInfo, GroupLink, GroupMember, GroupPreview,
};
pub use media::{AttachmentInfo, OutgoingAttachment};
pub use messages::{READ_RECEIPTS, TYPING};
pub use stickers::Sticker;

/// M8: in the browser, puts SQLite's files in IndexedDB; call once before `SiegelCore::open`.
/// Nothing to do on phones.
pub async fn prepare_storage() -> Result<(), CoreError> {
    #[cfg(target_family = "wasm")]
    core_store::web::install()
        .await
        .map_err(|_| CoreError::new("storage"))?;
    Ok(())
}

/// M8: drops a browser's database that can't be opened any more (PIN forgotten, unused for 14
/// days), so a fresh one can start. Phones wipe through `SiegelCore::wipe`.
pub fn forget_storage(db_path: &str) {
    #[cfg(target_family = "wasm")]
    core_store::web::delete(std::path::Path::new(db_path));
    let _ = db_path;
}

/// SEC-08: entry points for core/fuzz into parsers that take what other people send.
#[cfg(feature = "fuzzing")]
#[doc(hidden)]
pub mod fuzz {
    use core_net::pb;
    use prost::Message as _;

    /// A decrypted message body, as stored and then shown in a chat.
    pub fn content(body: &[u8]) {
        if let Ok(pb::Content {
            body: Some(pb::content::Body::Attachment(a)),
            ..
        }) = pb::Content::decode(body)
            && crate::media::valid(&a)
        {
            let _ = crate::media::info(&a);
        }
        let _ = crate::chat::chat_message(
            core_store::Message {
                message_id: vec![],
                group_id: vec![],
                sender_account: vec![],
                sent_at: 0,
                body: body.to_vec(),
                outgoing: false,
                status: core_store::Status::Delivered,
                edited: false,
                deleted: false,
            },
            vec![],
        );
    }

    /// A contact's decrypted profile.
    pub fn profile(plain: &[u8]) {
        if let Ok(pb::Profile {
            avatar: Some(a), ..
        }) = pb::Profile::decode(plain)
        {
            let _ = crate::media::valid(&a);
        }
    }

    /// Links pasted or scanned by the user.
    pub fn links(link: &str) {
        let _ = crate::links::parse(link);
        let _ = crate::groups::parse_group_link(link);
    }
}

/// Machine-readable failure, e.g. "otp_invalid", "registration_lock_required", "network".
#[derive(Debug, Clone, PartialEq)]
pub struct CoreError {
    pub code: String,
}

impl From<core_net::Error> for CoreError {
    fn from(e: core_net::Error) -> Self {
        Self { code: e.code }
    }
}

impl CoreError {
    fn new(code: &str) -> Self {
        Self { code: code.into() }
    }
}

fn storage<T>(r: core_store::Result<T>) -> Result<T, CoreError> {
    r.map_err(|_| CoreError::new("storage"))
}

#[derive(Clone, Copy)]
pub enum Platform {
    Ios,
    Android,
    /// A Light Phone III tool (core-jni): no Google services, no push yet.
    LightOs,
}

impl From<Platform> for pb::Platform {
    fn from(p: Platform) -> Self {
        match p {
            Platform::Ios => pb::Platform::Ios,
            Platform::Android => pb::Platform::Android,
            Platform::LightOs => pb::Platform::Lightos,
        }
    }
}

pub(crate) const IDENTITY: &str = "identity_secret";
pub(crate) const ACCOUNT: &str = "account_id";
pub(crate) const DEVICE: &str = "device_id";
pub(crate) const TOKEN: &str = "device_token";
pub(crate) const USERNAME: &str = "username";
pub(crate) const DISPLAY_NAME: &str = "display_name";
pub(crate) const AS_PUBLIC: &str = "as_public_key";
pub(crate) const SIGNER: &str = "mls_signer_public";
pub(crate) const CREDENTIAL: &str = "mls_credential";
const REG_LOCK: &str = "registration_lock";
/// Our own E.164 number, kept for discovery (DISC-03) and to read local contact numbers.
pub(crate) const PHONE: &str = "phone_e164";
const NUMBER_REMOVED: &str = "number_removed";
const MINOR: &str = "minor";
/// M7: the last moderators' notice (pb::Enforcement).
pub(crate) const NOTICE: &str = "notice";
/// M7: reviewed reports we haven't told the user about yet.
pub(crate) const REVIEWED: &str = "reports_reviewed";
/// The contact link changed while under 18: tell the server on the next connect.
pub(crate) const MINOR_SYNC: &str = "minor_sync";
/// Set once the server has our number under its current phone pepper (replacing OpenBao).
pub(crate) const NUMBER_CONFIRMED: &str = "number_confirmed_2";

/// Authentication Service keys this build trusts besides the one pinned at registration
/// (CRY-08): production's first AS key, which keeps vouching for the accounts it signed after
/// OpenBao was replaced, and its successor. Verifying needs only these public halves.
pub(crate) const KNOWN_AS_KEYS: &[[u8; 32]] = &[
    // VVfk9sVC9RdnVFW1ch84Svd1dJymRWx7FPp5hsV3Daw= (OpenBao "bao", 2026-10-14)
    [
        0x55, 0x57, 0xe4, 0xf6, 0xc5, 0x42, 0xf5, 0x17, 0x67, 0x54, 0x55, 0xb5, 0x72, 0x1f, 0x38,
        0x4a, 0xf7, 0x75, 0x74, 0x9c, 0xa6, 0x45, 0x6c, 0x7b, 0x14, 0xfa, 0x79, 0x86, 0xc5, 0x77,
        0x0d, 0xac,
    ],
    // Frwb1YSLcdCcDXqYYng2E/BzVSI0quxMWIFy5WLWK6w= (OpenBao "bao2", 2026-11-30)
    [
        0x16, 0xbc, 0x1b, 0xd5, 0x84, 0x8b, 0x71, 0xd0, 0x9c, 0x0d, 0x7a, 0x98, 0x62, 0x78, 0x36,
        0x13, 0xf0, 0x73, 0x55, 0x22, 0x34, 0xaa, 0xec, 0x4c, 0x58, 0x81, 0x72, 0xe5, 0x62, 0xd6,
        0x2b, 0xac,
    ],
];

pub struct SiegelCore {
    store: Mutex<Option<SqlCipher>>,
    net: Client,
    /// Base of share links (DISC-02, DISC-08): the server's own address.
    server_url: String,
    /// Attachment blobs, as ciphertext, one file per message.
    media_dir: std::path::PathBuf,
    /// Uploads and downloads under way, by message: (bytes done, bytes in all).
    transfers: Mutex<std::collections::HashMap<Vec<u8>, (u64, u64)>>,
    /// Messages a `retry` is sending right now: a second one for the same waits its turn out.
    sending: Mutex<std::collections::HashSet<Vec<u8>>>,
    /// The browser's big files going up and coming down a piece at a time (`stream`); an
    /// upload is None while a piece of it is on its way.
    uploads: Mutex<std::collections::HashMap<Vec<u8>, Option<stream::Upload>>>,
    downloads: Mutex<std::collections::HashMap<Vec<u8>, stream::Download>>,
    /// Attachments being downloaded right now (phones: the browser downloads into memory).
    #[cfg(not(target_family = "wasm"))]
    fetching: Mutex<std::collections::HashSet<Vec<u8>>>,
}

impl SiegelCore {
    /// `db_key`: 32 bytes the app keeps in the Keychain/Keystore (CRY-15).
    pub fn open(db_path: &str, db_key: &[u8], server_url: &str) -> Result<Self, CoreError> {
        let key: &[u8; 32] = db_key.try_into().map_err(|_| CoreError {
            code: "db_key_invalid".into(),
        })?;
        let store = storage(SqlCipher::open(Path::new(db_path), key))?;
        Ok(Self {
            store: Mutex::new(Some(store)),
            net: Client::new(server_url),
            server_url: server_url.trim_end_matches('/').to_string(),
            media_dir: {
                let dir: std::path::PathBuf = format!("{db_path}.media").into();
                #[cfg(not(target_family = "wasm"))]
                let _ = std::fs::remove_dir_all(dir.join(crate::media::OPEN)); // last run's plaintext
                dir
            },
            transfers: Mutex::default(),
            sending: Mutex::default(),
            uploads: Mutex::default(),
            downloads: Mutex::default(),
            #[cfg(not(target_family = "wasm"))]
            fetching: Mutex::default(),
        })
    }

    pub(crate) fn get(&self, key: &str) -> Result<Option<Vec<u8>>, CoreError> {
        match self.store.lock().unwrap().as_ref() {
            Some(s) => storage(s.get(key)),
            None => Err(CoreError {
                code: "wiped".into(),
            }),
        }
    }

    pub(crate) fn put(&self, key: &str, value: &[u8]) -> Result<(), CoreError> {
        match self.store.lock().unwrap().as_ref() {
            Some(s) => storage(s.put(key, value)),
            None => Err(CoreError {
                code: "wiped".into(),
            }),
        }
    }

    fn get_string(&self, key: &str) -> Option<String> {
        self.get(key)
            .ok()
            .flatten()
            .and_then(|v| String::from_utf8(v).ok())
    }

    fn token(&self) -> Result<String, CoreError> {
        self.get_string(TOKEN).ok_or(CoreError {
            code: "not_registered".into(),
        })
    }

    pub fn is_registered(&self) -> bool {
        matches!(self.get(TOKEN), Ok(Some(_)))
    }

    /// (latest, minimum) app builds the server publishes, for the update prompt.
    pub async fn app_version(&self, platform: Platform) -> Result<(u32, u32), CoreError> {
        Ok(self.net.app_version(platform.into()).await?)
    }

    /// Sends the SMS code; returns the seconds until a resend is allowed (ID-04).
    pub async fn request_otp(
        &self,
        phone_e164: &str,
        attestation_token: &str,
        platform: Platform,
    ) -> Result<u32, CoreError> {
        Ok(self
            .net
            .request_otp(phone_e164, attestation_token, platform.into())
            .await?)
    }

    /// Verifies the OTP (and Registration Lock PIN if the account has one). Every registration
    /// creates a fresh Account Identity Key (CRY-06, ID-09). Returns true for an existing account.
    pub async fn verify(
        &self,
        phone_e164: &str,
        otp: &str,
        pin: &str,
        platform: Platform,
    ) -> Result<bool, CoreError> {
        let id = IdentityKey::generate();
        let res = self
            .net
            .verify(pb::VerifyRequest {
                phone_e164: phone_e164.into(),
                otp: otp.into(),
                identity_pub: id.public().to_vec(),
                registration_lock_pin: pin.into(),
                platform: pb::Platform::from(platform) as i32,
            })
            .await?;
        let account: [u8; 16] = res
            .account_id
            .as_slice()
            .try_into()
            .map_err(|_| CoreError::new("bad_response"))?;
        let device: [u8; 16] = res
            .device_id
            .as_slice()
            .try_into()
            .map_err(|_| CoreError::new("bad_response"))?;
        let as_sig: [u8; 64] = res
            .as_signature
            .as_slice()
            .try_into()
            .map_err(|_| CoreError::new("bad_response"))?;
        let as_pub: [u8; 32] = res
            .as_public_key
            .as_slice()
            .try_into()
            .map_err(|_| CoreError::new("bad_response"))?;
        // CRY-08: the binding we just got must verify under the AS key we now pin.
        if !core_crypto::verify_as_binding(&as_pub, &account, &id.public(), &as_sig) {
            return Err(CoreError::new("as_signature_invalid"));
        }
        {
            let guard = self.store.lock().unwrap();
            let s = guard.as_ref().ok_or(CoreError::new("wiped"))?;
            let signer = chat::new_signer(s)?; // CRY-07: this device's MLS signing key
            let credential = core_crypto::mls::DeviceCredential::issue(
                &id,
                account,
                device,
                signer.public(),
                as_sig,
            );
            if !res.username.is_empty() {
                storage(s.put(USERNAME, res.username.as_bytes()))?; // ID-09: kept by the account
            }
            storage(s.put(REG_LOCK, if res.registration_lock { b"1" } else { b"0" }))?;
            for (k, v) in [
                (PHONE, phone_e164.as_bytes()),
                (IDENTITY, &id.to_bytes()[..]),
                (ACCOUNT, &account[..]),
                (DEVICE, &device[..]),
                (TOKEN, res.device_token.as_bytes()),
                (AS_PUBLIC, &as_pub[..]),
                (SIGNER, signer.public()),
                (CREDENTIAL, &credential.encode()),
            ] {
                storage(s.put(k, v))?;
            }
        }
        // A failed upload is retried when the stream connects (refill below 20, CRY-09).
        let _ = self.ensure_key_packages().await;
        self.set_contact_link(true)?; // DISC-08: on from the start, can be turned off
        Ok(res.existing_account)
    }

    /// Moves the account to a new number (docs/change-number.md): the OTP from `request_otp`
    /// proves it, plus the Registration Lock PIN if set. Keys, chats and contacts stay. If
    /// "find me by my number" was on, it moves to the new number.
    pub async fn change_number(
        &self,
        phone_e164: &str,
        otp: &str,
        pin: &str,
    ) -> Result<(), CoreError> {
        let token = self.token()?;
        let was_discoverable = self.discoverable().await.unwrap_or(false);
        self.net.change_number(&token, phone_e164, otp, pin).await?;
        self.put(PHONE, phone_e164.as_bytes())?;
        self.put(NUMBER_REMOVED, b"")?;
        if was_discoverable {
            // Best effort: the switch in Settings shows it off if this failed.
            let _ = self.set_discoverable(true).await;
        }
        Ok(())
    }

    /// RM-01: what the server holds about this account, fetched live (CMP-06).
    pub async fn server_data(&self) -> Result<ServerData, CoreError> {
        Ok(self.net.export(&self.token()?).await?)
    }

    /// Our number went to another account that proved it, and we haven't added a new one.
    pub fn number_removed(&self) -> bool {
        self.get(NUMBER_REMOVED).ok().flatten().as_deref() == Some(b"1")
    }

    pub async fn set_username(&self, username: &str) -> Result<(), CoreError> {
        self.net.set_username(&self.token()?, username).await?;
        self.put(USERNAME, username.to_lowercase().as_bytes())?;
        // Best effort: run_stream publishes again on every connect.
        let _ = self.publish_profile().await;
        Ok(())
    }

    pub fn username(&self) -> Option<String> {
        self.get_string(USERNAME).filter(|u| !u.is_empty()) // empty: removed by a moderator (M7)
    }

    pub(crate) fn reports_reviewed(&self) -> i32 {
        self.get_string(REVIEWED)
            .and_then(|s| s.parse().ok())
            .unwrap_or(0)
    }

    /// M7: how many of our reports were reviewed since we last asked; resets to 0.
    pub fn take_reports_reviewed(&self) -> i32 {
        let n = self.reports_reviewed();
        let _ = self.put(REVIEWED, b"0");
        n
    }

    /// M7: the moderators' notice that still applies: a suspension until its end, or a removed
    /// @username until we choose a new one.
    pub fn notice(&self) -> Option<pb::Enforcement> {
        let n = pb::Enforcement::decode(self.get(NOTICE).ok()??.as_slice()).ok()?;
        let live = match n.kind() {
            pb::enforcement::Kind::Suspended => n.until_ms > crate::chat::now_ms(),
            pb::enforcement::Kind::UsernameRemoved => self.username().is_none(),
            pb::enforcement::Kind::Unspecified => false,
        };
        live.then_some(n)
    }

    /// 1 to 64 characters. Stays on this device until encrypted profiles ship (M2).
    pub fn set_display_name(&self, name: &str) -> Result<(), CoreError> {
        let name = name.trim();
        if !(1..=64).contains(&name.chars().count()) {
            return Err(CoreError {
                code: "display_name_invalid".into(),
            });
        }
        self.put(DISPLAY_NAME, name.as_bytes())
    }

    pub fn display_name(&self) -> Option<String> {
        self.get_string(DISPLAY_NAME)
    }

    /// Exact @username lookup (ID-08). Returns the account ID.
    /// A contact's username resolves here, without asking the server; anyone else's is looked
    /// up (M7: someone under 18 only with a discovery proof or their link's secret).
    pub async fn lookup_username(&self, username: &str) -> Result<Vec<u8>, CoreError> {
        self.lookup_with(username, &[], &[]).await
    }

    pub(crate) async fn lookup_with(
        &self,
        username: &str,
        discovery_proof: &[u8],
        link_secret: &[u8],
    ) -> Result<Vec<u8>, CoreError> {
        let known = self
            .with_store(|s| storage(s.contacts()))?
            .into_iter()
            .find(|c| c.state != ContactState::Blocked && c.username.as_deref() == Some(username));
        if let Some(c) = known {
            return Ok(c.account_id);
        }
        Ok(self
            .net
            .lookup_username(&self.token()?, username, discovery_proof, link_secret)
            .await?
            .account_id)
    }

    /// M7: tells the server this account is someone's under 18 (or no longer), with the hash of
    /// the contact-link secret so the link keeps working for whoever was given it.
    pub async fn set_minor(&self, minor: bool) -> Result<(), CoreError> {
        let secret = self.get(crate::links::LINK_SECRET)?.unwrap_or_default();
        let hash = if minor && !secret.is_empty() {
            <sha2::Sha256 as sha2::Digest>::digest(&secret).to_vec()
        } else {
            vec![]
        };
        self.net.set_minor(&self.token()?, minor, &hash).await?;
        self.put(MINOR, if minor { b"1" } else { b"" })?;
        self.put(MINOR_SYNC, b"")
    }

    pub fn minor(&self) -> bool {
        self.get(MINOR).ok().flatten().as_deref() == Some(b"1")
    }

    /// Local UI preferences (app lock, screen security...), kept in the encrypted DB.
    pub fn setting(&self, key: &str) -> Option<String> {
        self.get_string(&format!("setting.{key}"))
    }

    pub fn set_setting(&self, key: &str, value: &str) -> Result<(), CoreError> {
        self.put(&format!("setting.{key}"), value.as_bytes())
    }

    /// 4-digit PIN, or empty to remove the lock (ID-10).
    pub async fn set_registration_lock(&self, pin: &str) -> Result<(), CoreError> {
        self.net.set_registration_lock(&self.token()?, pin).await?;
        self.put(REG_LOCK, if pin.is_empty() { b"0" } else { b"1" })
    }

    /// Whether the account has a Registration Lock PIN, as far as this device knows (ID-10).
    pub fn has_registration_lock(&self) -> bool {
        self.get(REG_LOCK).ok().flatten().as_deref() == Some(b"1")
    }

    /// Registers this device's FCM or APNs token for content-free wake-ups (MSG-17).
    pub async fn set_push_token(&self, push_token: &str) -> Result<(), CoreError> {
        Ok(self.net.set_push_token(&self.token()?, push_token).await?)
    }

    /// GIPHY search, through our server so GIPHY never sees this device (gifs.go).
    pub async fn gif_search(&self, query: &str, offset: u32) -> Result<Vec<String>, CoreError> {
        Ok(self.net.gif_search(&self.token()?, query, offset).await?)
    }

    /// A GIF's preview, or the GIF itself to send like any photo.
    pub async fn gif(&self, id: &str, full: bool) -> Result<Vec<u8>, CoreError> {
        Ok(self.net.gif(&self.token()?, id, full).await?)
    }

    /// Deletes the account on the server (ID-16), then everything on this device.
    pub async fn delete_account(&self) -> Result<(), CoreError> {
        self.net.delete_account(&self.token()?).await?;
        self.wipe()
    }

    /// Erases keys and the local database (ID-12). This instance is unusable afterwards.
    pub fn wipe(&self) -> Result<(), CoreError> {
        let _ = std::fs::remove_dir_all(&self.media_dir);
        match self.store.lock().unwrap().take() {
            Some(s) => storage(Box::new(s).wipe()),
            None => Ok(()),
        }
    }
}

/// A message's place in a set of those being worked on, given up when dropped: also when the
/// work is cancelled half-way (the app closed, a task aborted), so none stays stuck.
pub(crate) struct Claim<'a> {
    set: &'a Mutex<std::collections::HashSet<Vec<u8>>>,
    id: Vec<u8>,
}

impl<'a> Claim<'a> {
    pub(crate) fn take(
        set: &'a Mutex<std::collections::HashSet<Vec<u8>>>,
        id: &[u8],
    ) -> Option<Self> {
        set.lock().unwrap().insert(id.to_vec()).then(|| Self {
            set,
            id: id.to_vec(),
        })
    }
}

impl Drop for Claim<'_> {
    fn drop(&mut self) {
        self.set.lock().unwrap().remove(&self.id);
    }
}
