import java.io.FileInputStream
import java.util.Base64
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

    buildFeatures {
        resValues = true
    }

    flavorDimensions += "env"
    productFlavors {
        create("production") {
            dimension = "env"
            isDefault = true
            resValue("string", "app_name", "TechHub+")
            val sampleAdmobId = "ca-app-pub-3940256099942544~3347511713"
            val admobIdPattern = Regex("""^ca-app-pub-\d{16}~\d{10}$""")
            val prodAdmobId = ((project.findProperty("ADMOB_APP_ID") as String?)
                ?: System.getenv("ADMOB_APP_ID")
                ?: "").trim()
            val allowTestAdmobAppId = ((project.findProperty("ALLOW_TEST_ADMOB_APP_ID") as String?)
                ?: System.getenv("ALLOW_TEST_ADMOB_APP_ID")
                ?: "false").trim().equals("true", ignoreCase = true)

            // Decode Flutter's base64-encoded --dart-define values so Gradle validates
            // the exact APP_ENV / ENABLE_TEST_ADS compiled into Dart.
            val dartDefines = mutableMapOf<String, String>()
            val rawDartDefines = (project.findProperty("dart-defines") as String?).orEmpty()
            if (rawDartDefines.isNotBlank()) {
                rawDartDefines.split(",").forEach { encoded ->
                    val token = encoded.trim()
                    if (token.isNotEmpty()) {
                        try {
                            val decoded = String(Base64.getDecoder().decode(token), Charsets.UTF_8)
                            val sep = decoded.indexOf('=')
                            if (sep > 0) {
                                dartDefines[decoded.substring(0, sep)] = decoded.substring(sep + 1)
                            }
                        } catch (_: IllegalArgumentException) {
                            throw GradleException("Malformed base64 entry in dart-defines.")
                        }
                    }
                }
            }
            val dartAppEnv = (dartDefines["APP_ENV"] ?: "").trim().lowercase()
            val propAppEnv = ((project.findProperty("APP_ENV") as String?) ?: "").trim().lowercase()
            if (propAppEnv.isNotEmpty() && dartAppEnv.isNotEmpty() && propAppEnv != dartAppEnv) {
                throw GradleException(
                    "APP_ENV mismatch: Gradle property APP_ENV='$propAppEnv' does not match " +
                        "Dart --dart-define APP_ENV='$dartAppEnv'."
                )
            }
            val dartEnableTestAds = (dartDefines["ENABLE_TEST_ADS"] ?: "false")
                .trim().equals("true", ignoreCase = true)

            val isProdReleaseTask = gradle.startParameter.taskNames.any {
                it.contains("ProductionRelease", ignoreCase = true) ||
                    it.equals("bundleRelease", ignoreCase = true) ||
                    it.equals("assembleRelease", ignoreCase = true)
            }
            if (isProdReleaseTask) {
                if (allowTestAdmobAppId) {
                    if (dartAppEnv != "staging") {
                        throw GradleException(
                            "ALLOW_TEST_ADMOB_APP_ID=true is allowed ONLY when " +
                                "--dart-define=APP_ENV=staging is explicitly set " +
                                "(got APP_ENV='${dartAppEnv.ifEmpty { "<missing>" }}')."
                        )
                    }
                    if (prodAdmobId.isNotEmpty() && prodAdmobId != sampleAdmobId) {
                        throw GradleException(
                            "When ALLOW_TEST_ADMOB_APP_ID=true, ADMOB_APP_ID must be empty or " +
                                "the official Google sample App ID ($sampleAdmobId)."
                        )
                    }
                    manifestPlaceholders["admobAppId"] = sampleAdmobId
                } else {
                    if (dartEnableTestAds && dartAppEnv != "staging") {
                        throw GradleException(
                            "ENABLE_TEST_ADS=true is forbidden when APP_ENV='$dartAppEnv'. " +
                                "Use --dart-define=APP_ENV=staging with -PALLOW_TEST_ADMOB_APP_ID=true."
                        )
                    }
                    if (prodAdmobId.isEmpty() ||
                        prodAdmobId == sampleAdmobId ||
                        !admobIdPattern.matches(prodAdmobId)
                    ) {
                        throw GradleException(
                            "Invalid or missing ADMOB_APP_ID for production release build. " +
                                "Provide a real ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY ID " +
                                "via ADMOB_APP_ID env/property."
                        )
                    }
                    manifestPlaceholders["admobAppId"] = prodAdmobId
                }
            } else {
                manifestPlaceholders["admobAppId"] = prodAdmobId.ifBlank { sampleAdmobId }
            }
        }
        create("internal") {
            dimension = "env"
            applicationIdSuffix = ".internal"
            resValue("string", "app_name", "TechHub+ Beta")
            manifestPlaceholders["admobAppId"] = "ca-app-pub-3940256099942544~3347511713"
        }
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
            task.name.contains("Release") &&
            (task.name.startsWith("assemble") ||
                task.name.startsWith("bundle") ||
                task.name.startsWith("package") ||
                task.name.startsWith("validateSigning"))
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
