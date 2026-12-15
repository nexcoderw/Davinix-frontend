plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val releaseStoreFile = providers.gradleProperty("danivix.release.storeFile")
    .orElse(providers.environmentVariable("DANIVIX_RELEASE_STORE_FILE"))
    .orNull
val releaseStorePassword = providers.gradleProperty("danivix.release.storePassword")
    .orElse(providers.environmentVariable("DANIVIX_RELEASE_STORE_PASSWORD"))
    .orNull
val releaseKeyAlias = providers.gradleProperty("danivix.release.keyAlias")
    .orElse(providers.environmentVariable("DANIVIX_RELEASE_KEY_ALIAS"))
    .orNull
val releaseKeyPassword = providers.gradleProperty("danivix.release.keyPassword")
    .orElse(providers.environmentVariable("DANIVIX_RELEASE_KEY_PASSWORD"))
    .orNull

android {
    namespace = "com.danivix.danivix"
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
        applicationId = "com.danivix.danivix"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (!releaseStoreFile.isNullOrBlank()) {
                storeFile = file(releaseStoreFile)
            }
            storePassword = releaseStorePassword
            keyAlias = releaseKeyAlias
            keyPassword = releaseKeyPassword
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

tasks.configureEach {
    if (name.contains("Release", ignoreCase = true)) {
        doFirst {
            val missing = listOf(
                "DANIVIX_RELEASE_STORE_FILE" to releaseStoreFile,
                "DANIVIX_RELEASE_STORE_PASSWORD" to releaseStorePassword,
                "DANIVIX_RELEASE_KEY_ALIAS" to releaseKeyAlias,
                "DANIVIX_RELEASE_KEY_PASSWORD" to releaseKeyPassword,
            ).filter { it.second.isNullOrBlank() }.map { it.first }
            check(missing.isEmpty()) {
                "Production release signing is not configured. Provide ${missing.joinToString()} " +
                    "through Gradle properties or environment variables."
            }
            check(file(releaseStoreFile!!).isFile) {
                "DANIVIX_RELEASE_STORE_FILE must point to an existing keystore."
            }
        }
    }
}

flutter {
    source = "../.."
}
