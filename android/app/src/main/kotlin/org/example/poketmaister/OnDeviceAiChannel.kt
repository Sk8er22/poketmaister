package org.example.poketmaister

import android.content.Context
import com.google.firebase.FirebaseApp
import com.google.firebase.FirebaseOptions
import com.google.firebase.ai.FirebaseAI
import com.google.firebase.ai.GenerativeModel
import com.google.firebase.ai.InferenceMode
import com.google.firebase.ai.OnDeviceConfig
import com.google.firebase.ai.OnDeviceModelOption
import com.google.firebase.ai.OnDeviceModelStatus
import com.google.firebase.ai.type.PublicPreviewAPI
import com.google.firebase.appcheck.FirebaseAppCheck
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.launch

@OptIn(PublicPreviewAPI::class)
internal class OnDeviceAiChannel(private val context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "org.example.poketmaister/on_device_ai")
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private val generations = mutableMapOf<String, Job>()
    private var model: GenerativeModel? = null
    private var configuredOptions: FirebaseOptions? = null
    private var debugProvider: Boolean? = null

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "status", "prepare" -> {
                    val args = call.arguments as? Map<*, *>
                    if (args == null) {
                        result.success("configurationRequired")
                    } else {
                        scope.launch {
                            try {
                                val selected = configure(args)
                                if (selected == null) {
                                    result.success("configurationRequired")
                                } else {
                                    val extension = selected.onDeviceExtension
                                    if (extension == null) {
                                        result.success("unavailable")
                                    } else {
                                        val state = extension.checkStatus()
                                        if (call.method == "prepare" && state == OnDeviceModelStatus.DOWNLOADABLE) {
                                            extension.download().collect { }
                                        }
                                        result.success(status(extension.checkStatus()))
                                    }
                                }
                            } catch (e: CancellationException) {
                                throw e
                            } catch (_: Exception) {
                                result.success("unavailable")
                            }
                        }
                    }
                }
                "cancel" -> {
                    (call.arguments as? String)?.let { generations[it]?.cancel() }
                    result.success(null)
                }
                "generate" -> {
                    val args = call.arguments as? Map<*, *>
                    val requestId = args?.get("requestId") as? String
                    val prompt = args?.get("prompt") as? String
                    val schema = args?.get("schema") as? String
                    val selected = model
                    if (requestId.isNullOrBlank() || generations.containsKey(requestId) ||
                        prompt.isNullOrBlank() || schema.isNullOrBlank()) {
                        result.error("invalidArguments", "A unique request ID, prompt, and JSON schema are required.", null)
                    } else if (selected == null) {
                        result.error("configurationRequired", "Configure the on-device model first.", null)
                    } else {
                        val generation = scope.launch(start = CoroutineStart.LAZY) {
                            try {
                                val text = generateCoachOutput(selected, prompt, schema)
                                ensureActive()
                                result.success(text)
                            } catch (e: CancellationException) {
                                result.error("cancelled", "The on-device request was cancelled.", null)
                                throw e
                            } catch (_: Exception) {
                                result.error("inferenceFailed", "On-device inference failed.", null)
                            } finally {
                                generations.remove(requestId)
                            }
                        }
                        generations[requestId] = generation
                        generation.start()
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun configure(args: Map<*, *>): GenerativeModel? {
        fun field(key: String): String? = (args[key] as? String)?.trim()?.takeIf {
            it.isNotEmpty() && !it.contains("YOUR_", ignoreCase = true) && !it.contains("placeholder", ignoreCase = true)
        }
        val apiKey = field("apiKey") ?: return null
        val projectId = field("projectId") ?: return null
        val appId = field("androidAppId") ?: return null
        val senderId = field("messagingSenderId") ?: return null
        val requestedDebug = args["appCheckDebug"] == true && BuildConfig.DEBUG
        val options = FirebaseOptions.Builder().setApiKey(apiKey).setProjectId(projectId)
            .setApplicationId(appId).setGcmSenderId(senderId).build()
        if (model != null) {
            if (configuredOptions != options || debugProvider != requestedDebug) return null
            return model
        }
        val app = FirebaseApp.getApps(context).firstOrNull { it.name == APP_NAME }
            ?: FirebaseApp.initializeApp(context, options, APP_NAME)
        if (app.options != options) return null
        FirebaseAppCheck.getInstance(app).installAppCheckProviderFactory(appCheckFactory(requestedDebug))
        configuredOptions = options
        debugProvider = requestedDebug
        return FirebaseAI.getInstance(app).generativeModel(
            // SDK 18.2.0 requires the parameter even when ONLY_ON_DEVICE ignores it.
            modelName = "",
            onDeviceConfig = OnDeviceConfig(
                mode = InferenceMode.ONLY_ON_DEVICE,
                modelOption = OnDeviceModelOption.PREVIEW,
            )
        ).also { model = it }
    }

    private fun status(value: OnDeviceModelStatus): String = when (value) {
        OnDeviceModelStatus.AVAILABLE -> "ready"
        OnDeviceModelStatus.DOWNLOADABLE -> "downloadable"
        OnDeviceModelStatus.DOWNLOADING -> "downloading"
        else -> "unavailable"
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        scope.cancel()
    }

    companion object {
        private const val APP_NAME = "poketmaister-on-device"
    }
}
