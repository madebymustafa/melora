package com.example.audiobook.playback

import android.content.ContentProvider
import android.content.ContentValues
import android.content.Context
import android.database.Cursor
import android.net.Uri
import android.os.ParcelFileDescriptor
import com.example.audiobook.SharedDrawables
import java.io.File

/**
 * Serves cover images as `content://` URIs, which media browsers such as
 * Android Auto and the system media controls can load from another process.
 *
 * `content://<application id>.artwork/cover-dune`
 */
class ArtworkProvider : ContentProvider() {

    override fun onCreate() = true

    override fun openFile(uri: Uri, mode: String): ParcelFileDescriptor? {
        val context = context ?: return null
        val name = uri.lastPathSegment ?: return null
        val resId = SharedDrawables.byName[name] ?: return null
        val file = File(context.cacheDir, "artwork/$name").apply { parentFile?.mkdirs() }
        if (!file.exists()) {
            context.resources.openRawResource(resId).use { input -> file.outputStream().use { input.copyTo(it) } }
        }
        return ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY)
    }

    override fun getType(uri: Uri): String = "image/jpeg"
    override fun query(uri: Uri, p: Array<out String>?, s: String?, a: Array<out String>?, o: String?): Cursor? = null
    override fun insert(uri: Uri, values: ContentValues?): Uri? = null
    override fun delete(uri: Uri, s: String?, a: Array<out String>?) = 0
    override fun update(uri: Uri, v: ContentValues?, s: String?, a: Array<out String>?) = 0

    companion object {
        fun uri(context: Context, imageName: String): Uri =
            Uri.parse("content://${context.packageName}.artwork/$imageName")
    }
}
