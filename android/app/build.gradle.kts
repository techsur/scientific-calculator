plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.yourcompany.hitechscientificcalculator"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.yourcompany.hitechscientificcalculator"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "releaseType"

    productFlavors {
        create("free") {
            dimension = "releaseType"
            applicationId = "com.yourcompany.hitechscientificcalculator.free"
            resValue("string", "app_name", "HiTech Scientific Calculator")
            manifestPlaceholders["adsEnabled"] = "true"
        }
        create("paid") {
            dimension = "releaseType"
            applicationId = "com.yourcompany.hitechscientificcalculator.pro"
            resValue("string", "app_name", "HiTech Scientific Calculator Pro")
            manifestPlaceholders["adsEnabled"] = "false"
        }
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

tasks.withType<JavaCompile>().configureEach {
    options.compilerArgs.add("-Xlint:-options")
}
