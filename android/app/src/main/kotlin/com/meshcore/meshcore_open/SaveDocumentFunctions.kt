package com.meshcore.meshcore_open

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.os.storage.StorageManager
import android.provider.DocumentsContract
import android.provider.OpenableColumns
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.io.IOException
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

// Android's own save dialog, which file_selector doesn't offer. Added to the
// cached engine by MainActivity.ensureEngine(), so an answer still arrives
// when the activity is recreated behind the dialog.
class SaveDocumentFunctions :
    FlutterPlugin,
    ActivityAware,
    PluginRegistry.ActivityResultListener {
    private companion object {
        const val CHANNEL = "meshcore_open/save_document"
        const val REQUEST_CODE = 7301
        const val EXTERNAL_STORAGE = "com.android.externalstorage.documents"
        const val DOWNLOADS = "com.android.providers.downloads.documents"
    }

    private class Pending(
        val name: String,
        val bytes: ByteArray,
        val result: MethodChannel.Result,
    )

    private lateinit var context: Context
    private lateinit var channel: MethodChannel
    private val mainHandler = Handler(Looper.getMainLooper())
    private val ioExecutor: ExecutorService = Executors.newSingleThreadExecutor()
    private var binding: ActivityPluginBinding? = null
    private var pending: Pending? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "save" -> openDialog(call, result)
                else -> result.notImplemented()
            }
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        ioExecutor.shutdown()
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        this.binding = binding
        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromActivity() {
        binding?.removeActivityResultListener(this)
        binding = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    private fun openDialog(call: MethodCall, result: MethodChannel.Result) {
        val activity = binding?.activity
        if (activity == null || pending != null) {
            result.error("save_unavailable", "The save dialog can't open now", null)
            return
        }
        val name = call.argument<String>("name")!!
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType(call.argument<String>("mimeType")!!)
            .putExtra(Intent.EXTRA_TITLE, name)
        pending = Pending(name, call.argument<ByteArray>("bytes")!!, result)
        try {
            activity.startActivityForResult(intent, REQUEST_CODE)
        } catch (_: ActivityNotFoundException) {
            pending = null
            result.error("save_unavailable", "This device has no save dialog", null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val save = pending ?: return true
        pending = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            save.result.success(null)
            return true
        }
        // Off the main thread: the file may belong to a cloud app.
        ioExecutor.execute {
            try {
                write(uri, save.bytes)
                val saved = mapOf(
                    "name" to (displayName(uri) ?: save.name),
                    "location" to location(uri),
                )
                mainHandler.post { save.result.success(saved) }
            } catch (e: Exception) {
                mainHandler.post { save.result.error("save_failed", e.message, null) }
            }
        }
        return true
    }

    private fun write(uri: Uri, bytes: ByteArray) {
        val resolver = context.contentResolver
        // "wt" also shortens an existing, longer file the user picked.
        val stream = resolver.openOutputStream(uri, "wt")
            ?: throw IOException("The file can't be opened")
        try {
            stream.use { it.write(bytes) }
        } catch (e: IOException) {
            // Half a file must not pass for a good one.
            try {
                DocumentsContract.deleteDocument(resolver, uri)
            } catch (_: Exception) {
            }
            throw e
        }
    }

    // The dialog lets the user change the name, and numbers a duplicate.
    private fun displayName(uri: Uri): String? = try {
        context.contentResolver
            .query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { if (it.moveToFirst()) it.getString(0) else null }
    } catch (_: Exception) {
        null
    }

    // Where the user finds the file again: the folder for the device's own
    // storage, the app's name for others (Drive). Null when unknown.
    private fun location(uri: Uri): String? = try {
        when (uri.authority) {
            DOWNLOADS -> Environment.DIRECTORY_DOWNLOADS
            EXTERNAL_STORAGE -> storageFolder(DocumentsContract.getDocumentId(uri))
            else -> context.packageManager.run {
                resolveContentProvider(uri.authority!!, 0)?.applicationInfo?.loadLabel(this)
            }?.toString()
        }
    } catch (_: Exception) {
        null
    }

    // "primary:Download/Radio/x.json" -> "Download/Radio". A file outside any
    // folder, or on a card, is named with the storage ("SD card/Radio").
    private fun storageFolder(documentId: String): String? {
        val volumeId = documentId.substringBefore(':')
        val folder = documentId.substringAfter(':').substringBeforeLast('/', "")
        if (volumeId == "primary" && folder.isNotEmpty()) return folder
        val storage = context.getSystemService(Context.STORAGE_SERVICE) as StorageManager
        val volume = storage.storageVolumes
            .find { if (volumeId == "primary") it.isPrimary else it.uuid == volumeId }
            ?.getDescription(context)
        return listOfNotNull(volume, folder.ifEmpty { null })
            .joinToString("/")
            .ifEmpty { null }
    }
}
