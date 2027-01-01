import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Chỉ bật khi đã có google-services.json (lấy từ Firebase, chưa có trong repo): plugin này
// làm hỏng cả bản build nếu thiếu file, trong khi thiếu Firebase thì app vẫn chạy được, chỉ
// không có thông báo đẩy.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}

// Khoá phát hành nằm ngoài repo (repo công khai), đường dẫn và mật khẩu ghi ở android/key.properties. Mất khoá này là không
// cập nhật được app đã đăng. Cách tạo: docs/phat-hanh.md.
val releaseKey = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

android {
    namespace = "com.supperapp.money_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications dùng API ngày giờ của Java 8+, máy Android cũ không có sẵn.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.supperapp.money_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (!releaseKey.isEmpty) {
            create("release") {
                storeFile = file(releaseKey.getProperty("storeFile"))
                storePassword = releaseKey.getProperty("storePassword")
                keyAlias = releaseKey.getProperty("keyAlias")
                keyPassword = releaseKey.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Chưa có khoá phát hành thì ký bằng khoá thử để vẫn chạy được trên máy; Google Play không nhận bản này.
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
