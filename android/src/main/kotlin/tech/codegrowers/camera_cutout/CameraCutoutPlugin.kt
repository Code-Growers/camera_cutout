package tech.codegrowers.camera_cutout

import android.app.Activity
import android.view.View
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class CameraCutoutPlugin :
    FlutterPlugin,
    MethodChannel.MethodCallHandler,
    EventChannel.StreamHandler,
    ActivityAware {
    private val reader = CameraCutoutReader()
    private lateinit var methodChannel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private var activity: Activity? = null
    private var observedView: View? = null
    private var eventSink: EventChannel.EventSink? = null
    private var lastEvent: Map<String, Any?>? = null

    private val layoutChangeListener =
        View.OnLayoutChangeListener { view, _, _, _, _, _, _, _, _ -> emit(view) }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel = MethodChannel(binding.binaryMessenger, METHOD_CHANNEL)
        eventChannel = EventChannel(binding.binaryMessenger, EVENT_CHANNEL)
        methodChannel.setMethodCallHandler(this)
        eventChannel.setStreamHandler(this)
    }

    override fun onMethodCall(
        call: MethodCall,
        result: MethodChannel.Result,
    ) {
        when (call.method) {
            "getInfo" -> {
                val view = activity?.window?.decorView
                if (view == null) {
                    result.error(
                        "activity_unavailable",
                        "Camera cutout geometry requires an attached activity.",
                        null,
                    )
                    return
                }
                view.post { result.success(reader.read(view)) }
            }

            else -> result.notImplemented()
        }
    }

    override fun onListen(
        arguments: Any?,
        events: EventChannel.EventSink,
    ) {
        eventSink = events
        lastEvent = null
        observedView?.post { observedView?.let(::emit) }
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
        lastEvent = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        attach(binding.activity)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        detach()
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        attach(binding.activity)
    }

    override fun onDetachedFromActivity() {
        detach()
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        detach()
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
    }

    private fun attach(activity: Activity) {
        detach()
        this.activity = activity
        observedView = activity.window.decorView.also { view ->
            view.addOnLayoutChangeListener(layoutChangeListener)
            view.post {
                view.requestApplyInsets()
                emit(view)
            }
        }
    }

    private fun detach() {
        observedView?.removeOnLayoutChangeListener(layoutChangeListener)
        observedView = null
        activity = null
        lastEvent = null
    }

    private fun emit(view: View) {
        val sink = eventSink ?: return
        val event = reader.read(view)
        if (event != lastEvent) {
            lastEvent = event
            sink.success(event)
        }
    }

    private companion object {
        const val METHOD_CHANNEL = "tech.codegrowers.camera_cutout/methods"
        const val EVENT_CHANNEL = "tech.codegrowers.camera_cutout/events"
    }
}
