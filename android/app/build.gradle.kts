plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Keep upload credentials outside the repository and the app bundle.
val uploadKeys = listOf("DAYBOOK_KEYSTORE", "DAYBOOK_STORE_PASSWORD", "DAYBOOK_KEY_ALIAS", "DAYBOOK_KEY_PASSWORD")
val upload = uploadKeys.map { providers.environmentVariable(it).orNull }
val canSign = upload.all { !it.isNullOrBlank() }
require(canSign || upload.all { it.isNullOrBlank() }) {
    "Incomplete Daybook signing configuration. See the Android release instructions."
}

android {
    namespace = "com.bunleng.daybook"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.bunleng.daybook"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (canSign) {
            create("upload") {
                storeFile = file(upload[0]!!)
                storePassword = upload[1]
                keyAlias = upload[2]
                keyPassword = upload[3]
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (canSign) signingConfigs.getByName("upload") else null
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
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

dependencies {
    implementation("com.google.android.material:material:1.14.0")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
