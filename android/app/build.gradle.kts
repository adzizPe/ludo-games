plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val uploadStore = System.getenv("LUDO_UPLOAD_STORE")
if (gradle.startParameter.taskNames.any { it.endsWith("bundleRelease", true) }) {
    require(!uploadStore.isNullOrBlank()) { "Run tools/build_play.ps1 with the upload key" }
}

android {
    signingConfigs {
        if (!uploadStore.isNullOrBlank()) {
            create("playUpload") {
                storeFile = file(uploadStore)
                storeType = "PKCS12"
                storePassword = requireNotNull(System.getenv("LUDO_UPLOAD_PASSWORD"))
                keyAlias = "ludo-upload"
                keyPassword = storePassword
            }
        }
    }
    namespace = "com.games.ludogames"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.games.ludogames"
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Compress native libraries in standalone APKs without changing binaries.
    packaging { jniLibs { useLegacyPackaging = true } }

    buildTypes {
        release {
            // Keep the local APK workflow separate from Play uploads.
            isMinifyEnabled = true
            isShrinkResources = true
            signingConfig = signingConfigs.getByName(if (uploadStore.isNullOrBlank()) "debug" else "playUpload")
        }
    }
}

flutter {
    source = "../.."
}
dependencies {
    implementation("com.google.android.play:app-update:2.1.0")
}
