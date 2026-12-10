import java.util.Properties
import java.util.Base64

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val signingProperties = Properties()
val signingPropertiesFile = rootProject.file("key.properties")
if (signingPropertiesFile.exists()) {
    signingPropertiesFile.inputStream().use { signingProperties.load(it) }
}
val releaseRequested = gradle.startParameter.taskNames.any { it.contains("release", ignoreCase = true) }
// Android AdMob App ID supplied by Nova Force Developers. Debug keeps Google's test App ID.
val admobAndroidAppId = System.getenv("ADMOB_ANDROID_APP_ID").orEmpty().ifBlank {
    "ca-app-pub-5318205702489720~3461118187"
}
val dartDefines = (project.findProperty("dart-defines") as? String).orEmpty()
    .split(',')
    .mapNotNull { encoded ->
        runCatching { String(Base64.getDecoder().decode(encoded), Charsets.UTF_8) }.getOrNull()
    }
    .mapNotNull { definition ->
        val separator = definition.indexOf('=')
        if (separator < 0) null else definition.substring(0, separator) to definition.substring(separator + 1)
    }
    .toMap()
if (releaseRequested) {
    require(admobAndroidAppId.matches(Regex("ca-app-pub-[0-9]+~[0-9]+")) &&
        admobAndroidAppId != "ca-app-pub-3940256099942544~3347511713") {
        "Provide a valid Android AdMob App ID in build.gradle.kts or ADMOB_ANDROID_APP_ID."
    }
    require(signingPropertiesFile.exists() && listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
        .all { !signingProperties.getProperty(it).isNullOrBlank() }) {
        "Create android/key.properties with the production signing key settings."
    }
    require(rootProject.file(signingProperties.getProperty("storeFile")).isFile) {
        "The storeFile in android/key.properties does not exist."
    }
    val androidUnitKeys = listOf("ADMOB_ANDROID_NATIVE_ID", "ADMOB_ANDROID_INTERSTITIAL_ID", "ADMOB_ANDROID_REWARDED_ID")
    for (unit in androidUnitKeys) {
        val id = dartDefines[unit].orEmpty()
        require(id.matches(Regex("ca-app-pub-[0-9]+/[0-9]+")) &&
            !id.startsWith("ca-app-pub-3940256099942544/") &&
            id.substringBefore('/') == admobAndroidAppId.substringBefore('~')) {
            "Set a real $unit in tool/release-config.json and pass --dart-define-from-file=tool/release-config.json."
        }
    }
    require(androidUnitKeys.map { dartDefines[it] }.toSet().size == androidUnitKeys.size) {
        "Android AdMob ad units must use three distinct IDs."
    }
}

android {
    namespace = "com.novaforcedevelopers.astralia"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.novaforcedevelopers.astralia"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["admobAppId"] = "ca-app-pub-3940256099942544~3347511713"
    }

    if (signingPropertiesFile.exists()) {
        signingConfigs {
            create("release") {
                storeFile = rootProject.file(signingProperties.getProperty("storeFile", ""))
                storePassword = signingProperties.getProperty("storePassword")
                keyAlias = signingProperties.getProperty("keyAlias")
                keyPassword = signingProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            manifestPlaceholders["admobAppId"] = admobAndroidAppId.ifBlank {
                "ca-app-pub-3940256099942544~3347511713"
            }
            signingConfig = signingConfigs.findByName("release")
        }
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
