package com.ma.expensy

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import androidx.activity.result.IntentSenderRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import com.google.mlkit.vision.documentscanner.GmsDocumentScannerOptions
import com.google.mlkit.vision.documentscanner.GmsDocumentScanning
import com.google.mlkit.vision.documentscanner.GmsDocumentScanningResult
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import kotlin.math.max

/**
 * Bridges native Android capabilities to Dart:
 *  - Quick Add widget / shortcuts (MethodChannel + EventChannel)
 *  - Biometric authentication & FLAG_SECURE privacy screen (App Lock)
 *  - ML Kit Document Scanner, offline OCR, and JPEG compression (Invoices Vault)
 */
class MainActivity : FlutterFragmentActivity() {
    private val methodChannelName = "com.ma.expensy/quick_add"
    private val eventChannelName = "com.ma.expensy/quick_add_stream"
    private val securityChannelName = "com.ma.expensy/security"
    private val invoicesChannelName = "com.ma.expensy/invoices"

    private val nativePrefsName = "expensy_native_prefs"
    private val privacyScreenPrefKey = "privacy_screen_enabled"

    private var pendingScanResult: MethodChannel.Result? = null
    private var pendingCameraFile: File? = null
    private var eventSink: EventChannel.EventSink? = null

    private val docScannerLauncher = registerForActivityResult(
        ActivityResultContracts.StartIntentSenderForResult()
    ) { activityResult ->
        val pending = pendingScanResult
        pendingScanResult = null
        if (pending == null) return@registerForActivityResult

        if (activityResult.resultCode != Activity.RESULT_OK || activityResult.data == null) {
            pending.success(mapOf("status" to "cancelled"))
            return@registerForActivityResult
        }

        val scanResult = GmsDocumentScanningResult.fromActivityResultIntent(activityResult.data)
        val pages = scanResult?.pages
        if (pages.isNullOrEmpty()) {
            pending.success(mapOf("status" to "cancelled"))
            return@registerForActivityResult
        }

        val outPaths = ArrayList<String>()
        val scanDir = File(cacheDir, "scanned_invoices").apply { mkdirs() }
        val ts = System.currentTimeMillis()
        for ((index, page) in pages.withIndex()) {
            try {
                val destFile = File(scanDir, "scan_${ts}_$index.jpg")
                copyAndCompressUri(page.imageUri, destFile, 1600, 78)
                if (destFile.exists()) outPaths.add(destFile.absolutePath)
            } catch (_: Exception) {
            }
        }

        if (outPaths.isEmpty()) {
            pending.success(mapOf("status" to "error", "message" to "Could not save scanned pages."))
            return@registerForActivityResult
        }

        runOcrInternal(outPaths.first()) { text ->
            pending.success(
                mapOf(
                    "status" to "ok",
                    "filePaths" to outPaths,
                    "ocrText" to text
                )
            )
        }
    }

    private val cameraFallbackLauncher = registerForActivityResult(
        ActivityResultContracts.TakePicture()
    ) { success ->
        val pending = pendingScanResult
        val rawFile = pendingCameraFile
        pendingScanResult = null
        pendingCameraFile = null
        if (pending == null) return@registerForActivityResult

        if (!success || rawFile == null || !rawFile.exists() || rawFile.length() == 0L) {
            rawFile?.delete()
            pending.success(mapOf("status" to "cancelled"))
            return@registerForActivityResult
        }

        val scanDir = File(cacheDir, "scanned_invoices").apply { mkdirs() }
        val destFile = File(scanDir, "cam_${System.currentTimeMillis()}.jpg")
        val compressed = try {
            compressImage(rawFile.absolutePath, destFile.absolutePath, 1600, 78)
        } catch (_: Exception) {
            false
        }
        val finalPath = if (compressed && destFile.exists()) {
            rawFile.delete()
            destFile.absolutePath
        } else {
            rawFile.absolutePath
        }

        runOcrInternal(finalPath) { text ->
            pending.success(
                mapOf(
                    "status" to "ok",
                    "filePaths" to listOf(finalPath),
                    "ocrText" to text
                )
            )
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Re-apply persisted privacy flag before the first Flutter frame renders.
        val prefs = getSharedPreferences(nativePrefsName, Context.MODE_PRIVATE)
        if (prefs.getBoolean(privacyScreenPrefKey, false)) {
            applyPrivacyFlag(true)
        }
    }

    private fun applyPrivacyFlag(enabled: Boolean) {
        if (enabled) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                setRecentsScreenshotEnabled(false)
            }
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                setRecentsScreenshotEnabled(true)
            }
        }
    }

    private fun isOnWifi(): Boolean {
        val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager ?: return false
        val network = cm.activeNetwork ?: return false
        val caps = cm.getNetworkCapabilities(network) ?: return false
        return caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        // ── Quick Add Widget & App Shortcuts ─────────────────────────────────
        MethodChannel(messenger, methodChannelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "getInitialRoute") {
                    result.success(extractRoute(intent))
                } else {
                    result.notImplemented()
                }
            }

        EventChannel(messenger, eventChannelName)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                }
            })

        // ── Security & Biometric App Lock ────────────────────────────────────
        MethodChannel(messenger, securityChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "canUseBiometrics" -> {
                        val bm = BiometricManager.from(this)
                        val authenticators = BiometricManager.Authenticators.BIOMETRIC_STRONG or
                            BiometricManager.Authenticators.BIOMETRIC_WEAK
                        result.success(bm.canAuthenticate(authenticators) == BiometricManager.BIOMETRIC_SUCCESS)
                    }
                    "authenticateBiometric" -> {
                        val title = call.argument<String>("title") ?: "Unlock Expensy"
                        val subtitle = call.argument<String>("subtitle") ?: "Authenticate to continue"
                        val cancelLabel = call.argument<String>("cancelLabel") ?: "Use PIN"
                        showBiometricPrompt(title, subtitle, cancelLabel, result)
                    }
                    "setSecureFlag" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        val prefs = getSharedPreferences(nativePrefsName, Context.MODE_PRIVATE)
                        prefs.edit().putBoolean(privacyScreenPrefKey, enabled).apply()
                        runOnUiThread {
                            applyPrivacyFlag(enabled)
                            result.success(true)
                        }
                    }
                    "isOnWifi" -> {
                        result.success(isOnWifi())
                    }
                    else -> result.notImplemented()
                }
            }

        // ── Invoices Vault: ML Kit Document Scanner + Offline OCR ────────────
        MethodChannel(messenger, invoicesChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "scanDocument" -> launchDocumentScanner(result)
                    "runOcrOnImage" -> {
                        val path = call.argument<String>("path")
                        if (path.isNullOrEmpty()) {
                            result.success("")
                        } else {
                            runOcrOnFile(path, result)
                        }
                    }
                    "compressInvoiceImage" -> {
                        val source = call.argument<String>("sourcePath")
                        val dest = call.argument<String>("destPath")
                        val maxDim = call.argument<Int>("maxDim") ?: 1600
                        val quality = call.argument<Int>("quality") ?: 78
                        if (source.isNullOrEmpty() || dest.isNullOrEmpty()) {
                            result.success(false)
                        } else {
                            try {
                                val ok = compressImage(source, dest, maxDim, quality)
                                result.success(ok)
                            } catch (e: Exception) {
                                result.success(false)
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun showBiometricPrompt(
        title: String,
        subtitle: String,
        cancelLabel: String,
        result: MethodChannel.Result
    ) {
        val executor = ContextCompat.getMainExecutor(this)
        var answered = false
        val prompt = BiometricPrompt(
            this,
            executor,
            object : BiometricPrompt.AuthenticationCallback() {
                override fun onAuthenticationSucceeded(authResult: BiometricPrompt.AuthenticationResult) {
                    if (!answered) {
                        answered = true
                        result.success(true)
                    }
                }

                override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                    if (!answered) {
                        answered = true
                        result.success(false)
                    }
                }

                override fun onAuthenticationFailed() {
                    // User can retry inside the system biometric dialog
                }
            }
        )
        val info = BiometricPrompt.PromptInfo.Builder()
            .setTitle(title)
            .setSubtitle(subtitle)
            .setNegativeButtonText(cancelLabel)
            .setAllowedAuthenticators(
                BiometricManager.Authenticators.BIOMETRIC_STRONG or
                    BiometricManager.Authenticators.BIOMETRIC_WEAK
            )
            .build()
        prompt.authenticate(info)
    }

    private fun launchDocumentScanner(result: MethodChannel.Result) {
        if (pendingScanResult != null) {
            result.error("BUSY", "Scanner is already open", null)
            return
        }
        val options = GmsDocumentScannerOptions.Builder()
            .setGalleryImportAllowed(true)
            .setPageLimit(5)
            .setResultFormats(GmsDocumentScannerOptions.RESULT_FORMAT_JPEG)
            .setScannerMode(GmsDocumentScannerOptions.SCANNER_MODE_FULL)
            .build()

        val scanner = GmsDocumentScanning.getClient(options)
        scanner.getStartScanIntent(this)
            .addOnSuccessListener { intentSender ->
                pendingScanResult = result
                try {
                    val req = IntentSenderRequest.Builder(intentSender).build()
                    docScannerLauncher.launch(req)
                } catch (_: Exception) {
                    pendingScanResult = null
                    launchCameraFallback(result)
                }
            }
            .addOnFailureListener {
                // Automatic fallback when Play Services ML Kit Document Scanner is unavailable/offline
                launchCameraFallback(result)
            }
    }

    private fun launchCameraFallback(result: MethodChannel.Result) {
        try {
            val scanDir = File(cacheDir, "scanned_invoices").apply { mkdirs() }
            val photoFile = File(scanDir, "raw_cam_${System.currentTimeMillis()}.jpg")
            val photoUri = FileProvider.getUriForFile(
                this,
                "${packageName}.fileprovider",
                photoFile
            )
            pendingCameraFile = photoFile
            pendingScanResult = result
            cameraFallbackLauncher.launch(photoUri)
        } catch (e: Exception) {
            pendingCameraFile = null
            pendingScanResult = null
            result.success(
                mapOf(
                    "status" to "error",
                    "message" to (e.message ?: "Camera unavailable")
                )
            )
        }
    }

    private fun copyAndCompressUri(uri: Uri, dest: File, maxDim: Int, quality: Int) {
        val rawBytes = contentResolver.openInputStream(uri)?.use { it.readBytes() } ?: return
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(rawBytes, 0, rawBytes.size, bounds)
        var sampleSize = 1
        while (max(bounds.outWidth / sampleSize, bounds.outHeight / sampleSize) > maxDim * 2) {
            sampleSize *= 2
        }
        val opts = BitmapFactory.Options().apply { inSampleSize = sampleSize }
        val decoded = BitmapFactory.decodeByteArray(rawBytes, 0, rawBytes.size, opts) ?: return
        val scaled = scaleBitmap(decoded, maxDim)
        FileOutputStream(dest).use { out ->
            scaled.compress(Bitmap.CompressFormat.JPEG, quality, out)
        }
        if (scaled != decoded) decoded.recycle()
        scaled.recycle()
    }

    private fun compressImage(sourcePath: String, destPath: String, maxDim: Int, quality: Int): Boolean {
        val srcFile = File(sourcePath)
        if (!srcFile.exists()) return false
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(sourcePath, bounds)
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return false
        var sampleSize = 1
        while (max(bounds.outWidth / sampleSize, bounds.outHeight / sampleSize) > maxDim * 2) {
            sampleSize *= 2
        }
        val opts = BitmapFactory.Options().apply { inSampleSize = sampleSize }
        val decoded = BitmapFactory.decodeFile(sourcePath, opts) ?: return false
        val scaled = scaleBitmap(decoded, maxDim)
        val destFile = File(destPath)
        destFile.parentFile?.mkdirs()
        FileOutputStream(destFile).use { out ->
            scaled.compress(Bitmap.CompressFormat.JPEG, quality, out)
        }
        if (scaled != decoded) decoded.recycle()
        scaled.recycle()
        return destFile.exists()
    }

    private fun scaleBitmap(src: Bitmap, maxDim: Int): Bitmap {
        val w = src.width
        val h = src.height
        val largest = max(w, h)
        if (largest <= maxDim) return src
        val ratio = maxDim.toFloat() / largest.toFloat()
        val newW = (w * ratio).toInt().coerceAtLeast(1)
        val newH = (h * ratio).toInt().coerceAtLeast(1)
        return Bitmap.createScaledBitmap(src, newW, newH, true)
    }

    private fun runOcrOnFile(path: String, result: MethodChannel.Result) {
        runOcrInternal(path) { text ->
            result.success(text)
        }
    }

    private fun runOcrInternal(path: String, callback: (String) -> Unit) {
        try {
            val file = File(path)
            if (!file.exists()) {
                callback("")
                return
            }
            val image = InputImage.fromFilePath(this, Uri.fromFile(file))
            val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
            recognizer.process(image)
                .addOnSuccessListener { visionText ->
                    callback(visionText.text ?: "")
                }
                .addOnFailureListener {
                    callback("")
                }
        } catch (_: Exception) {
            callback("")
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val route = extractRoute(intent)
        if (route != null) {
            eventSink?.success(route)
        }
    }

    private fun extractRoute(intent: Intent?): String? {
        if (intent == null) return null
        val extraRoute = intent.getStringExtra(QuickAddWidgetProvider.EXTRA_ROUTE)
        if (extraRoute != null) return extraRoute

        return when (intent.action) {
            "com.ma.expensy.ACTION_ADD_EXPENSE" -> "expense"
            "com.ma.expensy.ACTION_ADD_INCOME" -> "income"
            "com.ma.expensy.ACTION_TRANSFER" -> "transfer"
            "com.ma.expensy.ACTION_PRESETS" -> "presets"
            "com.ma.expensy.ACTION_QUICK_ADD" -> "quick_add_transaction"
            else -> null
        }
    }
}
