plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "vn.dgvtanh.dulich_map"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "vn.dgvtanh.dulich_map"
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
    }

    signingConfigs {
        // Khoá dùng cho bản tự cài (APK từ GitHub Releases): cố định để cài đè bản mới được.
        // Khi lên CH Play: đặt ANDROID_KEYSTORE / ANDROID_KEY_PASSWORD bằng khoá giữ kín.
        create("sideload") {
            val ks = System.getenv("ANDROID_KEYSTORE")
            val pw = System.getenv("ANDROID_KEY_PASSWORD") ?: "dulich-sideload"
            storeFile = file(ks ?: "sideload.jks")
            storePassword = pw
            keyAlias = System.getenv("ANDROID_KEY_ALIAS") ?: "dulich"
            keyPassword = pw
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("sideload")
        }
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
