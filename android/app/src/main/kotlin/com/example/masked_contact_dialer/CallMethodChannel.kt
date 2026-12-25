package com.example.masked_contact_dialer

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.Manifest
import android.content.pm.PackageManager
import android.provider.Settings
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.MethodChannel
import android.os.Build

class CallMethodChannel(private val context: Context) {
    
    fun makeCall(phoneNumber: String, result: MethodChannel.Result) {
        try {
            // Check if we have CALL_PHONE permission
            if (ContextCompat.checkSelfPermission(context, Manifest.permission.CALL_PHONE) 
                != PackageManager.PERMISSION_GRANTED) {
                result.error("PERMISSION_DENIED", "CALL_PHONE permission not granted", null)
                return
            }
            
            // Make the actual call using ACTION_CALL
            val intent = Intent(Intent.ACTION_CALL).apply {
                data = Uri.parse("tel:$phoneNumber")
                flags = Intent.FLAG_ACTIVITY_NEW_TASK
            }
            
            context.startActivity(intent)
            result.success(true)
        } catch (e: SecurityException) {
            result.error("PERMISSION_ERROR", "Permission denied: ${e.message}", null)
        } catch (e: Exception) {
            result.error("CALL_ERROR", "Failed to make call: ${e.message}", null)
        }
    }
    
    fun showOverlay(contactName: String, maskedNumber: String, result: MethodChannel.Result) {
        try {
            // Check if we have overlay permission
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                if (!Settings.canDrawOverlays(context)) {
                    result.error("OVERLAY_PERMISSION_DENIED", "Overlay permission not granted", null)
                    return
                }
            }
            
            // Start overlay service
            val intent = Intent(context, OverlayService::class.java).apply {
                action = OverlayService.ACTION_SHOW_OVERLAY
                putExtra(OverlayService.EXTRA_CONTACT_NAME, contactName)
                putExtra(OverlayService.EXTRA_MASKED_NUMBER, maskedNumber)
            }
            
            context.startService(intent)
            result.success(true)
        } catch (e: Exception) {
            result.error("OVERLAY_ERROR", "Failed to show overlay: ${e.message}", null)
        }
    }
    
    fun hideOverlay(result: MethodChannel.Result) {
        try {
            val intent = Intent(context, OverlayService::class.java).apply {
                action = OverlayService.ACTION_HIDE_OVERLAY
            }
            context.startService(intent)
            result.success(true)
        } catch (e: Exception) {
            result.error("OVERLAY_ERROR", "Failed to hide overlay: ${e.message}", null)
        }
    }
    
    fun checkOverlayPermission(result: MethodChannel.Result) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                result.success(Settings.canDrawOverlays(context))
            } else {
                result.success(true) // Permission not needed on older Android
            }
        } catch (e: Exception) {
            result.success(false)
        }
    }
    
    fun requestOverlayPermission(result: MethodChannel.Result) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                val intent = Intent(
                    Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                    Uri.parse("package:${context.packageName}")
                ).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK
                }
                context.startActivity(intent)
            }
            result.success(true)
        } catch (e: Exception) {
            result.error("PERMISSION_ERROR", "Failed to request overlay permission: ${e.message}", null)
        }
    }
    
    fun canMakeCalls(result: MethodChannel.Result) {
        try {
            val hasPermission = ContextCompat.checkSelfPermission(
                context, 
                Manifest.permission.CALL_PHONE
            ) == PackageManager.PERMISSION_GRANTED
            
            result.success(hasPermission)
        } catch (e: Exception) {
            result.success(false)
        }
    }
    
    fun requestCallPermission(result: MethodChannel.Result) {
        // Permission request should be handled by Flutter side using permission_handler
        result.success(true)
    }
}
