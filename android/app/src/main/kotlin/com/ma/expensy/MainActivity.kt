package com.ma.expensy

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.util.Log
import android.view.WindowManager
import androidx.activity.result.IntentSenderRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import androidx.exifinterface.media.ExifInterface
import com.google.android.gms.tasks.Tasks
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.documentscanner.GmsDocumentScannerOptions
import com.google.mlkit.vision.documentscanner.GmsDocumentScanning
import com.google.mlkit.vision.documentscanner.GmsDocumentScanningResult
import com.google.mlkit.vision.text.Text
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import com.googlecode.tesseract.android.TessBaseAPI
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min

/**
 * Bridges native Android capabilities to Dart:
 *  - Quick Add widget / shortcuts (MethodChannel + EventChannel)
 *  - Biometric authentication & FLAG_SECURE privacy screen (App Lock)
 *  - ML Kit Document Scanner, offline Latin + Arabic OCR, EXIF-safe thermal-friendly
 *    image decoding/compression (Invoices Vault)
 */
class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val OCR_TAG = "ExpensyOCR"
        private const val SCAN_CACHE_DIR = "scanned_invoices"
        private const val STALE_CACHE_MAX_AGE_MS = 24L * 60L * 60L * 1000L

        private const val OCR_SHORT_EDGE_CAP = 1200
        private const val OCR_MAX_EDGE_CAP = 3200
        private const val STORAGE_SHORT_EDGE_CAP = 1200
        private const val STORAGE_MAX_EDGE_CAP = 2400
        private const val STORAGE_JPEG_QUALITY = 82
        private const val SMALL_FILE_COPY_THRESHOLD_BYTES = 650_000L
        private const val MAX_OCR_PAGES = 5
    }

    private val methodChannelName = "com.ma.expensy/quick_add"
    private val eventChannelName = "com.ma.expensy/quick_add_stream"
    private val securityChannelName = "com.ma.expensy/security"
    private val invoicesChannelName = "com.ma.expensy/invoices"

    private val nativePrefsName = "expensy_native_prefs"
    private val privacyScreenPrefKey = "privacy_screen_enabled"

    private val ocrExecutor: ExecutorService = Executors.newSingleThreadExecutor()
    private val tessCopyLock = Any()

    private var pendingScanResult: MethodChannel.Result? = null
    private var pendingScanLangHint: String? = null
    private var pendingCameraFile: File? = null
    private var eventSink: EventChannel.EventSink? = null

    private val docScannerLauncher = registerForActivityResult(
        ActivityResultContracts.StartIntentSenderForResult()
    ) { activityResult ->
        val pending = pendingScanResult
        val langHint = pendingScanLangHint
        pendingScanResult = null
        pendingScanLangHint = null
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

        val scanDir = File(cacheDir, SCAN_CACHE_DIR).apply { mkdirs() }
        val ts = System.currentTimeMillis()
        val pageUris = pages.map { it.imageUri }

        ocrExecutor.execute {
            val outPaths = ArrayList<String>()
            val ocrChunks = ArrayList<String>()
            val ocrIndices = selectOcrPageIndices(pageUris.size)

            for ((index, uri) in pageUris.withIndex()) {
                var ocrBitmap: Bitmap? = null
                var storageBitmap: Bitmap? = null
                try {
                    val destFile = File(scanDir, "scan_${ts}_$index.jpg")
                    ocrBitmap = decodeSampledBitmapFromUri(uri, OCR_SHORT_EDGE_CAP, OCR_MAX_EDGE_CAP)
                    if (ocrBitmap == null) {
                        Log.w(OCR_TAG, "Failed to decode scanned page $index from $uri")
                        continue
                    }

                    // Run OCR on the pre-storage higher-resolution bitmap before JPEG compression.
                    if (ocrIndices.contains(index)) {
                        val pageText = runOcrOnBitmap(ocrBitmap, langHint)
                        if (pageText.isNotBlank()) {
                            ocrChunks.add(pageText)
                        }
                    }

                    storageBitmap = scaleBitmapThermal(ocrBitmap, STORAGE_SHORT_EDGE_CAP, STORAGE_MAX_EDGE_CAP)
                    writeJpeg(storageBitmap, destFile, STORAGE_JPEG_QUALITY)
                    if (destFile.exists() && destFile.length() > 0L) {
                        outPaths.add(destFile.absolutePath)
                    } else {
                        Log.w(OCR_TAG, "Saved scanned page $index is empty: ${destFile.absolutePath}")
                    }
                } catch (e: Exception) {
                    Log.w(OCR_TAG, "Error processing scanned page $index", e)
                } finally {
                    if (storageBitmap != null && storageBitmap !== ocrBitmap) {
                        storageBitmap.recycle()
                    }
                    ocrBitmap?.recycle()
                }
            }

            runOnUiThread {
                if (isDestroyed || isFinishing) return@runOnUiThread
                if (outPaths.isEmpty()) {
                    pending.success(
                        mapOf("status" to "error", "message" to "Could not save scanned pages.")
                    )
                } else {
                    pending.success(
                        mapOf(
                            "status" to "ok",
                            "filePaths" to outPaths,
                            "ocrText" to ocrChunks.joinToString("\n\n")
                        )
                    )
                }
            }
        }
    }

    private val cameraFallbackLauncher = registerForActivityResult(
        ActivityResultContracts.TakePicture()
    ) { success ->
        val pending = pendingScanResult
        val rawFile = pendingCameraFile
        val langHint = pendingScanLangHint
        pendingScanResult = null
        pendingCameraFile = null
        pendingScanLangHint = null
        if (pending == null) return@registerForActivityResult

        if (!success || rawFile == null || !rawFile.exists() || rawFile.length() == 0L) {
            rawFile?.delete()
            pending.success(mapOf("status" to "cancelled"))
            return@registerForActivityResult
        }

        val scanDir = File(cacheDir, SCAN_CACHE_DIR).apply { mkdirs() }
        val destFile = File(scanDir, "cam_${System.currentTimeMillis()}.jpg")

        ocrExecutor.execute {
            var ocrBitmap: Bitmap? = null
            var storageBitmap: Bitmap? = null
            var ocrText = ""
            var finalPath = rawFile.absolutePath

            try {
                ocrBitmap = decodeSampledBitmapFromFile(rawFile, OCR_SHORT_EDGE_CAP, OCR_MAX_EDGE_CAP)
                if (ocrBitmap != null) {
                    // Run OCR on the pre-storage higher-resolution rotated bitmap.
                    ocrText = runOcrOnBitmap(ocrBitmap, langHint)
                    storageBitmap = scaleBitmapThermal(ocrBitmap, STORAGE_SHORT_EDGE_CAP, STORAGE_MAX_EDGE_CAP)
                    writeJpeg(storageBitmap, destFile, STORAGE_JPEG_QUALITY)
                    if (destFile.exists() && destFile.length() > 0L) {
                        rawFile.delete()
                        finalPath = destFile.absolutePath
                    }
                } else {
                    Log.w(OCR_TAG, "Failed to decode camera fallback photo: ${rawFile.absolutePath}")
                }
            } catch (e: Exception) {
                Log.w(OCR_TAG, "Error processing camera fallback photo", e)
            } finally {
                if (storageBitmap != null && storageBitmap !== ocrBitmap) {
                    storageBitmap.recycle()
                }
                ocrBitmap?.recycle()
            }

            runOnUiThread {
                if (isDestroyed || isFinishing) return@runOnUiThread
                pending.success(
                    mapOf(
                        "status" to "ok",
                        "filePaths" to listOf(finalPath),
                        "ocrText" to ocrText
                    )
                )
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Re-apply persisted privacy flag before the first Flutter frame renders.
        val prefs = getSharedPreferences(nativePrefsName, Context.MODE_PRIVATE)
        if (prefs.getBoolean(privacyScreenPrefKey, false)) {
            applyPrivacyFlag(true)
        }
        ocrExecutor.execute { cleanupStaleScanCache() }
    }

    override fun onDestroy() {
        ocrExecutor.shutdown()
        super.onDestroy()
    }

    private fun cleanupStaleScanCache() {
        try {
            val scanDir = File(cacheDir, SCAN_CACHE_DIR)
            if (!scanDir.exists() || !scanDir.isDirectory) return
            val cutoff = System.currentTimeMillis() - STALE_CACHE_MAX_AGE_MS
            val files = scanDir.listFiles() ?: return
            for (file in files) {
                if (file.isFile && file.lastModified() < cutoff) {
                    if (!file.delete()) {
                        Log.w(OCR_TAG, "Could not delete stale scan cache file: ${file.name}")
                    }
                }
            }
        } catch (e: Exception) {
            Log.w(OCR_TAG, "Failed cleaning stale scan cache", e)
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
                    "scanDocument" -> {
                        val langHint = call.argument<String>("langHint")
                        launchDocumentScanner(result, langHint)
                    }
                    "runOcrOnImage" -> {
                        val path = call.argument<String>("path")
                        val langHint = call.argument<String>("langHint")
                        if (path.isNullOrEmpty()) {
                            result.success("")
                        } else {
                            ocrExecutor.execute {
                                val text = runOcrOnFilePath(path, langHint)
                                runOnUiThread { result.success(text) }
                            }
                        }
                    }
                    "runOcrMulti" -> {
                        val paths = call.argument<List<String>>("paths") ?: emptyList()
                        val langHint = call.argument<String>("langHint")
                        if (paths.isEmpty()) {
                            result.success("")
                        } else {
                            ocrExecutor.execute {
                                val indices = selectOcrPageIndices(paths.size)
                                val chunks = ArrayList<String>()
                                for (idx in indices) {
                                    val path = paths[idx]
                                    if (path.isNotBlank()) {
                                        val text = runOcrOnFilePath(path, langHint)
                                        if (text.isNotBlank()) chunks.add(text)
                                    }
                                }
                                val combined = chunks.joinToString("\n\n")
                                runOnUiThread { result.success(combined) }
                            }
                        }
                    }
                    "compressInvoiceImage" -> {
                        val source = call.argument<String>("sourcePath")
                        val dest = call.argument<String>("destPath")
                        val maxDim = call.argument<Int>("maxDim")
                        val shortEdgeCap = call.argument<Int>("shortEdgeCap") ?: STORAGE_SHORT_EDGE_CAP
                        val maxEdgeCap = call.argument<Int>("maxEdgeCap")
                            ?: (maxDim?.coerceAtLeast(STORAGE_MAX_EDGE_CAP) ?: STORAGE_MAX_EDGE_CAP)
                        val quality = call.argument<Int>("quality") ?: STORAGE_JPEG_QUALITY
                        if (source.isNullOrEmpty() || dest.isNullOrEmpty()) {
                            result.success(false)
                        } else {
                            ocrExecutor.execute {
                                val ok = try {
                                    compressImage(source, dest, shortEdgeCap, maxEdgeCap, quality)
                                } catch (e: Exception) {
                                    Log.w(OCR_TAG, "compressInvoiceImage failed: $source -> $dest", e)
                                    false
                                }
                                runOnUiThread { result.success(ok) }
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

    private fun launchDocumentScanner(result: MethodChannel.Result, langHint: String?) {
        if (pendingScanResult != null) {
            result.error("BUSY", "Scanner is already open", null)
            return
        }
        val options = GmsDocumentScannerOptions.Builder()
            .setGalleryImportAllowed(true)
            .setPageLimit(MAX_OCR_PAGES)
            .setResultFormats(GmsDocumentScannerOptions.RESULT_FORMAT_JPEG)
            .setScannerMode(GmsDocumentScannerOptions.SCANNER_MODE_FULL)
            .build()

        val scanner = GmsDocumentScanning.getClient(options)
        scanner.getStartScanIntent(this)
            .addOnSuccessListener { intentSender ->
                pendingScanResult = result
                pendingScanLangHint = langHint
                try {
                    val req = IntentSenderRequest.Builder(intentSender).build()
                    docScannerLauncher.launch(req)
                } catch (e: Exception) {
                    Log.w(OCR_TAG, "Failed to launch ML Kit document scanner intent", e)
                    pendingScanResult = null
                    pendingScanLangHint = null
                    launchCameraFallback(result, langHint)
                }
            }
            .addOnFailureListener { e ->
                Log.w(OCR_TAG, "ML Kit document scanner unavailable; falling back to camera", e)
                launchCameraFallback(result, langHint)
            }
    }

    private fun launchCameraFallback(result: MethodChannel.Result, langHint: String?) {
        try {
            val scanDir = File(cacheDir, SCAN_CACHE_DIR).apply { mkdirs() }
            val photoFile = File(scanDir, "raw_cam_${System.currentTimeMillis()}.jpg")
            val photoUri = FileProvider.getUriForFile(
                this,
                "${packageName}.fileprovider",
                photoFile
            )
            pendingCameraFile = photoFile
            pendingScanResult = result
            pendingScanLangHint = langHint
            cameraFallbackLauncher.launch(photoUri)
        } catch (e: Exception) {
            Log.w(OCR_TAG, "Camera fallback failed", e)
            pendingCameraFile = null
            pendingScanResult = null
            pendingScanLangHint = null
            result.success(
                mapOf(
                    "status" to "error",
                    "message" to (e.message ?: "Camera unavailable")
                )
            )
        }
    }

    /**
     * Selects up to [MAX_OCR_PAGES] indices to OCR, always prioritizing the first page
     * (vendor/date) and last page (grand total) when there are more than 5 pages.
     */
    private fun selectOcrPageIndices(totalPages: Int): List<Int> {
        if (totalPages <= 0) return emptyList()
        if (totalPages <= MAX_OCR_PAGES) return (0 until totalPages).toList()
        return buildList {
            for (i in 0 until MAX_OCR_PAGES - 1) add(i)
            add(totalPages - 1)
        }
    }

    private fun readExifOrientation(file: File): Int {
        return try {
            ExifInterface(file.absolutePath).getAttributeInt(
                ExifInterface.TAG_ORIENTATION,
                ExifInterface.ORIENTATION_NORMAL
            )
        } catch (e: Exception) {
            Log.w(OCR_TAG, "Could not read EXIF orientation for file: ${file.name}", e)
            ExifInterface.ORIENTATION_NORMAL
        }
    }

    private fun readExifOrientation(uri: Uri): Int {
        return try {
            contentResolver.openInputStream(uri)?.use { input ->
                ExifInterface(input).getAttributeInt(
                    ExifInterface.TAG_ORIENTATION,
                    ExifInterface.ORIENTATION_NORMAL
                )
            } ?: ExifInterface.ORIENTATION_NORMAL
        } catch (e: Exception) {
            Log.w(OCR_TAG, "Could not read EXIF orientation for uri: $uri", e)
            ExifInterface.ORIENTATION_NORMAL
        }
    }

    private fun applyExifOrientation(bitmap: Bitmap, orientation: Int): Bitmap {
        val matrix = Matrix()
        when (orientation) {
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> matrix.setScale(-1f, 1f)
            ExifInterface.ORIENTATION_ROTATE_180 -> matrix.setRotate(180f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> {
                matrix.setRotate(180f)
                matrix.postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_TRANSPOSE -> {
                matrix.setRotate(90f)
                matrix.postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_ROTATE_90 -> matrix.setRotate(90f)
            ExifInterface.ORIENTATION_TRANSVERSE -> {
                matrix.setRotate(-90f)
                matrix.postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_ROTATE_270 -> matrix.setRotate(-90f)
            else -> return bitmap
        }
        return try {
            val rotated = Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height, matrix, true)
            if (rotated !== bitmap) {
                bitmap.recycle()
            }
            rotated
        } catch (e: Throwable) {
            Log.w(OCR_TAG, "Failed to apply EXIF orientation ($orientation)", e)
            bitmap
        }
    }

    private fun computeThermalScaleRatio(
        width: Int,
        height: Int,
        shortEdgeCap: Int,
        maxEdgeCap: Int
    ): Float {
        val shortEdge = min(width, height)
        val longEdge = max(width, height)
        if (shortEdge <= 0 || longEdge <= 0) return 1f
        val shortScale = if (shortEdge > shortEdgeCap) shortEdgeCap.toFloat() / shortEdge.toFloat() else 1f
        val longScale = if (longEdge > maxEdgeCap) maxEdgeCap.toFloat() / longEdge.toFloat() else 1f
        return min(shortScale, longScale)
    }

    private fun computeInSampleSize(
        width: Int,
        height: Int,
        shortEdgeCap: Int,
        maxEdgeCap: Int
    ): Int {
        if (width <= 0 || height <= 0) return 1
        val ratio = computeThermalScaleRatio(width, height, shortEdgeCap, maxEdgeCap)
        val shortEdge = min(width, height)
        val longEdge = max(width, height)
        val targetShort = (shortEdge * ratio).toInt().coerceAtLeast(1)
        val targetLong = (longEdge * ratio).toInt().coerceAtLeast(1)
        var sampleSize = 1
        while (shortEdge / (sampleSize * 2) >= targetShort &&
            longEdge / (sampleSize * 2) >= targetLong
        ) {
            sampleSize *= 2
        }
        return sampleSize
    }

    private fun scaleBitmapThermal(src: Bitmap, shortEdgeCap: Int, maxEdgeCap: Int): Bitmap {
        val ratio = computeThermalScaleRatio(src.width, src.height, shortEdgeCap, maxEdgeCap)
        if (ratio >= 0.999f) return src
        val newW = (src.width * ratio).toInt().coerceAtLeast(1)
        val newH = (src.height * ratio).toInt().coerceAtLeast(1)
        return Bitmap.createScaledBitmap(src, newW, newH, true)
    }

    private fun decodeSampledBitmapFromUri(
        uri: Uri,
        shortEdgeCap: Int,
        maxEdgeCap: Int
    ): Bitmap? {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        val streamOpened = contentResolver.openInputStream(uri)?.use { input ->
            BitmapFactory.decodeStream(input, null, bounds)
            true
        } ?: false
        if (!streamOpened || bounds.outWidth <= 0 || bounds.outHeight <= 0) return null

        val orientation = readExifOrientation(uri)
        var sampleSize = computeInSampleSize(bounds.outWidth, bounds.outHeight, shortEdgeCap, maxEdgeCap)

        for (attempt in 0..1) {
            try {
                val opts = BitmapFactory.Options().apply {
                    inSampleSize = sampleSize
                    inPreferredConfig = Bitmap.Config.ARGB_8888
                }
                val decoded = contentResolver.openInputStream(uri)?.use { input ->
                    BitmapFactory.decodeStream(input, null, opts)
                } ?: return null
                val oriented = applyExifOrientation(decoded, orientation)
                val scaled = scaleBitmapThermal(oriented, shortEdgeCap, maxEdgeCap)
                if (scaled !== oriented) oriented.recycle()
                return scaled
            } catch (oom: OutOfMemoryError) {
                Log.w(OCR_TAG, "OOM decoding uri $uri at sampleSize=$sampleSize (attempt $attempt)", oom)
                sampleSize *= 2
            } catch (e: Exception) {
                Log.w(OCR_TAG, "Failed decoding uri $uri", e)
                return null
            }
        }
        return null
    }

    private fun decodeSampledBitmapFromFile(
        file: File,
        shortEdgeCap: Int,
        maxEdgeCap: Int
    ): Bitmap? {
        if (!file.exists() || file.length() == 0L) return null
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(file.absolutePath, bounds)
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null

        val orientation = readExifOrientation(file)
        var sampleSize = computeInSampleSize(bounds.outWidth, bounds.outHeight, shortEdgeCap, maxEdgeCap)

        for (attempt in 0..1) {
            try {
                val opts = BitmapFactory.Options().apply {
                    inSampleSize = sampleSize
                    inPreferredConfig = Bitmap.Config.ARGB_8888
                }
                val decoded = BitmapFactory.decodeFile(file.absolutePath, opts) ?: return null
                val oriented = applyExifOrientation(decoded, orientation)
                val scaled = scaleBitmapThermal(oriented, shortEdgeCap, maxEdgeCap)
                if (scaled !== oriented) oriented.recycle()
                return scaled
            } catch (oom: OutOfMemoryError) {
                Log.w(OCR_TAG, "OOM decoding file ${file.name} at sampleSize=$sampleSize (attempt $attempt)", oom)
                sampleSize *= 2
            } catch (e: Exception) {
                Log.w(OCR_TAG, "Failed decoding file ${file.name}", e)
                return null
            }
        }
        return null
    }

    private fun writeJpeg(bitmap: Bitmap, destFile: File, quality: Int) {
        destFile.parentFile?.mkdirs()
        FileOutputStream(destFile).use { out ->
            bitmap.compress(Bitmap.CompressFormat.JPEG, quality.coerceIn(50, 100), out)
        }
    }

    private fun compressImage(
        sourcePath: String,
        destPath: String,
        shortEdgeCap: Int,
        maxEdgeCap: Int,
        quality: Int
    ): Boolean {
        val srcFile = File(sourcePath)
        if (!srcFile.exists() || srcFile.length() == 0L) return false

        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(sourcePath, bounds)
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return false

        val destFile = File(destPath)
        destFile.parentFile?.mkdirs()

        val orientation = readExifOrientation(srcFile)
        val shortEdge = min(bounds.outWidth, bounds.outHeight)
        val longEdge = max(bounds.outWidth, bounds.outHeight)

        // Avoid double-compressing already-small, upright images.
        val isUpright = orientation == ExifInterface.ORIENTATION_NORMAL ||
            orientation == ExifInterface.ORIENTATION_UNDEFINED
        if (isUpright &&
            longEdge <= maxEdgeCap &&
            shortEdge <= shortEdgeCap &&
            srcFile.length() <= SMALL_FILE_COPY_THRESHOLD_BYTES
        ) {
            if (srcFile.canonicalPath != destFile.canonicalPath) {
                srcFile.copyTo(destFile, overwrite = true)
            }
            return destFile.exists() && destFile.length() > 0L
        }

        val processed = decodeSampledBitmapFromFile(srcFile, shortEdgeCap, maxEdgeCap) ?: return false
        return try {
            val targetFile = if (srcFile.canonicalPath == destFile.canonicalPath) {
                File(destFile.parentFile, "${destFile.name}.tmp")
            } else {
                destFile
            }
            writeJpeg(processed, targetFile, quality)
            if (targetFile !== destFile) {
                if (destFile.exists()) destFile.delete()
                if (!targetFile.renameTo(destFile)) {
                    targetFile.copyTo(destFile, overwrite = true)
                    targetFile.delete()
                }
            }
            destFile.exists() && destFile.length() > 0L
        } finally {
            processed.recycle()
        }
    }

    private fun runOcrOnFilePath(path: String, langHint: String?): String {
        val file = File(path)
        if (!file.exists() || file.length() == 0L) return ""
        val bitmap = decodeSampledBitmapFromFile(file, OCR_SHORT_EDGE_CAP, OCR_MAX_EDGE_CAP)
            ?: return ""
        return try {
            runOcrOnBitmap(bitmap, langHint)
        } finally {
            bitmap.recycle()
        }
    }

    private fun runOcrOnBitmap(bitmap: Bitmap, langHint: String?): String {
        val latinText = runMlKitLatinOnBitmap(bitmap)
        val hintIsArabic = langHint != null && langHint.trim().lowercase().startsWith("ar")
        val shouldRunArabic = hintIsArabic || looksSparseOrGarbled(latinText)
        if (!shouldRunArabic) {
            return latinText
        }

        val arabicText = runArabicTesseractOnBitmap(bitmap)
        if (arabicText.isBlank()) return latinText
        if (latinText.isBlank()) return arabicText

        val arabicHasArabic = containsArabicLetters(arabicText)
        val arCount = nonWhitespaceCount(arabicText)
        val latCount = nonWhitespaceCount(latinText)

        return when {
            hintIsArabic && arabicHasArabic -> {
                if (latCount >= 20) "$arabicText\n$latinText" else arabicText
            }
            arabicHasArabic && arCount >= latCount -> arabicText
            looksSparseOrGarbled(latinText) && arCount > latCount -> arabicText
            else -> latinText
        }
    }

    private fun runMlKitLatinOnBitmap(bitmap: Bitmap): String {
        val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
        return try {
            val image = InputImage.fromBitmap(bitmap, 0)
            val visionText = Tasks.await(recognizer.process(image), 30, TimeUnit.SECONDS)
            formatVisionTextByRows(visionText)
        } catch (e: Exception) {
            Log.w(OCR_TAG, "ML Kit Latin OCR failed", e)
            ""
        } finally {
            try {
                recognizer.close()
            } catch (e: Exception) {
                Log.w(OCR_TAG, "ML Kit recognizer close warning", e)
            }
        }
    }

    /**
     * Groups ML Kit lines into horizontal rows by Y-center proximity (~0.6× median line height)
     * and sorts lines left-to-right within each row so two-column receipts stay paired as
     * "Label   Amount".
     */
    private fun formatVisionTextByRows(visionText: Text): String {
        val lines = visionText.textBlocks.flatMap { it.lines }
        if (lines.isEmpty()) return visionText.text?.trim() ?: ""

        data class PositionedLine(
            val text: String,
            val left: Int,
            val centerY: Float,
            val height: Float
        )

        val positioned = lines.mapNotNull { line ->
            val txt = line.text.trim()
            if (txt.isEmpty()) return@mapNotNull null
            val box = line.boundingBox ?: return@mapNotNull PositionedLine(txt, 0, 0f, 0f)
            val h = (box.bottom - box.top).coerceAtLeast(1).toFloat()
            PositionedLine(
                text = txt,
                left = box.left,
                centerY = (box.top + box.bottom) / 2f,
                height = h
            )
        }
        if (positioned.isEmpty()) return visionText.text?.trim() ?: ""

        val heights = positioned.map { it.height }.filter { it > 0f }.sorted()
        if (heights.isEmpty()) return visionText.text?.trim() ?: ""

        val medianHeight = heights[heights.size / 2]
        val rowTolerance = (medianHeight * 0.6f).coerceAtLeast(8f)

        val sortedByY = positioned.sortedWith(compareBy({ it.centerY }, { it.left }))
        val rows = ArrayList<MutableList<PositionedLine>>()
        val rowCenters = ArrayList<Float>()

        for (line in sortedByY) {
            var matchedRow = -1
            var bestDist = Float.MAX_VALUE
            for (i in rows.indices) {
                val dist = abs(line.centerY - rowCenters[i])
                if (dist <= rowTolerance && dist < bestDist) {
                    bestDist = dist
                    matchedRow = i
                }
            }
            if (matchedRow >= 0) {
                val row = rows[matchedRow]
                row.add(line)
                rowCenters[matchedRow] = row.sumOf { it.centerY.toDouble() }.toFloat() / row.size
            } else {
                rows.add(mutableListOf(line))
                rowCenters.add(line.centerY)
            }
        }

        return rows.joinToString("\n") { row ->
            row.sortedBy { it.left }.joinToString("   ") { it.text }
        }
    }

    private fun ensureArabicTessdata(): File? {
        synchronized(tessCopyLock) {
            val tessDir = File(filesDir, "tessdata")
            if (!tessDir.exists() && !tessDir.mkdirs()) {
                Log.w(OCR_TAG, "Could not create tessdata directory: ${tessDir.absolutePath}")
                return null
            }
            val outFile = File(tessDir, "ara.traineddata")
            if (outFile.exists() && outFile.length() > 100_000L) {
                return filesDir
            }
            val tmpFile = File(tessDir, "ara.traineddata.tmp")
            return try {
                assets.open("tessdata/ara.traineddata").use { input ->
                    FileOutputStream(tmpFile).use { output ->
                        input.copyTo(output, bufferSize = 32 * 1024)
                    }
                }
                if (tmpFile.length() <= 0L) {
                    tmpFile.delete()
                    Log.w(OCR_TAG, "Copied ara.traineddata is empty")
                    null
                } else {
                    if (outFile.exists()) outFile.delete()
                    if (!tmpFile.renameTo(outFile)) {
                        tmpFile.copyTo(outFile, overwrite = true)
                        tmpFile.delete()
                    }
                    filesDir
                }
            } catch (e: Exception) {
                tmpFile.delete()
                Log.w(OCR_TAG, "Failed to copy ara.traineddata from assets", e)
                null
            }
        }
    }

    private fun runArabicTesseractOnBitmap(bitmap: Bitmap): String {
        val dataDir = ensureArabicTessdata() ?: return ""
        var tessApi: TessBaseAPI? = null
        var argbBitmap: Bitmap? = null
        return try {
            val inputBitmap = if (bitmap.config == Bitmap.Config.ARGB_8888) {
                bitmap
            } else {
                bitmap.copy(Bitmap.Config.ARGB_8888, false).also { argbBitmap = it }
            }
            tessApi = TessBaseAPI()
            val initialized = tessApi.init(
                dataDir.absolutePath,
                "ara",
                TessBaseAPI.OEM_LSTM_ONLY
            )
            if (!initialized) {
                Log.w(OCR_TAG, "TessBaseAPI.init failed for ara at ${dataDir.absolutePath}")
                return ""
            }
            tessApi.setPageSegMode(TessBaseAPI.PageSegMode.PSM_AUTO)
            tessApi.setImage(inputBitmap)
            (tessApi.getUTF8Text() ?: "").trim()
        } catch (e: Throwable) {
            Log.w(OCR_TAG, "Arabic Tesseract OCR failed", e)
            ""
        } finally {
            try {
                tessApi?.recycle()
            } catch (e: Throwable) {
                Log.w(OCR_TAG, "TessBaseAPI.recycle warning", e)
            }
            argbBitmap?.recycle()
        }
    }

    private fun containsArabicLetters(text: String): Boolean {
        return text.any { ch ->
            ch in '\u0600'..'\u06FF' ||
                ch in '\u0750'..'\u077F' ||
                ch in '\u08A0'..'\u08FF' ||
                ch in '\uFB50'..'\uFDFF' ||
                ch in '\uFE70'..'\uFEFF'
        }
    }

    private fun nonWhitespaceCount(text: String): Int = text.count { !it.isWhitespace() }

    private fun looksSparseOrGarbled(text: String): Boolean {
        val compact = text.filter { !it.isWhitespace() }
        if (compact.length < 20) return true
        val readable = compact.count {
            it.isLetterOrDigit() || it in '\u0600'..'\u06FF'
        }
        return readable.toFloat() / compact.length.toFloat() < 0.45f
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
