import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.isFile) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

fun resolveReleaseSetting(envName: String, propertyName: String): String? {
    val fromEnv = System.getenv(envName)?.trim()
    if (!fromEnv.isNullOrEmpty()) return fromEnv
    val fromFile = keystoreProperties.getProperty(propertyName)?.trim()
    return if (fromFile.isNullOrEmpty()) null else fromFile
}

val releaseStorePath = resolveReleaseSetting("TECHHUB_KEYSTORE_PATH", "storeFile")
val releaseStorePassword = resolveReleaseSetting("TECHHUB_KEYSTORE_PASSWORD", "storePassword")
val releaseKeyAlias = resolveReleaseSetting("TECHHUB_KEY_ALIAS", "keyAlias")
val releaseKeyPassword = resolveReleaseSetting("TECHHUB_KEY_PASSWORD", "keyPassword")

val releaseStoreFile: File? = releaseStorePath?.let { path ->
    val candidate = File(path)
    if (candidate.isAbsolute) candidate else rootProject.file(path)
}

val hasReleaseSigningConfig =
    releaseStoreFile != null &&
        releaseStoreFile.isFile &&
        !releaseStorePassword.isNullOrEmpty() &&
        !releaseKeyAlias.isNullOrEmpty() &&
        !releaseKeyPassword.isNullOrEmpty()

android {
    namespace = "com.techhub.techhub_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.techhub.techhub_app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (hasReleaseSigningConfig) {
                storeFile = releaseStoreFile
                storePassword = releaseStorePassword
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
            }
        }
    }

    buildTypes {
        release {
            // Production release builds require an explicit upload/release keystore.
            // Never fall back to the debug keystore for release artifacts.
            if (hasReleaseSigningConfig) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }
}

gradle.taskGraph.whenReady {
    val releaseBuildRequested = allTasks.any { task ->
        task.project == project &&
            (task.name == "assembleRelease" ||
                task.name == "bundleRelease" ||
                task.name == "packageRelease" ||
                task.name == "packageReleaseBundle" ||
                task.name == "validateSigningRelease")
    }
    if (releaseBuildRequested && !hasReleaseSigningConfig) {
        val storeHint =
            when {
                releaseStorePath.isNullOrEmpty() ->
                    "keystore path not set"
                releaseStoreFile != null && !releaseStoreFile.isFile ->
                    "keystore file not found at ${releaseStoreFile.path}"
                else ->
                    "signing credentials incomplete"
            }
        throw GradleException(
            "Android release signing is not configured ($storeHint). " +
                "Set TECHHUB_KEYSTORE_PATH, TECHHUB_KEYSTORE_PASSWORD, " +
                "TECHHUB_KEY_ALIAS, and TECHHUB_KEY_PASSWORD environment variables " +
                "or create android/key.properties. See docs/ANDROID_RELEASE_SIGNING.md.",
        )
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
