package com.focusdraw.app

import android.content.ClipData
import android.content.ClipboardManager
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.provider.MediaStore
import android.provider.Settings
import android.view.KeyEvent
import android.view.MotionEvent
import android.view.WindowManager
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileOutputStream
import java.io.OutputStream

class MainActivity : FlutterActivity() {
    private val OVERLAY_CHANNEL = "com.focusdraw.app/overlay"
    private val STYLUS_CHANNEL = "com.focusdraw.app/stylus"
    private var overlayMethodChannel: MethodChannel? = null
    private var stylusMethodChannel: MethodChannel? = null
    private var initialRoute: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIntent(intent)
    }

    private fun handleIntent(intent: Intent?) {
        if (intent == null) return
        val action = intent.action
        val route = intent.getStringExtra("route")

        if (action == "android.intent.action.CREATE_NOTE" || route == "/overlay") {
            initialRoute = "/overlay"
            overlayMethodChannel?.invokeMethod("onOpenOverlayRequested", null)
        } else if (route == "/whiteboard") {
            initialRoute = "/whiteboard"
            overlayMethodChannel?.invokeMethod("onOpenWhiteboardRequested", null)
        } else if (route == "/blackboard") {
            initialRoute = "/blackboard"
            overlayMethodChannel?.invokeMethod("onOpenBlackboardRequested", null)
        }
    }

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Setup Overlay Channel
        overlayMethodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, OVERLAY_CHANNEL)
        overlayMethodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "getInitialRoute" -> {
                    result.success(initialRoute)
                }
                "checkOverlayPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        result.success(Settings.canDrawOverlays(this))
                    } else {
                        result.success(true)
                    }
                }
                "requestOverlayPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        val intent = Intent(
                            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                            Uri.parse("package:$packageName")
                        )
                        startActivity(intent)
                        result.success(true)
                    } else {
                        result.success(true)
                    }
                }
                "setPassThroughTouch" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    setWindowPassThroughTouch(enabled)
                    result.success(true)
                }
                "saveImageToGallery" -> {
                    val imageBytes = call.argument<ByteArray>("bytes")
                    val fileName = call.argument<String>("fileName") ?: "FocusDraw_${System.currentTimeMillis()}.png"
                    if (imageBytes != null) {
                        val savedPath = saveImageToMediaStore(imageBytes, fileName)
                        if (savedPath != null) {
                            result.success(savedPath)
                        } else {
                            result.error("SAVE_FAILED", "Failed to save image to gallery", null)
                        }
                    } else {
                        result.error("INVALID_DATA", "Image bytes cannot be null", null)
                    }
                }
                "copyImageToClipboard" -> {
                    val imageBytes = call.argument<ByteArray>("bytes")
                    if (imageBytes != null) {
                        val success = copyImageToSystemClipboard(imageBytes)
                        result.success(success)
                    } else {
                        result.error("INVALID_DATA", "Image bytes cannot be null", null)
                    }
                }
                "minimizeApp" -> {
                    moveTaskToBack(true)
                    result.success(true)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }

        // Setup Stylus Hardware Channel
        stylusMethodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, STYLUS_CHANNEL)
    }

    /**
     * Toggles FLAG_NOT_TOUCHABLE on the Android window.
     * When pass-through is active (enabled=true), touch/stylus events pass through
     * to the underlying app so user can interact with background apps without closing drawing!
     */
    private fun setWindowPassThroughTouch(enabled: Boolean) {
        runOnUiThread {
            val window = window ?: return@runOnUiThread
            if (enabled) {
                window.addFlags(WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE)
                window.clearFlags(WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE)
            } else {
                window.clearFlags(WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE)
            }
        }
    }

    /**
     * Handles hardware button presses from Xiaomi Focus Pen or active styluses
     */
    override fun onKeyDown(keyCode: Int, event: KeyEvent?): Boolean {
        when (keyCode) {
            KeyEvent.KEYCODE_STYLUS_BUTTON_PRIMARY -> {
                stylusMethodChannel?.invokeMethod("onStylusButtonPressed", mapOf("button" to "primary"))
                return true
            }
            KeyEvent.KEYCODE_STYLUS_BUTTON_SECONDARY -> {
                stylusMethodChannel?.invokeMethod("onStylusButtonPressed", mapOf("button" to "secondary"))
                return true
            }
            KeyEvent.KEYCODE_STYLUS_BUTTON_TERTIARY -> {
                stylusMethodChannel?.invokeMethod("onStylusButtonPressed", mapOf("button" to "tertiary"))
                return true
            }
            KeyEvent.KEYCODE_STYLUS_BUTTON_TAIL -> {
                stylusMethodChannel?.invokeMethod("onStylusButtonPressed", mapOf("button" to "tail"))
                return true
            }
        }
        return super.onKeyDown(keyCode, event)
    }

    override fun onKeyUp(keyCode: Int, event: KeyEvent?): Boolean {
        when (keyCode) {
            KeyEvent.KEYCODE_STYLUS_BUTTON_PRIMARY -> {
                stylusMethodChannel?.invokeMethod("onStylusButtonReleased", mapOf("button" to "primary"))
                return true
            }
            KeyEvent.KEYCODE_STYLUS_BUTTON_SECONDARY -> {
                stylusMethodChannel?.invokeMethod("onStylusButtonReleased", mapOf("button" to "secondary"))
                return true
            }
        }
        return super.onKeyUp(keyCode, event)
    }

    /**
     * Saves drawing bitmap bytes directly to Android MediaStore Pictures/FocusDraw
     */
    private fun saveImageToMediaStore(bytes: ByteArray, fileName: String): String? {
        val resolver = applicationContext.contentResolver
        val contentValues = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
            put(MediaStore.MediaColumns.MIME_TYPE, "image/png")
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_PICTURES + "/FocusDraw")
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }
        }

        val imageUri: Uri? = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, contentValues)
        if (imageUri == null) return null

        try {
            val outputStream: OutputStream? = resolver.openOutputStream(imageUri)
            outputStream?.use {
                it.write(bytes)
                it.flush()
            }

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                contentValues.clear()
                contentValues.put(MediaStore.MediaColumns.IS_PENDING, 0)
                resolver.update(imageUri, contentValues, null, null)
            }
            return imageUri.toString()
        } catch (e: Exception) {
            e.printStackTrace()
            resolver.delete(imageUri, null, null)
            return null
        }
    }

    /**
     * Copies drawing image to Android clipboard for instant pasting
     */
    private fun copyImageToSystemClipboard(bytes: ByteArray): Boolean {
        try {
            val cacheDir = applicationContext.cacheDir
            val tempFile = File(cacheDir, "copied_drawing_${System.currentTimeMillis()}.png")
            FileOutputStream(tempFile).use { it.write(bytes) }

            val uri = Uri.fromFile(tempFile)
            val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
            val clip = ClipData.newUri(contentResolver, "FocusDraw Note", uri)
            clipboard.setPrimaryClip(clip)
            return true
        } catch (e: Exception) {
            e.printStackTrace()
            return false
        }
    }
}
