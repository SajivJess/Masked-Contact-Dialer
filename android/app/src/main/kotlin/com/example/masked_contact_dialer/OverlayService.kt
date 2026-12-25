package com.example.masked_contact_dialer

import android.app.Service
import android.content.Intent
import android.graphics.PixelFormat
import android.os.Build
import android.os.IBinder
import android.view.Gravity
import android.view.LayoutInflater
import android.view.View
import android.view.WindowManager
import android.widget.TextView
import java.util.Timer
import java.util.TimerTask

class OverlayService : Service() {
    
    private var windowManager: WindowManager? = null
    private var overlayView: View? = null
    private var callDuration = 0
    private var timer: Timer? = null
    
    companion object {
        const val EXTRA_CONTACT_NAME = "contact_name"
        const val EXTRA_MASKED_NUMBER = "masked_number"
        const val ACTION_SHOW_OVERLAY = "SHOW_OVERLAY"
        const val ACTION_HIDE_OVERLAY = "HIDE_OVERLAY"
    }
    
    override fun onBind(intent: Intent?): IBinder? = null
    
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_SHOW_OVERLAY -> {
                val contactName = intent.getStringExtra(EXTRA_CONTACT_NAME) ?: "Unknown"
                val maskedNumber = intent.getStringExtra(EXTRA_MASKED_NUMBER) ?: ""
                showOverlay(contactName, maskedNumber)
            }
            ACTION_HIDE_OVERLAY -> {
                hideOverlay()
                stopSelf()
            }
        }
        return START_NOT_STICKY
    }
    
    private fun showOverlay(contactName: String, maskedNumber: String) {
        if (overlayView != null) return // Already showing
        
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        
        // Inflate custom layout
        overlayView = LayoutInflater.from(this).inflate(
            R.layout.overlay_call_screen, null
        ).apply {
            // Set contact name
            findViewById<TextView>(R.id.contact_name)?.text = contactName
            
            // Set masked phone number
            findViewById<TextView>(R.id.phone_number)?.text = maskedNumber
            
            // Set avatar initial (first letter of name)
            findViewById<TextView>(R.id.avatar)?.text = 
                if (contactName.isNotEmpty()) contactName[0].toString().uppercase() else "?"
            
            // Set initial duration
            findViewById<TextView>(R.id.call_duration)?.text = "00:00"
            
            // End call button click listener
            findViewById<View>(R.id.end_call_button)?.setOnClickListener {
                hideOverlay()
                stopSelf()
            }
        }
        
        // Set window parameters
        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            } else {
                @Suppress("DEPRECATION")
                WindowManager.LayoutParams.TYPE_PHONE
            },
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON or
                    WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                    WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
            PixelFormat.TRANSLUCENT
        )
        
        params.gravity = Gravity.CENTER
        
        // Add view to window
        windowManager?.addView(overlayView, params)
        
        // Start timer
        startCallTimer()
    }
    
    private fun startCallTimer() {
        timer?.cancel()
        callDuration = 0
        timer = Timer()
        timer?.scheduleAtFixedRate(object : TimerTask() {
            override fun run() {
                callDuration++
                updateDuration()
            }
        }, 1000, 1000)
    }
    
    private fun updateDuration() {
        overlayView?.findViewById<TextView>(R.id.call_duration)?.post {
            val minutes = callDuration / 60
            val seconds = callDuration % 60
            overlayView?.findViewById<TextView>(R.id.call_duration)?.text = 
                String.format("%02d:%02d", minutes, seconds)
        }
    }
    
    private fun hideOverlay() {
        timer?.cancel()
        timer = null
        
        overlayView?.let {
            windowManager?.removeView(it)
            overlayView = null
        }
    }
    
    override fun onDestroy() {
        super.onDestroy()
        hideOverlay()
    }
}
