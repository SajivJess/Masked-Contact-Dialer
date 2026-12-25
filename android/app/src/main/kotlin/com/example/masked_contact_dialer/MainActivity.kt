package com.example.masked_contact_dialer

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel

class MainActivity : FlutterActivity() {
    
    private val METHOD_CHANNEL = "com.example.masked_contact_dialer/call"
    private val EVENT_CHANNEL = "com.example.masked_contact_dialer/phone_state"
    private var methodChannel: MethodChannel? = null
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        val callMethodChannel = CallMethodChannel(this)
        
        // Method channel for making calls
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "makeCall" -> {
                    val phoneNumber = call.argument<String>("phoneNumber")
                    if (phoneNumber != null) {
                        callMethodChannel.makeCall(phoneNumber, result)
                    } else {
                        result.error("INVALID_ARGUMENT", "Phone number is required", null)
                    }
                }
                "canMakeCalls" -> {
                    callMethodChannel.canMakeCalls(result)
                }
                "showOverlay" -> {
                    val contactName = call.argument<String>("contactName") ?: "Unknown"
                    val maskedNumber = call.argument<String>("maskedNumber") ?: ""
                    callMethodChannel.showOverlay(contactName, maskedNumber, result)
                }
                "hideOverlay" -> {
                    callMethodChannel.hideOverlay(result)
                }
                "checkOverlayPermission" -> {
                    callMethodChannel.checkOverlayPermission(result)
                }
                "requestOverlayPermission" -> {
                    callMethodChannel.requestOverlayPermission(result)
                }
                "keepScreenOn" -> {
                    // Keep the activity on top and screen on
                    window.addFlags(android.view.WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    window.addFlags(android.view.WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED)
                    window.addFlags(android.view.WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
        
        // Event channel for phone state monitoring
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(PhoneStateHandler(this))
    }
    
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleIntent(intent)
    }
    
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIntent(intent)
    }
    
    private fun handleIntent(intent: Intent?) {
        if (intent?.action == Intent.ACTION_DIAL || intent?.action == Intent.ACTION_VIEW) {
            val phoneNumber = intent.data?.schemeSpecificPart
            if (phoneNumber != null) {
                // Send the phone number to Flutter
                methodChannel?.invokeMethod("incomingDialIntent", phoneNumber)
            }
        }
    }
}
