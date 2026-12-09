package schlk.siegel.light

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences
import androidx.lifecycle.viewModelScope
import com.thelightphone.sdk.InitialScreen
import com.thelightphone.sdk.LightScreen
import com.thelightphone.sdk.LightViewModel
import com.thelightphone.sdk.SealedLightActivity
import com.thelightphone.sdk.SimpleLightScreen
import com.thelightphone.sdk.textentry.LightTextEditResult
import com.thelightphone.sdk.ui.LightBarButton
import com.thelightphone.sdk.ui.LightIcons
import com.thelightphone.sdk.ui.LightText
import com.thelightphone.sdk.ui.LightTextVariant
import com.thelightphone.sdk.ui.LightTheme
import com.thelightphone.sdk.ui.LightThemeController
import com.thelightphone.sdk.ui.LightThemeTokens
import com.thelightphone.sdk.ui.LightTopBar
import com.thelightphone.sdk.ui.LightTopBarCenter
import com.thelightphone.sdk.ui.gridUnitsAsDp
import com.thelightphone.sdk.ui.lightClickable
import java.io.File
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.launch
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.put

/** What the user is asked to type next, through LightOS's full-screen text entry. */
enum class Ask(val title: String, val singleLine: Boolean = true) {
    Phone("Phone number, with +"),
    Code("Code from the SMS"),
    Pin("Registration Lock PIN"),
    Name("Your name"),
    Username("Pick a username"),
    NewChat("Their @username"),
}

data class ChatsState(
    val loading: Boolean = true,
    val chats: List<Chat> = emptyList(),
    val ask: Ask? = null,
    val note: String? = null, // an error or a hint, shown until the next step
)

/** The chat list; with no account yet, sign-up first (number, code, PIN, name, username). */
@InitialScreen
class ChatsScreen(sealedActivity: SealedLightActivity) : LightScreen<Unit, ChatsViewModel>(sealedActivity) {
    override val viewModelClass: Class<ChatsViewModel> get() = ChatsViewModel::class.java
    override fun createViewModel() = ChatsViewModel(lightContext.filesDir, lightContext.dataStore)

    override fun willShow() = viewModel.shown()
    override fun onAppPause() = Siegel.stopStream()

    @Composable
    override fun Content() {
        val colors by LightThemeController.colors.collectAsState()
        val state by viewModel.state.collectAsState()
        LaunchedEffect(state.ask) {
            val ask = state.ask ?: return@LaunchedEffect
            editText(title = ask.title, text = "", singleLine = ask.singleLine, autoCapitalize = ask == Ask.Name,
                showBackButton = ask == Ask.NewChat) { r ->
                viewModel.answered(ask, (r as? LightTextEditResult.Submitted)?.text?.trim())
            }
        }
        LightTheme(colors = colors) {
            Column(Modifier.fillMaxSize().background(LightThemeTokens.colors.background)) {
                LightTopBar(
                    center = LightTopBarCenter.Text("Siegel"),
                    rightButton = if (state.chats.isNotEmpty() || (!state.loading && state.ask == null))
                        LightBarButton.LightIcon(LightIcons.COMPOSE_MESSAGE, onClick = viewModel::newChat, contentDescription = "New chat")
                    else null,
                )
                state.note?.let {
                    LightText(it, LightTextVariant.Detail, Modifier.padding(horizontal = 1f.gridUnitsAsDp()).lightClickable { viewModel.retry() })
                }
                when {
                    state.loading -> Centered("…")
                    state.chats.isEmpty() -> Centered("No chats yet. Start one with someone's username.")
                    else -> LazyColumn(Modifier.fillMaxWidth()) {
                        items(state.chats, key = { it.groupId }) { c ->
                            Column(
                                Modifier.fillMaxWidth()
                                    .lightClickable { navigateTo({ a: SealedLightActivity -> ChatScreen(a, c) as SimpleLightScreen<Unit> }) }
                                    .padding(horizontal = 1f.gridUnitsAsDp(), vertical = 0.5f.gridUnitsAsDp()),
                            ) {
                                LightText(
                                    (if (c.unread > 0) "● " else "") + c.name(),
                                    LightTextVariant.Heading, maxLines = 1, overflow = TextOverflow.Ellipsis,
                                )
                                LightText(
                                    if (c.request) "Wants to chat with you" else c.last?.shown().orEmpty(),
                                    LightTextVariant.Detail, lighten = true, maxLines = 1, overflow = TextOverflow.Ellipsis,
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun Centered(text: String) = Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
    LightText(text, LightTextVariant.Copy, Modifier.padding(horizontal = 1f.gridUnitsAsDp()), align = TextAlign.Center)
}

fun Chat.name(): String = title ?: username?.let { "@$it" } ?: if (isGroup) "Group" else "Someone"

class ChatsViewModel(private val filesDir: File, private val store: DataStore<Preferences>) : LightViewModel<Unit>() {
    val state = MutableStateFlow(ChatsState())
    private var phone = ""
    private var code = ""

    init {
        viewModelScope.launch {
            Siegel.events.collect { e ->
                if (e["type"]?.jsonPrimitive?.content == "deregistered") start() else refresh()
            }
        }
    }

    fun shown() {
        viewModelScope.launch { start() }
    }

    fun retry() = shown()

    private suspend fun start() {
        try {
            Siegel.open(filesDir, store)
            val registered = Siegel.call("isRegistered").jsonPrimitive.content == "true"
            val named = runCatching { Siegel.call("username").jsonPrimitive.content }.getOrNull()
            when {
                !registered -> ask(Ask.Phone)
                named == null || named == "null" -> ask(Ask.Name)
                else -> {
                    Siegel.startStream()
                    Siegel.call("resumeSending")
                    refresh()
                }
            }
        } catch (e: Exception) {
            state.value = state.value.copy(loading = false, note = explain(e))
        }
    }

    private suspend fun refresh() {
        runCatching { Siegel.chats() }.onSuccess { state.value = state.value.copy(loading = false, chats = it, ask = null) }
    }

    private fun ask(a: Ask, note: String? = null) {
        state.value = state.value.copy(loading = false, ask = a, note = note)
    }

    fun newChat() = ask(Ask.NewChat)

    fun answered(a: Ask, text: String?) {
        state.value = state.value.copy(ask = null)
        if (text.isNullOrEmpty()) {
            if (a != Ask.NewChat) ask(a) // sign-up can't be skipped
            return
        }
        viewModelScope.launch {
            try {
                when (a) {
                    Ask.Phone -> {
                        phone = text.replace(" ", "")
                        Siegel.call("requestOtp", buildJsonObject { put("phone", phone) })
                        ask(Ask.Code, "Code sent to $phone")
                    }
                    Ask.Code, Ask.Pin -> {
                        if (a == Ask.Code) code = text
                        try {
                            Siegel.call("verify", buildJsonObject {
                                put("phone", phone); put("otp", code); if (a == Ask.Pin) put("pin", text)
                            })
                            ask(Ask.Name)
                        } catch (e: CoreError) {
                            if (e.code == "registration_lock_required") ask(Ask.Pin, "This number has a Registration Lock PIN.")
                            else throw e
                        }
                    }
                    Ask.Name -> {
                        Siegel.call("setDisplayName", buildJsonObject { put("name", text) })
                        ask(Ask.Username)
                    }
                    Ask.Username -> {
                        Siegel.call("setUsername", buildJsonObject { put("username", text.removePrefix("@")) })
                        state.value = state.value.copy(note = null)
                        start()
                    }
                    Ask.NewChat -> {
                        Siegel.call("startChat", buildJsonObject { put("username", text.removePrefix("@")) })
                        refresh()
                    }
                }
            } catch (e: Exception) {
                // The same question again, with what went wrong.
                ask(if (a == Ask.Pin) Ask.Pin else if (a == Ask.Code && (e as? CoreError)?.code != "otp_invalid") Ask.Phone else a, explain(e))
            }
        }
    }
}
