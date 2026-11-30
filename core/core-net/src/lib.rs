//! Server API client: Connect protocol, unary calls, protobuf bodies (SRV-02).

#[cfg(not(target_family = "wasm"))]
use std::sync::Arc;

#[cfg(not(target_family = "wasm"))]
use futures_util::SinkExt;
use futures_util::StreamExt;
use prost::Message;
#[cfg(not(target_family = "wasm"))]
use rustls::pki_types::{CertificateDer, ServerName, pem::PemObject};
#[cfg(not(target_family = "wasm"))]
use tokio::io::{AsyncRead, AsyncWrite};
#[cfg(not(target_family = "wasm"))]
use tokio_tungstenite::{WebSocketStream, tungstenite};

pub mod pb {
    include!(concat!(env!("OUT_DIR"), "/siegel.v1.rs"));
}

/// A stable machine code: the server's error string ("otp_invalid", "rate_limited", ...),
/// or "network" / "bad_response" for local failures.
#[derive(Debug, Clone, PartialEq)]
pub struct Error {
    pub code: String,
}

impl Error {
    fn new(code: &str) -> Self {
        Self { code: code.into() }
    }
}

pub struct Client {
    http: reqwest::Client,
    base: String,
    #[cfg(not(target_family = "wasm"))]
    tls: Option<Arc<rustls::ClientConfig>>,
}

/// SEC-06 pins: the server's certificate comes from Let's Encrypt, whose leaf key rotates on
/// every renewal, so we pin the CA roots instead. X1 and X2 chain today's certificates; YE and
/// YR are the next-generation roots, kept so the app survives when the cross-signs expire.
/// No other CA is trusted, which blocks rogue-CA and interception-proxy certificates.
#[cfg(not(target_family = "wasm"))]
const PINNED_ROOTS: [&[u8]; 4] = [
    include_bytes!("../certs/isrg-root-x1.pem"),
    include_bytes!("../certs/isrg-root-x2.pem"),
    include_bytes!("../certs/isrg-root-ye.pem"),
    include_bytes!("../certs/isrg-root-yr.pem"),
];

#[cfg(not(target_family = "wasm"))]
fn pinned_tls() -> rustls::ClientConfig {
    let mut roots = rustls::RootCertStore::empty();
    for pem in PINNED_ROOTS {
        roots
            .add(CertificateDer::from_pem_slice(pem).expect("bundled root"))
            .expect("valid root");
    }
    rustls::ClientConfig::builder_with_provider(Arc::new(rustls::crypto::ring::default_provider()))
        .with_protocol_versions(&[&rustls::version::TLS13]) // ARCH-02: the server is TLS 1.3 only
        .expect("TLS 1.3")
        .with_root_certificates(roots)
        .with_no_client_auth()
}

impl Client {
    /// `https` bases get the pinned TLS config; `http` is for the local dev server only.
    #[cfg(not(target_family = "wasm"))]
    pub fn new(base: &str) -> Self {
        let mut b = reqwest::Client::builder();
        let tls = base.starts_with("https://").then(|| Arc::new(pinned_tls()));
        if let Some(t) = &tls {
            b = b.use_preconfigured_tls((**t).clone());
        }
        Self {
            http: b.build().expect("http client"),
            base: base.trim_end_matches('/').into(),
            tls,
        }
    }

    /// In the browser, fetch and the browser's TLS: nothing to pin here (see m8-wasm-spike.md).
    #[cfg(target_family = "wasm")]
    pub fn new(base: &str) -> Self {
        Self {
            http: reqwest::Client::new(),
            base: base.trim_end_matches('/').into(),
        }
    }

    async fn call<Res: Message + Default>(
        &self,
        method: &str,
        req: &impl Message,
        token: Option<&str>,
    ) -> Result<Res, Error> {
        let mut r = self
            .http
            .post(format!("{}/siegel.v1.{method}", self.base))
            .header("Content-Type", "application/proto")
            .body(req.encode_to_vec());
        if let Some(t) = token {
            r = r.bearer_auth(t);
        }
        let res = r.send().await.map_err(|_| Error::new("network"))?;
        let ok = res.status().is_success();
        let body = res.bytes().await.map_err(|_| Error::new("network"))?;
        if ok {
            return Res::decode(body).map_err(|_| Error::new("bad_response"));
        }
        #[derive(serde::Deserialize)]
        struct ConnectError {
            code: Option<String>,
            message: Option<String>,
        }
        let e: ConnectError =
            serde_json::from_slice(&body).map_err(|_| Error::new("bad_response"))?;
        Err(Error {
            code: e
                .message
                .or(e.code)
                .unwrap_or_else(|| "bad_response".into()),
        })
    }

    /// (latest, minimum) published app builds for the platform; 0 = not set.
    pub async fn app_version(&self, platform: pb::Platform) -> Result<(u32, u32), Error> {
        let req = pb::AppVersionRequest {
            platform: platform as i32,
        };
        let r: pb::AppVersionResponse = self
            .call("RegistrationService/AppVersion", &req, None)
            .await?;
        Ok((r.latest, r.minimum))
    }

    pub async fn request_otp(
        &self,
        phone_e164: &str,
        attestation_token: &str,
        platform: pb::Platform,
    ) -> Result<u32, Error> {
        let req = pb::RequestOtpRequest {
            phone_e164: phone_e164.into(),
            attestation_token: attestation_token.into(),
            platform: platform as i32,
        };
        self.call::<pb::RequestOtpResponse>("RegistrationService/RequestOtp", &req, None)
            .await
            .map(|r| r.resend_after_seconds)
    }

    pub async fn verify(&self, req: pb::VerifyRequest) -> Result<pb::VerifyResponse, Error> {
        self.call("RegistrationService/Verify", &req, None).await
    }

    pub async fn set_username(&self, token: &str, username: &str) -> Result<(), Error> {
        let req = pb::UsernameServiceSetRequest {
            username: username.into(),
        };
        self.call::<pb::UsernameServiceSetResponse>("UsernameService/Set", &req, Some(token))
            .await
            .map(|_| ())
    }

    /// `discovery_proof` or `link_secret` find someone under 18 (M7); empty otherwise.
    pub async fn lookup_username(
        &self,
        token: &str,
        username: &str,
        discovery_proof: &[u8],
        link_secret: &[u8],
    ) -> Result<pb::UsernameServiceLookupResponse, Error> {
        let req = pb::UsernameServiceLookupRequest {
            username: username.into(),
            discovery_proof: discovery_proof.into(),
            link_secret: link_secret.into(),
        };
        self.call("UsernameService/Lookup", &req, Some(token)).await
    }

    pub async fn set_registration_lock(&self, token: &str, pin: &str) -> Result<(), Error> {
        let req = pb::SetRegistrationLockRequest { pin: pin.into() };
        self.call::<pb::SetRegistrationLockResponse>(
            "AccountService/SetRegistrationLock",
            &req,
            Some(token),
        )
        .await
        .map(|_| ())
    }

    /// M7: under 18, with the hash of the current contact-link secret (empty when off).
    pub async fn set_minor(
        &self,
        token: &str,
        minor: bool,
        link_secret_hash: &[u8],
    ) -> Result<(), Error> {
        let req = pb::SetMinorRequest {
            minor,
            link_secret_hash: link_secret_hash.into(),
        };
        self.call::<pb::SetMinorResponse>("AccountService/SetMinor", &req, Some(token))
            .await
            .map(|_| ())
    }

    /// Moves the account to a new number, proven with an OTP (docs/change-number.md).
    pub async fn change_number(
        &self,
        token: &str,
        phone_e164: &str,
        otp: &str,
        pin: &str,
    ) -> Result<(), Error> {
        let req = pb::ChangeNumberRequest {
            phone_e164: phone_e164.into(),
            otp: otp.into(),
            registration_lock_pin: pin.into(),
        };
        self.call::<pb::ChangeNumberResponse>("AccountService/ChangeNumber", &req, Some(token))
            .await
            .map(|_| ())
    }

    /// CMP-06: everything the server holds about this account.
    pub async fn export(&self, token: &str) -> Result<pb::AccountServiceExportResponse, Error> {
        self.call(
            "AccountService/Export",
            &pb::AccountServiceExportRequest {},
            Some(token),
        )
        .await
    }

    /// M8: the account's devices.
    pub async fn list_devices(&self, token: &str) -> Result<Vec<pb::ExportedDevice>, Error> {
        let r: pb::ListDevicesResponse = self
            .call(
                "AccountService/ListDevices",
                &pb::ListDevicesRequest {},
                Some(token),
            )
            .await?;
        Ok(r.devices)
    }

    /// M8: a new linked device; returns its ID and token.
    pub async fn add_device(
        &self,
        token: &str,
        name: &str,
        platform: pb::Platform,
    ) -> Result<(Vec<u8>, String), Error> {
        let req = pb::AddDeviceRequest {
            name: name.into(),
            platform: platform as i32,
        };
        let r: pb::AddDeviceResponse = self
            .call("AccountService/AddDevice", &req, Some(token))
            .await?;
        Ok((r.device_id, r.device_token))
    }

    pub async fn remove_device(&self, token: &str, device_id: &[u8]) -> Result<(), Error> {
        let req = pb::RemoveDeviceRequest {
            device_id: device_id.into(),
        };
        self.call::<pb::RemoveDeviceResponse>("AccountService/RemoveDevice", &req, Some(token))
            .await
            .map(|_| ())
    }

    /// M8: a link ID for the QR code of a device being linked (no token yet).
    pub async fn link_begin(&self, age_recipient: &str) -> Result<Vec<u8>, Error> {
        let req = pb::LinkServiceBeginRequest {
            age_recipient: age_recipient.into(),
        };
        let r: pb::LinkServiceBeginResponse = self.call("LinkService/Begin", &req, None).await?;
        Ok(r.link_id)
    }

    pub async fn link_complete(
        &self,
        token: &str,
        link_id: &[u8],
        sealed: Vec<u8>,
    ) -> Result<(), Error> {
        let req = pb::LinkServiceCompleteRequest {
            link_id: link_id.into(),
            sealed,
        };
        self.call::<pb::LinkServiceCompleteResponse>("LinkService/Complete", &req, Some(token))
            .await
            .map(|_| ())
    }

    /// The sealed bundle once the phone approved; empty while it hasn't.
    pub async fn link_collect(&self, link_id: &[u8]) -> Result<Vec<u8>, Error> {
        let req = pb::LinkServiceCollectRequest {
            link_id: link_id.into(),
        };
        let r: pb::LinkServiceCollectResponse =
            self.call("LinkService/Collect", &req, None).await?;
        Ok(r.sealed)
    }

    /// CMP-03: the moderators' age public key; empty while reporting isn't set up.
    pub async fn report_key(&self, token: &str) -> Result<String, Error> {
        let r: pb::ReportServiceKeyResponse = self
            .call(
                "ReportService/Key",
                &pb::ReportServiceKeyRequest {},
                Some(token),
            )
            .await?;
        Ok(r.age_recipient)
    }

    /// CMP-03: a report sealed to the moderators' key.
    pub async fn submit_report(
        &self,
        token: &str,
        category: i32,
        reported_account: &[u8],
        sealed: Vec<u8>,
    ) -> Result<(), Error> {
        let req = pb::ReportServiceSubmitRequest {
            category,
            reported_account: reported_account.into(),
            sealed,
        };
        self.call::<pb::ReportServiceSubmitResponse>("ReportService/Submit", &req, Some(token))
            .await
            .map(|_| ())
    }

    /// GRP-16: stores an invite's encrypted snapshot (`write_key` guards later writes).
    pub async fn put_invite(
        &self,
        token: &str,
        id: &[u8],
        write_key: &[u8],
        snapshot: Vec<u8>,
        expires_at: i64,
    ) -> Result<(), Error> {
        let req = pb::InvitesServicePutRequest {
            id: id.to_vec(),
            write_key: write_key.to_vec(),
            snapshot,
            expires_at,
        };
        self.call::<pb::InvitesServicePutResponse>("InvitesService/Put", &req, Some(token))
            .await
            .map(|_| ())
    }

    pub async fn get_invite(&self, token: &str, id: &[u8]) -> Result<Vec<u8>, Error> {
        let req = pb::InvitesServiceGetRequest { id: id.to_vec() };
        let r: pb::InvitesServiceGetResponse =
            self.call("InvitesService/Get", &req, Some(token)).await?;
        Ok(r.snapshot)
    }

    pub async fn delete_invite(
        &self,
        token: &str,
        id: &[u8],
        write_key: &[u8],
    ) -> Result<(), Error> {
        let req = pb::InvitesServiceDeleteRequest {
            id: id.to_vec(),
            write_key: write_key.to_vec(),
        };
        self.call::<pb::InvitesServiceDeleteResponse>("InvitesService/Delete", &req, Some(token))
            .await
            .map(|_| ())
    }

    /// FCM or APNs token for this device; empty clears it (MSG-17).
    /// MED-03: reserves a blob of `size` bytes; returns its ID and one-time upload path.
    pub async fn create_upload(
        &self,
        token: &str,
        size: u64,
        renewable: bool,
    ) -> Result<(Vec<u8>, String), Error> {
        let req = pb::AttachmentsServiceCreateUploadRequest {
            size: size as i64,
            renewable,
        };
        let r: pb::AttachmentsServiceCreateUploadResponse = self
            .call("AttachmentsService/CreateUpload", &req, Some(token))
            .await?;
        Ok((r.blob_id, r.upload_path))
    }

    /// MED-15: keeps a renewable blob (a group picture) for another retention period.
    pub async fn keep_blob(&self, token: &str, blob_id: &[u8]) -> Result<(), Error> {
        let req = pb::AttachmentsServiceKeepRequest {
            blob_id: blob_id.to_vec(),
        };
        self.call::<pb::AttachmentsServiceKeepResponse>(
            "AttachmentsService/Keep",
            &req,
            Some(token),
        )
        .await
        .map(|_| ())
    }

    /// Uploads part `n` of a blob (server/blobs.go). `Ok(Some(k))`: the server expects part `k`
    /// instead (resume there). "upload_gone": the upload finished or expired.
    pub async fn put_part(
        &self,
        upload_path: &str,
        n: usize,
        part: Vec<u8>,
    ) -> Result<Option<usize>, Error> {
        let res = self
            .http
            .put(format!("{}{upload_path}&part={n}", self.base))
            .body(part)
            .send()
            .await
            .map_err(|_| Error::new("network"))?;
        match res.status().as_u16() {
            200..=299 => Ok(None),
            409 => res
                .headers()
                .get("X-Next-Part")
                .and_then(|v| v.to_str().ok()?.parse().ok())
                .map(Some)
                .ok_or(Error::new("upload_failed")),
            404 => Err(Error::new("upload_gone")),
            _ => Err(Error::new("upload_failed")),
        }
    }

    /// Part `n` of a blob's ciphertext, or "attachment_expired" once the server has deleted it
    /// (MED-13).
    pub async fn get_part(&self, token: &str, blob_id: &[u8], n: usize) -> Result<Vec<u8>, Error> {
        let hex: String = blob_id.iter().map(|b| format!("{b:02x}")).collect();
        let res = self
            .http
            .get(format!("{}/v1/blobs/{hex}?part={n}", self.base))
            .bearer_auth(token)
            .send()
            .await
            .map_err(|_| Error::new("network"))?;
        match res.status().as_u16() {
            200 => Ok(res
                .bytes()
                .await
                .map_err(|_| Error::new("network"))?
                .to_vec()),
            404 => Err(Error::new("attachment_expired")),
            _ => Err(Error::new("network")),
        }
    }

    /// GIF search through the server (GIPHY): IDs, trending for an empty query.
    pub async fn gif_search(
        &self,
        token: &str,
        query: &str,
        offset: u32,
    ) -> Result<Vec<String>, Error> {
        let res = self
            .http
            .get(format!("{}/v1/gifs", self.base))
            .query(&[("q", query), ("offset", &offset.to_string())])
            .bearer_auth(token)
            .send()
            .await
            .map_err(|_| Error::new("network"))?;
        match res.status().as_u16() {
            200 => serde_json::from_slice(&res.bytes().await.map_err(|_| Error::new("network"))?)
                .map_err(|_| Error::new("bad_response")),
            404 => Err(Error::new("gifs_off")),
            429 => Err(Error::new("rate_limited")),
            _ => Err(Error::new("network")),
        }
    }

    /// One GIF through the server: the grid's small preview (WebP) or the one to send (GIF).
    pub async fn gif(&self, token: &str, id: &str, full: bool) -> Result<Vec<u8>, Error> {
        let size = if full { "full" } else { "preview" };
        let res = self
            .http
            .get(format!("{}/v1/gifs/{id}/{size}", self.base))
            .bearer_auth(token)
            .send()
            .await
            .map_err(|_| Error::new("network"))?;
        match res.status().as_u16() {
            200 => Ok(res
                .bytes()
                .await
                .map_err(|_| Error::new("network"))?
                .to_vec()),
            429 => Err(Error::new("rate_limited")),
            _ => Err(Error::new("gif_unavailable")),
        }
    }

    /// DISC-03: our own number turns discovery on; None turns it off.
    pub async fn set_discoverable(&self, token: &str, phone: Option<&str>) -> Result<(), Error> {
        let req = pb::DiscoveryServiceSetDiscoverableRequest {
            phone_e164: phone.unwrap_or_default().into(),
        };
        self.call::<pb::DiscoveryServiceSetDiscoverableResponse>(
            "DiscoveryService/SetDiscoverable",
            &req,
            Some(token),
        )
        .await
        .map(|_| ())
    }

    /// Our own number, so the account moves to the current phone pepper (replacing OpenBao).
    pub async fn confirm_number(&self, token: &str, phone: &str) -> Result<(), Error> {
        let req = pb::ConfirmNumberRequest {
            phone_e164: phone.into(),
        };
        self.call::<pb::ConfirmNumberResponse>("AccountService/ConfirmNumber", &req, Some(token))
            .await
            .map(|_| ())
    }

    pub async fn discoverable(&self, token: &str) -> Result<bool, Error> {
        let r: pb::DiscoveryServiceGetDiscoverableResponse = self
            .call(
                "DiscoveryService/GetDiscoverable",
                &pb::DiscoveryServiceGetDiscoverableRequest {},
                Some(token),
            )
            .await?;
        Ok(r.on)
    }

    /// DISC-05.3: evaluated points, the key period and the bucket size in bits.
    pub async fn evaluate(
        &self,
        token: &str,
        blinded: Vec<Vec<u8>>,
    ) -> Result<pb::DiscoveryServiceEvaluateResponse, Error> {
        let req = pb::DiscoveryServiceEvaluateRequest { blinded };
        self.call("DiscoveryService/Evaluate", &req, Some(token))
            .await
    }

    pub async fn buckets(
        &self,
        token: &str,
        period: i64,
        buckets: Vec<u32>,
    ) -> Result<Vec<pb::DirectoryEntry>, Error> {
        let req = pb::DiscoveryServiceBucketsRequest { period, buckets };
        let r: pb::DiscoveryServiceBucketsResponse = self
            .call("DiscoveryService/Buckets", &req, Some(token))
            .await?;
        Ok(r.entries)
    }

    pub async fn set_push_token(&self, token: &str, push_token: &str) -> Result<(), Error> {
        let req = pb::SetPushTokenRequest {
            push_token: push_token.into(),
        };
        self.call::<pb::SetPushTokenResponse>("AccountService/SetPushToken", &req, Some(token))
            .await
            .map(|_| ())
    }

    pub async fn delete_account(&self, token: &str) -> Result<(), Error> {
        self.call::<pb::AccountServiceDeleteResponse>(
            "AccountService/Delete",
            &pb::AccountServiceDeleteRequest {},
            Some(token),
        )
        .await
        .map(|_| ())
    }
}

impl Client {
    /// Adds one-time KeyPackages and optionally replaces the last-resort one (CRY-09).
    /// Returns how many one-time packages the server still holds for this device.
    pub async fn upload_key_packages(
        &self,
        token: &str,
        key_packages: Vec<Vec<u8>>,
        last_resort: Vec<u8>,
        replace: bool,
    ) -> Result<u32, Error> {
        let req = pb::KeysServiceUploadRequest {
            key_packages,
            last_resort,
            replace,
        };
        let res: pb::KeysServiceUploadResponse =
            self.call("KeysService/Upload", &req, Some(token)).await?;
        Ok(res.remaining)
    }

    /// One KeyPackage per device of the account (GRP-09).
    pub async fn claim_key_packages(
        &self,
        token: &str,
        account_id: &[u8],
    ) -> Result<Vec<pb::ClaimedKeyPackage>, Error> {
        let req = pb::KeysServiceClaimRequest {
            account_id: account_id.to_vec(),
        };
        let res: pb::KeysServiceClaimResponse =
            self.call("KeysService/Claim", &req, Some(token)).await?;
        Ok(res.key_packages)
    }

    pub async fn set_profile(
        &self,
        token: &str,
        encrypted_profile: Vec<u8>,
        verifier: Vec<u8>,
        avatar_blob_id: Vec<u8>,
    ) -> Result<(), Error> {
        let req = pb::ProfileServiceSetRequest {
            encrypted_profile,
            delivery_token_verifier: verifier,
            avatar_blob_id,
        };
        self.call::<pb::ProfileServiceSetResponse>("ProfileService/Set", &req, Some(token))
            .await
            .map(|_| ())
    }

    pub async fn get_profile(&self, token: &str, account_id: &[u8]) -> Result<Vec<u8>, Error> {
        let req = pb::ProfileServiceGetRequest {
            account_id: account_id.to_vec(),
        };
        let res: pb::ProfileServiceGetResponse =
            self.call("ProfileService/Get", &req, Some(token)).await?;
        Ok(res.encrypted_profile)
    }

    /// Sealed sender (MSG-10): sent without credentials. Returns (revoked, rejected) devices.
    /// `silent`: nothing for the recipient to see (a receipt, a reaction): a low-priority wake.
    pub async fn send_sealed(
        &self,
        recipients: Vec<pb::SealedRecipient>,
        payload: Vec<u8>,
        silent: bool,
    ) -> Result<(Vec<pb::DeviceAddress>, Vec<pb::DeviceAddress>), Error> {
        let req = pb::MessagesServiceSendSealedRequest {
            recipients,
            payload,
            silent,
        };
        let res: pb::MessagesServiceSendSealedResponse =
            self.call("MessagesService/SendSealed", &req, None).await?;
        Ok((res.revoked, res.rejected))
    }

    /// Queues an MLS message for each recipient; returns revoked devices (ID-13).
    pub async fn send_identified(
        &self,
        token: &str,
        recipients: Vec<pb::DeviceAddress>,
        payload: Vec<u8>,
        silent: bool,
    ) -> Result<Vec<pb::DeviceAddress>, Error> {
        let req = pb::MessagesServiceSendIdentifiedRequest {
            recipients,
            payload,
            silent,
        };
        let res: pb::MessagesServiceSendIdentifiedResponse = self
            .call("MessagesService/SendIdentified", &req, Some(token))
            .await?;
        Ok(res.revoked)
    }

    /// Submits a commit for `req.epoch`; "epoch_conflict" means another commit won (CRY-14).
    pub async fn commit(
        &self,
        token: &str,
        req: pb::GroupsServiceCommitRequest,
    ) -> Result<Vec<pb::DeviceAddress>, Error> {
        let res: pb::GroupsServiceCommitResponse =
            self.call("GroupsService/Commit", &req, Some(token)).await?;
        Ok(res.revoked)
    }

    /// Opens WS /v1/stream (SRV-03), over the same pinned TLS as every other call.
    #[cfg(not(target_family = "wasm"))]
    pub async fn stream(&self, token: &str) -> Result<Stream, Error> {
        let url = reqwest::Url::parse(&format!("{}/v1/stream", self.base)).map_err(net)?;
        let host = url.host_str().ok_or(Error::new("network"))?.to_string();
        let port = url.port_or_known_default().ok_or(Error::new("network"))?;
        let ws_url = format!(
            "{}://{}/v1/stream",
            if self.tls.is_some() { "wss" } else { "ws" },
            url.authority()
        );
        let mut req =
            tungstenite::client::IntoClientRequest::into_client_request(ws_url).map_err(net)?;
        req.headers_mut().insert(
            "Authorization",
            format!("Bearer {token}").parse().map_err(net)?,
        );
        let tcp = tokio::net::TcpStream::connect((host.as_str(), port))
            .await
            .map_err(net)?;
        let io: Box<dyn Io> = match &self.tls {
            Some(cfg) => {
                let name = ServerName::try_from(host).map_err(net)?;
                Box::new(
                    tokio_rustls::TlsConnector::from(cfg.clone())
                        .connect(name, tcp)
                        .await
                        .map_err(net)?,
                )
            }
            None => Box::new(tcp),
        };
        let (ws, _) = tokio_tungstenite::client_async(req, io)
            .await
            .map_err(|e| match e {
                tungstenite::Error::Http(r) if r.status() == 401 => Error::new("unauthenticated"),
                _ => Error::new("network"),
            })?;
        Ok(Stream { ws })
    }

    /// The browser's WebSocket can't carry headers: the token goes as a subprotocol.
    #[cfg(target_family = "wasm")]
    pub async fn stream(&self, token: &str) -> Result<Stream, Error> {
        let url = format!("{}/v1/stream", self.base.replacen("http", "ws", 1));
        let protocols = js_sys::Array::of2(&"siegel.v1".into(), &format!("bearer.{token}").into());
        let raw = web_sys::WebSocket::new_with_str_sequence(&url, &protocols).map_err(net)?;
        let ws = gloo_net::websocket::futures::WebSocket::try_from(raw.clone()).map_err(net)?;
        Ok(Stream { ws, raw })
    }
}

fn net<E>(_: E) -> Error {
    Error::new("network")
}

#[cfg(not(target_family = "wasm"))]
trait Io: AsyncRead + AsyncWrite + Unpin + Send {}
#[cfg(not(target_family = "wasm"))]
impl<T: AsyncRead + AsyncWrite + Unpin + Send> Io for T {}

/// One device's message stream. Queued messages arrive in order; acknowledge them to delete
/// them from the server. Unacknowledged ones come again on the next connection.
pub struct Stream {
    #[cfg(not(target_family = "wasm"))]
    ws: WebSocketStream<Box<dyn Io>>,
    #[cfg(target_family = "wasm")]
    ws: gloo_net::websocket::futures::WebSocket,
    /// The same socket, for sending: gloo hands WebSocket.send a view of wasm memory, which the
    /// threaded build shares (SharedArrayBuffer), and browsers refuse to send shared views.
    #[cfg(target_family = "wasm")]
    raw: web_sys::WebSocket,
}

pub enum Frame {
    Message {
        id: i64,
        payload: Vec<u8>,
    },
    /// This device was revoked or its account deleted: wipe (ID-12).
    Deregistered,
    /// Another account proved our number and took it; we keep the account (change number).
    NumberRemoved,
    /// M7: a moderator acted on this account (pb::enforcement::Kind, the rule, why, until when).
    Enforcement(pb::Enforcement),
    /// M7: moderators reviewed this many of our reports.
    ReportsReviewed(i32),
}

impl Stream {
    /// The next frame, or None when the server closed the stream.
    pub async fn next(&mut self) -> Result<Option<Frame>, Error> {
        while let Some(msg) = self.ws.next().await {
            #[cfg(not(target_family = "wasm"))]
            let tungstenite::Message::Binary(b) = msg.map_err(|_| Error::new("network"))? else {
                continue; // pings are answered by tungstenite
            };
            #[cfg(target_family = "wasm")]
            let gloo_net::websocket::Message::Bytes(b) = msg.map_err(|_| Error::new("network"))?
            else {
                continue;
            };
            let f = pb::StreamFrame::decode(b.as_ref()).map_err(|_| Error::new("bad_response"))?;
            return Ok(match f.kind {
                Some(pb::stream_frame::Kind::Message(m)) => Some(Frame::Message {
                    id: m.id,
                    payload: m.payload,
                }),
                Some(pb::stream_frame::Kind::Deregistered(_)) => Some(Frame::Deregistered),
                Some(pb::stream_frame::Kind::NumberRemoved(_)) => Some(Frame::NumberRemoved),
                Some(pb::stream_frame::Kind::Enforcement(e)) => Some(Frame::Enforcement(e)),
                Some(pb::stream_frame::Kind::ReportsReviewed(r)) => {
                    Some(Frame::ReportsReviewed(r.count))
                }
                None => continue,
            });
        }
        Ok(None)
    }

    pub async fn ack(&mut self, ids: Vec<i64>) -> Result<(), Error> {
        let b = pb::StreamAck { ids }.encode_to_vec();
        #[cfg(not(target_family = "wasm"))]
        return self
            .ws
            .send(tungstenite::Message::Binary(b.into()))
            .await
            .map_err(|_| Error::new("network"));
        #[cfg(target_family = "wasm")]
        {
            let copy = js_sys::Uint8Array::new_with_length(b.len() as u32); // not shared
            copy.copy_from(&b);
            self.raw
                .send_with_array_buffer(&copy.buffer())
                .map_err(|_| Error::new("network"))
        }
    }
}

#[cfg(all(test, not(target_family = "wasm")))]
mod tests {
    use super::*;

    #[test]
    fn pins_parse() {
        let _ = pinned_tls();
    }

    // Needs the network: cargo test -p core-net -- --ignored
    #[tokio::test]
    #[ignore]
    async fn pinning_accepts_our_server_and_rejects_other_cas() {
        let ours = Client::new("https://siegel.schlk.in");
        assert_eq!(
            ours.request_otp("0034", "", pb::Platform::Android)
                .await
                .unwrap_err()
                .code,
            "phone_invalid",
            "reached our server"
        );
        let other = Client::new("https://www.google.com"); // Google Trust Services, not Let's Encrypt
        assert_eq!(
            other
                .request_otp("0034", "", pb::Platform::Android)
                .await
                .unwrap_err()
                .code,
            "network",
            "foreign CA rejected"
        );
    }
}
