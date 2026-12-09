package schlk.siegel.light

import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.stringPreferencesKey
import java.io.File
import java.security.SecureRandom
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.decodeFromJsonElement
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.put

/** The Rust core (core/core-jni): JSON in, JSON out. Loaded once per process. */
object SiegelNative {
    init {
        System.loadLibrary("siegel_core")
    }

    external fun open(dbPath: String, dbKey: ByteArray, server: String): Long
    external fun call(handle: Long, method: String, args: String): String
    external fun stream(handle: Long, listener: EventListener)
    external fun stop(handle: Long)
}

/** Called from the core's threads. */
interface EventListener {
    fun onEvent(json: String)
}

class CoreError(val code: String) : Exception(code)

@Serializable
data class Message(
    val id: String,
    val groupId: String,
    val sender: String,
    val senderName: String? = null,
    val sentAt: Long,
    val text: String,
    val outgoing: Boolean,
    val status: String,
    val edited: Boolean,
    val deleted: Boolean,
    val kind: String,
    val fileName: String? = null,
)

@Serializable
data class Chat(
    val groupId: String,
    val isGroup: Boolean,
    val title: String? = null,
    val username: String? = null,
    val request: Boolean,
    val left: Boolean,
    val unread: Int,
    val last: Message? = null,
)

/** The account on this tool: one core, opened on first use. */
object Siegel {
    private const val SERVER = "https://siegel.schlk.in"
    private val dbKey = stringPreferencesKey("db_key")
    private val json = Json { ignoreUnknownKeys = true }
    private val opening = Mutex()
    private var handle = 0L

    /** Events while a screen is shown (the stream runs only then: no push yet). */
    val events = MutableSharedFlow<JsonObject>(extraBufferCapacity = 64)

    // ponytail: the database key sits in the tool's private DataStore; move it under the Android
    // Keystore once LightOS lets tools use it.
    suspend fun open(filesDir: File, store: DataStore<Preferences>) = opening.withLock {
        if (handle != 0L) return@withLock
        val key = store.data.first()[dbKey] ?: ByteArray(32).also { SecureRandom().nextBytes(it) }
            .joinToString("") { "%02x".format(it) }
            .also { k -> store.edit { it[dbKey] = k } }
        // A local test server can be named in files/server.txt (debug builds, adb push).
        val server = File(filesDir, "server.txt").takeIf { it.exists() }?.readText()?.trim() ?: SERVER
        handle = withContext(Dispatchers.IO) {
            SiegelNative.open(File(filesDir, "siegel.db").path, key.chunked(2).map { it.toInt(16).toByte() }.toByteArray(), server)
        }
        if (handle == 0L) throw CoreError("storage")
    }

    suspend fun call(method: String, args: JsonObject = JsonObject(emptyMap())): JsonElement =
        withContext(Dispatchers.IO) {
            val res = json.parseToJsonElement(SiegelNative.call(handle, method, args.toString())).jsonObject
            res["error"]?.let { throw CoreError(it.jsonPrimitive.content) }
            res["ok"] ?: JsonNull
        }

    suspend fun chats(): List<Chat> = json.decodeFromJsonElement(call("chats"))

    suspend fun messages(groupId: String): List<Message> =
        json.decodeFromJsonElement(call("messages", buildJsonObject { put("groupId", groupId) }))

    fun startStream() = SiegelNative.stream(handle, object : EventListener {
        override fun onEvent(json: String) {
            events.tryEmit(this@Siegel.json.parseToJsonElement(json).jsonObject)
        }
    })

    fun stopStream() {
        if (handle != 0L) SiegelNative.stop(handle)
    }
}

/** A message as one line of text: attachments aren't shown on the Light Phone yet. */
fun Message.shown(): String = when {
    deleted -> "This message was deleted"
    kind == "photo" -> "[Photo]"
    kind == "video" -> "[Video]"
    kind == "voice" -> "[Voice note]"
    kind == "audio" -> "[Audio]"
    kind == "sticker" -> "[Sticker]"
    kind == "file" -> "[File${fileName?.let { ": $it" } ?: ""}]"
    kind == "event" || kind == "keyChange" -> text.ifEmpty { "[Update]" }
    else -> text
}

/** What the core's error codes mean, for the few a user can meet here. */
fun explain(e: Throwable): String = when ((e as? CoreError)?.code) {
    "network" -> "No connection. Try again."
    "phone_invalid" -> "That number isn't valid. Use the international form, like +34611223344."
    "phone_region_blocked" -> "Siegel isn't available for numbers from that region."
    "otp_invalid" -> "That code didn't work. Check it, or ask for a new one."
    "rate_limited", "resend_too_soon" -> "Too many tries. Wait a little and try again."
    "pin_invalid", "registration_lock_invalid" -> "Wrong PIN."
    "registration_lock_locked" -> "Too many wrong PINs. Try again later."
    "username_taken" -> "That username is taken."
    "username_invalid" -> "Usernames are 4–32 letters, numbers or _."
    "username_not_found" -> "Nobody has that username."
    "attestation_failed" -> "Sign-up isn't open for this phone yet."
    else -> "Something went wrong (${(e as? CoreError)?.code ?: e.message})."
}
