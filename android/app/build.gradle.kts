import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.temp_project"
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
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.scrinite.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            val keystorePropertiesFile = rootProject.file("../key.properties")
            val keystoreProperties = Properties()
            if (keystorePropertiesFile.exists()) {
                keystorePropertiesFile.inputStream().use { stream ->
                    keystoreProperties.load(stream)
                }
            }

            val storeFilePath = keystoreProperties.getProperty("storeFile") ?: "itdc_key.jks"
            // Resolve the keystore path relative to the workspace root (parent of the
            // android/ folder). Commonly key.properties.storeFile is set to
            // "android/app/itdc_key.jks" relative to the workspace root.
            val workspaceRoot = rootProject.projectDir.parentFile
            val workspaceRelative = workspaceRoot.resolve(storeFilePath)
            val keystoreFile = if (workspaceRelative.exists()) {
                workspaceRelative
            } else {
                // Fallback to module-relative path (android/app/itdc_key.jks)
                file(storeFilePath)
            }
            storeFile = keystoreFile
            storePassword = keystoreProperties.getProperty("storePassword", "")
            keyAlias = keystoreProperties.getProperty("keyAlias", "")
            keyPassword = keystoreProperties.getProperty("keyPassword", "")

            // Expose whether a keystore file actually exists so we can skip signing when absent
            project.extra.set("hasReleaseKeystore", keystoreFile.exists())
        }
    }

    buildTypes {
        release {
            // Apply signing config only when a real keystore file is present. If absent the build will produce an unsigned release APK.
            if ((project.extra["hasReleaseKeystore"] as? Boolean) == true) {
                signingConfig = signingConfigs.getByName("release")
            } else {
                // No release keystore found; release APK will be unsigned.
            }
        }
    }
}

// Add runtime/compile dependencies for missing annotation classes referenced by some libraries (e.g. Tink)
dependencies {
    implementation("com.google.errorprone:error_prone_annotations:2.17.0")
    implementation("javax.annotation:javax.annotation-api:1.3.2")
    implementation("com.google.code.findbugs:jsr305:3.0.2")
}

flutter {
    source = "../.."
}
