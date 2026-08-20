import org.gradle.api.DefaultTask
import org.gradle.api.file.DirectoryProperty
import org.gradle.api.provider.Property
import org.gradle.api.tasks.Input
import org.gradle.api.tasks.InputDirectory
import org.gradle.api.tasks.OutputDirectory
import org.gradle.api.tasks.PathSensitive
import org.gradle.api.tasks.PathSensitivity
import org.gradle.api.tasks.TaskAction
import java.io.File

/**
 * Copies the kit's platform-independent resources from `../shared` into
 * `app/src/synced`, converting them to Android formats on the way:
 *
 * | shared/                     | app/src/synced/                                  |
 * |-----------------------------|--------------------------------------------------|
 * | mock-data/ *.json           | assets/mock-data/                                |
 * | covers/ *.jpg               | res/drawable-nodpi/cover_<name>.jpg              |
 * | images/<group>/ *.jpg/.png  | res/drawable-nodpi/<name>                         |
 * | images/<group>/ *.svg       | res/drawable/<name>.xml (VectorDrawable)          |
 * | icons/ *.svg                | res/drawable/<name>.xml (VectorDrawable)          |
 * | audio-samples/ *.m4a        | res/raw/<name>.m4a                                |
 * | fonts/ *.ttf                | res/font/<name>.ttf                               |
 *
 * It also generates `SharedDrawables.kt`, a map from the kit's asset names
 * (as used in the mock JSON, e.g. "cover-dune") to drawable resource ids.
 *
 * The output is checked in, so the Android project also builds on its own.
 * Run `./gradlew syncSharedAssets` after changing anything in `shared/`.
 */
abstract class SyncSharedAssetsTask : DefaultTask() {

    @get:InputDirectory
    @get:PathSensitive(PathSensitivity.RELATIVE)
    abstract val sharedDir: DirectoryProperty

    @get:OutputDirectory
    abstract val outputDir: DirectoryProperty

    @get:Input
    abstract val packageName: Property<String>

    @TaskAction
    fun sync() {
        val shared = sharedDir.get().asFile
        val out = outputDir.get().asFile
        out.deleteRecursively()

        val assets = File(out, "assets/mock-data").apply { mkdirs() }
        val drawable = File(out, "res/drawable").apply { mkdirs() }
        val drawableNoDpi = File(out, "res/drawable-nodpi").apply { mkdirs() }
        val raw = File(out, "res/raw").apply { mkdirs() }
        val font = File(out, "res/font").apply { mkdirs() }
        val drawableNames = sortedMapOf<String, String>()

        File(shared, "mock-data").listFiles { f -> f.extension == "json" }?.forEach {
            it.copyTo(File(assets, it.name), overwrite = true)
        }

        File(shared, "covers").listFiles { f -> f.extension in IMAGE_EXT }?.forEach {
            val kitName = "cover-${it.nameWithoutExtension}"
            val resName = resName(kitName)
            it.copyTo(File(drawableNoDpi, "$resName.${it.extension}"), overwrite = true)
            drawableNames[kitName] = resName
        }

        File(shared, "images").walkTopDown().filter { it.isFile }.forEach {
            val resName = resName(it.nameWithoutExtension)
            when (it.extension) {
                in IMAGE_EXT -> it.copyTo(File(drawableNoDpi, "$resName.${it.extension}"), overwrite = true)
                "svg" -> File(drawable, "$resName.xml").writeText(SvgToVectorDrawable.convert(it))
                else -> return@forEach
            }
            drawableNames[it.nameWithoutExtension] = resName
        }

        File(shared, "icons").listFiles { f -> f.extension == "svg" }?.forEach {
            val resName = resName(it.nameWithoutExtension)
            File(drawable, "$resName.xml").writeText(SvgToVectorDrawable.convert(it))
            drawableNames[it.nameWithoutExtension] = resName
        }

        File(shared, "audio-samples").listFiles { f -> f.extension in setOf("m4a", "mp3", "ogg") }?.forEach {
            it.copyTo(File(raw, "${resName(it.nameWithoutExtension)}.${it.extension}"), overwrite = true)
        }

        File(shared, "fonts").listFiles { f -> f.extension in setOf("ttf", "otf") }?.forEach {
            val name = resName(it.nameWithoutExtension.substringBefore("-"))
            it.copyTo(File(font, "$name.${it.extension}"), overwrite = true)
        }

        writeDrawableMap(File(out, "java"), drawableNames)
    }

    private fun writeDrawableMap(javaDir: File, names: Map<String, String>) {
        val pkg = packageName.get()
        val dir = File(javaDir, pkg.replace('.', '/')).apply { mkdirs() }
        val entries = names.entries.joinToString("\n") { (kit, res) -> "        \"$kit\" to R.drawable.$res," }
        File(dir, "SharedDrawables.kt").writeText(
            """
            |// Generated from shared/ by syncSharedAssets. Do not edit.
            |package $pkg
            |
            |/** Kit asset names (as used in the mock JSON) mapped to drawable resources. */
            |object SharedDrawables {
            |    val byName: Map<String, Int> = mapOf(
            |$entries
            |    )
            |}
            |""".trimMargin()
        )
    }

    private fun resName(name: String): String {
        val cleaned = name.lowercase().replace(Regex("[^a-z0-9_]"), "_")
        return if (cleaned.first().isDigit()) "img_$cleaned" else cleaned
    }

    private companion object {
        val IMAGE_EXT = setOf("jpg", "jpeg", "png", "webp")
    }
}
