package schlk.siegel.light

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.style.TextAlign
import androidx.lifecycle.viewModelScope
import com.thelightphone.sdk.LightScreen
import com.thelightphone.sdk.LightViewModel
import com.thelightphone.sdk.SealedLightActivity
import com.thelightphone.sdk.textentry.LightTextEditResult
import com.thelightphone.sdk.ui.LightBarButton
import com.thelightphone.sdk.ui.LightBottomBar
import com.thelightphone.sdk.ui.LightText
import com.thelightphone.sdk.ui.LightTextVariant
import com.thelightphone.sdk.ui.LightTheme
import com.thelightphone.sdk.ui.LightThemeController
import com.thelightphone.sdk.ui.LightThemeTokens
import com.thelightphone.sdk.ui.LightTopBar
import com.thelightphone.sdk.ui.LightTopBarCenter
import com.thelightphone.sdk.ui.gridUnitsAsDp
import java.time.Instant
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.launch
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.put

data class ChatState(val messages: List<Message> = emptyList(), val request: Boolean, val note: String? = null)

/** One chat: its messages (newest at the bottom), and Write to send; a request asks first. */
class ChatScreen(sealedActivity: SealedLightActivity, private val chat: Chat) :
    LightScreen<Unit, ChatViewModel>(sealedActivity) {
    override val viewModelClass: Class<ChatViewModel> get() = ChatViewModel::class.java
    override fun createViewModel() = ChatViewModel(chat)

    override fun willShow() = viewModel.shown()
    override fun onAppPause() = Siegel.stopStream()

    private fun write() = editText(title = "Message", text = "", singleLine = false, submitLabel = "SEND") { r ->
        if (r is LightTextEditResult.Submitted) viewModel.send(r.text.trim())
    }

    @Composable
    override fun Content() {
        val colors by LightThemeController.colors.collectAsState()
        val state by viewModel.state.collectAsState()
        val list = rememberLazyListState()
        LaunchedEffect(state.messages.size) {
            if (state.messages.isNotEmpty()) list.scrollToItem(state.messages.lastIndex)
        }
        LightTheme(colors = colors) {
            Column(Modifier.fillMaxSize().background(LightThemeTokens.colors.background)) {
                LightTopBar(center = LightTopBarCenter.Text(chat.name()))
                state.note?.let { LightText(it, LightTextVariant.Detail, Modifier.padding(horizontal = 1f.gridUnitsAsDp())) }
                LazyColumn(Modifier.weight(1f).fillMaxWidth(), state = list) {
                    items(state.messages, key = { it.id }) { m -> Bubble(m, chat.isGroup) }
                }
                LightBottomBar(
                    items = listOf(
                        when {
                            state.request -> LightBarButton.Text("ACCEPT", onClick = viewModel::accept)
                            chat.left -> null
                            else -> LightBarButton.Text("WRITE", onClick = ::write)
                        },
                    ),
                )
            }
        }
    }
}

private val time = DateTimeFormatter.ofPattern("HH:mm")

@Composable
private fun Bubble(m: Message, group: Boolean) {
    val pad = 1f.gridUnitsAsDp()
    Column(Modifier.fillMaxWidth().padding(horizontal = pad, vertical = 0.25f.gridUnitsAsDp())) {
        val who = if (m.outgoing) "You" else if (group) m.senderName ?: "Someone" else null
        val status = when (m.status) {
            "sending" -> " · sending"
            "failed" -> " · not sent"
            "read" -> " · read"
            else -> ""
        }
        val at = time.format(Instant.ofEpochMilli(m.sentAt).atZone(ZoneId.systemDefault()))
        LightText(
            listOfNotNull(who, at).joinToString(" · ") + (if (m.outgoing) status else ""),
            LightTextVariant.Fine, lighten = true, align = if (m.outgoing) TextAlign.End else TextAlign.Start,
            modifier = Modifier.fillMaxWidth(),
        )
        LightText(
            m.shown() + if (m.edited && !m.deleted) " (edited)" else "",
            LightTextVariant.Copy, align = if (m.outgoing) TextAlign.End else TextAlign.Start,
            modifier = Modifier.fillMaxWidth(),
        )
    }
}

class ChatViewModel(private val chat: Chat) : LightViewModel<Unit>() {
    val state = MutableStateFlow(ChatState(request = chat.request))
    private val args get() = buildJsonObject { put("groupId", chat.groupId) }

    init {
        viewModelScope.launch {
            Siegel.events.collect { e ->
                if (e["groupId"]?.jsonPrimitive?.content == chat.groupId) load()
            }
        }
    }

    fun shown() {
        viewModelScope.launch {
            Siegel.startStream()
            load()
        }
    }

    private suspend fun load() {
        try {
            state.value = state.value.copy(messages = Siegel.messages(chat.groupId))
            if (!state.value.request) Siegel.call("markRead", args)
        } catch (e: Exception) {
            state.value = state.value.copy(note = explain(e))
        }
    }

    fun send(text: String) {
        if (text.isEmpty()) return
        viewModelScope.launch {
            try {
                Siegel.call("sendText", buildJsonObject { put("groupId", chat.groupId); put("text", text) })
                state.value = state.value.copy(note = null)
            } catch (e: Exception) {
                state.value = state.value.copy(note = explain(e))
            }
            load()
        }
    }

    fun accept() {
        viewModelScope.launch {
            try {
                Siegel.call("accept", args)
                state.value = state.value.copy(request = false, note = null)
            } catch (e: Exception) {
                state.value = state.value.copy(note = explain(e))
            }
            load()
        }
    }
}
