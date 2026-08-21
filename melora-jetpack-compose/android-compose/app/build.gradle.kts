plugins {
    alias(libs.plugins.android.application)
    alias(libs.plugins.kotlin.compose)
    alias(libs.plugins.kotlin.serialization)
}

/** Change me: your application id (also the package of the generated R class). */
val appId = "com.example.audiobook"

android {
    namespace = "com.example.audiobook"
    compileSdk = 37

    defaultConfig {
        applicationId = appId
        minSdk = 29
        targetSdk = 37
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        compose = true
        buildConfig = true
    }

    // Resources synced from ../shared (see `syncSharedAssets` below).
    sourceSets["main"].apply {
        assets.directories += "src/synced/assets"
        res.directories += "src/synced/res"
        kotlin.directories += "src/synced/java"
    }
}

/**
 * Copies mock data, covers, images, icons, fonts and audio from `../shared`
 * into `src/synced`. Runs automatically before every build when the shared
 * folder is present; the synced files are kept in the project so it also
 * builds on its own.
 */
val syncSharedAssets by tasks.registering(SyncSharedAssetsTask::class) {
    group = "audiobook"
    description = "Syncs mock data and assets from ../shared into src/synced."
    sharedDir.set(rootProject.layout.projectDirectory.dir("../shared"))
    outputDir.set(layout.projectDirectory.dir("src/synced"))
    packageName.set("com.example.audiobook")
}

// Without ../shared (project copied on its own) the checked-in src/synced is used as is.
if (rootProject.file("../shared").isDirectory) {
    tasks.named("preBuild") { dependsOn(syncSharedAssets) }
}

dependencies {
    implementation(libs.androidx.core.ktx)
    implementation(libs.androidx.core.splashscreen)
    implementation(libs.androidx.activity.compose)
    implementation(libs.androidx.lifecycle.runtime.compose)
    implementation(libs.androidx.lifecycle.viewmodel.compose)
    implementation(libs.androidx.lifecycle.service)
    implementation(libs.androidx.navigation3.runtime)
    implementation(libs.androidx.navigation3.ui)

    implementation(platform(libs.androidx.compose.bom))
    implementation(libs.androidx.compose.ui)
    implementation(libs.androidx.compose.ui.graphics)
    implementation(libs.androidx.compose.foundation)
    implementation(libs.androidx.compose.animation)
    implementation(libs.androidx.compose.material3)
    implementation(libs.androidx.compose.material.icons.extended)
    implementation(libs.androidx.compose.ui.tooling.preview)
    debugImplementation(libs.androidx.compose.ui.tooling)

    implementation(libs.androidx.media3.exoplayer)
    implementation(libs.androidx.media3.session)
    implementation(libs.androidx.glance.appwidget)
    implementation(libs.androidx.glance.material3)
    implementation(libs.androidx.datastore.preferences)
    implementation(libs.kotlinx.serialization.json)
    implementation(libs.haze)
    implementation(libs.haze.blur)
}
