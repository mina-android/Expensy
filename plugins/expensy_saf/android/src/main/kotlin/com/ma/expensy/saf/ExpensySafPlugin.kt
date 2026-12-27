package com.ma.expensy.saf

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import androidx.documentfile.provider.DocumentFile
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.util.concurrent.Executors

class ExpensySafPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware, PluginRegistry.ActivityResultListener {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    private var activity: Activity? = null
    private var activityBinding: ActivityPluginBinding? = null
    private var pendingResult: MethodChannel.Result? = null
    private val executor = Executors.newSingleThreadExecutor { runnable ->
        Thread(runnable, "expensy-saf-io").apply { isDaemon = true }
    }
    private val mainHandler = Handler(Looper.getMainLooper())
    private lateinit var secretStore: SecretStore

    companion object {
        private const val CHANNEL_NAME = "com.ma.expensy/saf"
        private const val REQUEST_CODE_PICK_DIRECTORY = 42101
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        secretStore = SecretStore(context)
        channel = MethodChannel(binding.binaryMessenger, CHANNEL_NAME)
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        executor.shutdown()
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        activityBinding = binding
        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activityBinding?.removeActivityResultListener(this)
        activityBinding = null
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
        activityBinding = binding
        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromActivity() {
        activityBinding?.removeActivityResultListener(this)
        activityBinding = null
        activity = null
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode == REQUEST_CODE_PICK_DIRECTORY) {
            val result = pendingResult
            pendingResult = null
            if (result == null) return false

            if (resultCode == Activity.RESULT_OK && data?.data != null) {
                val uri = data.data!!
                val takeFlags = Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                executor.execute {
                    try {
                        context.contentResolver.takePersistableUriPermission(uri, takeFlags)
                    } catch (e: SecurityException) {
                        postResult(result) {
                            result.error(
                                "PERSIST_PERMISSION_DENIED",
                                e.localizedMessage ?: "Folder provider does not support persistent access",
                                null
                            )
                        }
                        return@execute
                    } catch (e: Exception) {
                        postResult(result) {
                            result.error(
                                "PERSIST_PERMISSION_FAILED",
                                e.localizedMessage ?: "Could not persist folder permission",
                                null
                            )
                        }
                        return@execute
                    }

                    val hasGrant = try {
                        context.contentResolver.persistedUriPermissions.any {
                            it.uri == uri && it.isReadPermission && it.isWritePermission
                        }
                    } catch (_: Exception) {
                        false
                    }
                    if (!hasGrant) {
                        postResult(result) {
                            result.error(
                                "PERSIST_PERMISSION_DENIED",
                                "Persistent read/write permission was not granted for the selected folder",
                                null
                            )
                        }
                        return@execute
                    }

                    val displayName = try {
                        DocumentFile.fromTreeUri(context, uri)?.name
                    } catch (_: Exception) {
                        null
                    } ?: uri.lastPathSegment ?: "Selected Folder"

                    postResult(result) {
                        result.success(mapOf("uri" to uri.toString(), "name" to displayName))
                    }
                }
            } else {
                result.success(null)
            }
            return true
        }
        return false
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pickDirectory" -> {
                val act = activity
                if (act == null) {
                    result.error("NO_ACTIVITY", "pickDirectory requires an active foreground Activity", null)
                    return
                }
                if (pendingResult != null) {
                    result.error("ALREADY_ACTIVE", "A directory picker request is already active", null)
                    return
                }
                pendingResult = result
                val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
                    addFlags(
                        Intent.FLAG_GRANT_READ_URI_PERMISSION or
                        Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                        Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION
                    )
                }
                try {
                    act.startActivityForResult(intent, REQUEST_CODE_PICK_DIRECTORY)
                } catch (e: android.content.ActivityNotFoundException) {
                    pendingResult = null
                    result.error("NO_PICKER", "No folder picker available on this device", null)
                } catch (e: Exception) {
                    pendingResult = null
                    result.error("PICKER_FAILED", e.localizedMessage ?: "Failed to open folder picker", null)
                }
            }

            "checkAccess" -> {
                val uriStr = call.argument<String>("uri")
                if (uriStr.isNullOrEmpty()) {
                    result.success(mapOf("ok" to false, "reason" to "invalid_uri"))
                    return
                }
                executor.execute {
                    val check = checkDirectoryAccess(uriStr)
                    postResult(result) { result.success(check) }
                }
            }

            "writeFile" -> {
                val treeUriStr = call.argument<String>("treeUri")
                val name = call.argument<String>("name")
                val mime = call.argument<String>("mime") ?: "application/octet-stream"
                val bytes = call.argument<ByteArray>("bytes")

                if (treeUriStr == null || name == null || bytes == null) {
                    result.error("INVALID_ARGS", "Missing required parameters for writeFile", null)
                    return
                }

                executor.execute {
                    try {
                        val access = checkDirectoryAccess(treeUriStr)
                        if (access["ok"] != true) {
                            postResult(result) {
                                result.error("ACCESS_DENIED", "Cannot access folder: ${access["reason"]}", null)
                            }
                            return@execute
                        }

                        val treeUri = Uri.parse(treeUriStr)
                        val folder = DocumentFile.fromTreeUri(context, treeUri)
                        if (folder == null || !folder.exists()) {
                            postResult(result) {
                                result.error("FOLDER_MISSING", "Target folder does not exist", null)
                            }
                            return@execute
                        }

                        // Write to a temporary .part file using a neutral MIME type so providers
                        // like ExternalStorageProvider do not append `.zip` (creating `.zip.part.zip`).
                        val partName = "$name.part"
                        var partFile: DocumentFile? = null
                        var finalDoc: DocumentFile? = null
                        try {
                            try {
                                folder.findFile(partName)?.delete()
                            } catch (_: Exception) {}

                            partFile = folder.createFile("application/octet-stream", partName)
                                ?: throw IllegalStateException("Failed to create temporary part file")

                            // Use "w" (not "wt") for broad compatibility with cloud SAF providers.
                            context.contentResolver.openOutputStream(partFile.uri, "w")?.use { os ->
                                os.write(bytes)
                                os.flush()
                            } ?: throw IllegalStateException("Failed to open output stream for part file")

                            // Some SAF providers report 0L lazily before syncing metadata;
                            // only treat a positive mismatched size as a write failure.
                            val writtenSize = partFile.length()
                            if (writtenSize > 0L && writtenSize != bytes.size.toLong()) {
                                throw IllegalStateException("Size mismatch: expected ${bytes.size}, got $writtenSize")
                            }

                            val existingFinal = try {
                                folder.findFile(name)
                            } catch (_: Exception) {
                                null
                            }

                            // Keep existing final backup intact until the replacement is safely written.
                            val targetSameNameAbsent = existingFinal == null
                            val renamed = if (targetSameNameAbsent) {
                                try {
                                    partFile.renameTo(name) && partFile.name == name
                                } catch (_: Exception) {
                                    false
                                }
                            } else {
                                false
                            }

                            if (renamed) {
                                finalDoc = partFile
                                partFile = null
                            } else {
                                // Fallback: create a fresh final file (before deleting existingFinal if
                                // the name differs), write + verify size, and only then remove old copies.
                                val backupExistingUri = existingFinal?.uri
                                val stagingName = if (existingFinal != null) {
                                    // Write directly into existingFinal only after verifying partFile succeeded;
                                    // better: try creating a new file first? Providers deduplicate same-name files.
                                    name
                                } else {
                                    name
                                }
                                if (existingFinal != null) {
                                    // Overwrite existing file stream in place ONLY after temp part verified OK.
                                    // Wait: if overwrite fails, partFile still exists as backup recovery source.
                                    val overwritten = try {
                                        context.contentResolver.openOutputStream(existingFinal.uri, "rwt")?.use { os ->
                                            os.write(bytes)
                                            os.flush()
                                        } != null
                                    } catch (_: Exception) {
                                        try {
                                            context.contentResolver.openOutputStream(existingFinal.uri, "w")?.use { os ->
                                                os.write(bytes)
                                                os.flush()
                                            } != null
                                        } catch (_: Exception) {
                                            false
                                        }
                                    }
                                    if (overwritten) {
                                        val finalSize = existingFinal.length()
                                        if (finalSize > 0L && finalSize != bytes.size.toLong()) {
                                            throw IllegalStateException("Size mismatch on overwrite: expected ${bytes.size}, got $finalSize")
                                        }
                                        finalDoc = existingFinal
                                        try {
                                            partFile.delete()
                                        } catch (_: Exception) {}
                                        partFile = null
                                    } else {
                                        // Provider wouldn't overwrite existingFinal: create a new final copy
                                        // before removing the old one (if provider supports distinct URI).
                                        val created = folder.createFile(mime, stagingName)
                                            ?: throw IllegalStateException("Failed to create final file during fallback")
                                        context.contentResolver.openOutputStream(created.uri, "w")?.use { os ->
                                            os.write(bytes)
                                            os.flush()
                                        } ?: run {
                                            try { created.delete() } catch (_: Exception) {}
                                            throw IllegalStateException("Failed to write final file during fallback")
                                        }
                                        val createdSize = created.length()
                                        if (createdSize > 0L && createdSize != bytes.size.toLong()) {
                                            try { created.delete() } catch (_: Exception) {}
                                            throw IllegalStateException("Size mismatch on fallback create: expected ${bytes.size}, got $createdSize")
                                        }
                                        finalDoc = created
                                        if (backupExistingUri != null && backupExistingUri != created.uri) {
                                            try { existingFinal.delete() } catch (_: Exception) {}
                                        }
                                        try { partFile.delete() } catch (_: Exception) {}
                                        partFile = null
                                    }
                                } else {
                                    val directFinal = folder.createFile(mime, stagingName)
                                        ?: throw IllegalStateException("Failed to create final file during rename fallback")
                                    try {
                                        context.contentResolver.openOutputStream(directFinal.uri, "w")?.use { os ->
                                            os.write(bytes)
                                            os.flush()
                                        } ?: throw IllegalStateException("Failed to write final file during fallback")
                                        val finalSize = directFinal.length()
                                        if (finalSize > 0L && finalSize != bytes.size.toLong()) {
                                            throw IllegalStateException("Size mismatch during fallback: expected ${bytes.size}, got $finalSize")
                                        }
                                    } catch (fallbackErr: Exception) {
                                        try { directFinal.delete() } catch (_: Exception) {}
                                        throw fallbackErr
                                    }
                                    finalDoc = directFinal
                                    try {
                                        partFile.delete()
                                    } catch (_: Exception) {}
                                    partFile = null
                                }
                            }
                        } catch (writeErr: Exception) {
                            // Remove orphaned temp file on failure (unless caller needs it preserved).
                            if (partFile != null) {
                                try { partFile.delete() } catch (_: Exception) {}
                            }
                            throw writeErr
                        }

                        val committedDoc = finalDoc
                            ?: throw IllegalStateException("Failed to finalize backup file")

                        postResult(result) {
                            result.success(mapOf(
                                "uri" to committedDoc.uri.toString(),
                                "name" to (committedDoc.name ?: name),
                                "size" to bytes.size
                            ))
                        }
                    } catch (e: Exception) {
                        postResult(result) {
                            result.error("WRITE_FAILED", e.localizedMessage ?: "Unknown write error", null)
                        }
                    }
                }
            }

            "listFiles" -> {
                val treeUriStr = call.argument<String>("treeUri")
                val prefix = call.argument<String>("prefix") ?: ""

                if (treeUriStr == null) {
                    result.error("INVALID_ARGS", "Missing treeUri", null)
                    return
                }

                executor.execute {
                    try {
                        val treeUri = Uri.parse(treeUriStr)
                        val folder = DocumentFile.fromTreeUri(context, treeUri)
                        if (folder == null || !folder.exists()) {
                            postResult(result) { result.success(emptyList<Map<String, Any>>()) }
                            return@execute
                        }

                        val files = folder.listFiles()
                            .filter { it.isFile && (prefix.isEmpty() || (it.name?.startsWith(prefix) == true)) }
                            .map { file ->
                                mapOf(
                                    "name" to (file.name ?: ""),
                                    "uri" to file.uri.toString(),
                                    "modified" to file.lastModified(),
                                    "size" to file.length()
                                )
                            }

                        postResult(result) { result.success(files) }
                    } catch (e: Exception) {
                        postResult(result) {
                            result.error("LIST_FAILED", e.localizedMessage ?: "Unknown list error", null)
                        }
                    }
                }
            }

            "deleteFile" -> {
                val fileUriStr = call.argument<String>("uri")
                if (fileUriStr == null) {
                    result.error("INVALID_ARGS", "Missing uri for deleteFile", null)
                    return
                }
                executor.execute {
                    try {
                        val fileUri = Uri.parse(fileUriStr)
                        val doc = DocumentFile.fromSingleUri(context, fileUri)
                        val deleted = doc?.delete() ?: false
                        postResult(result) { result.success(deleted) }
                    } catch (e: Exception) {
                        postResult(result) { result.success(false) }
                    }
                }
            }

            "releaseDirectory" -> {
                val uriStr = call.argument<String>("uri")
                executor.execute {
                    if (!uriStr.isNullOrEmpty()) {
                        try {
                            val uri = Uri.parse(uriStr)
                            val flags = Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                            context.contentResolver.releasePersistableUriPermission(uri, flags)
                        } catch (_: Exception) {}
                    }
                    postResult(result) { result.success(null) }
                }
            }

            "isSecretStoreAvailable" -> {
                result.success(secretStore.isAvailable())
            }

            "setSecret" -> {
                val key = call.argument<String>("key") ?: ""
                val value = call.argument<String>("value") ?: ""
                executor.execute {
                    val saved = secretStore.setSecret(key, value)
                    postResult(result) { result.success(saved) }
                }
            }

            "getSecret" -> {
                val key = call.argument<String>("key") ?: ""
                executor.execute {
                    val value = secretStore.getSecret(key)
                    postResult(result) { result.success(value) }
                }
            }

            "clearSecret" -> {
                val key = call.argument<String>("key") ?: ""
                executor.execute {
                    secretStore.clearSecret(key)
                    postResult(result) { result.success(null) }
                }
            }

            else -> result.notImplemented()
        }
    }

    private fun checkDirectoryAccess(uriStr: String): Map<String, Any> {
        return try {
            val uri = Uri.parse(uriStr)
            val hasPersisted = context.contentResolver.persistedUriPermissions.any {
                it.uri == uri && it.isReadPermission && it.isWritePermission
            }
            if (!hasPersisted) {
                return mapOf("ok" to false, "reason" to "permission_lost")
            }

            val folder = DocumentFile.fromTreeUri(context, uri)
            if (folder == null || !folder.exists()) {
                return mapOf("ok" to false, "reason" to "folder_missing")
            }
            if (!folder.canWrite()) {
                return mapOf("ok" to false, "reason" to "not_writable")
            }

            mapOf("ok" to true, "reason" to "")
        } catch (_: SecurityException) {
            mapOf("ok" to false, "reason" to "permission_lost")
        } catch (_: Exception) {
            mapOf("ok" to false, "reason" to "folder_missing")
        }
    }

    private fun postResult(result: MethodChannel.Result, block: () -> Unit) {
        mainHandler.post {
            try {
                block()
            } catch (_: Exception) {}
        }
    }
}
