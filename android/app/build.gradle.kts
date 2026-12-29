import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use(keystoreProperties::load)
}

val validateReleaseSigning = tasks.register("validateReleaseSigning") {
    doLast {
        if (!keystorePropertiesFile.isFile) {
            throw GradleException("Missing android/key.properties for release signing.")
        }
        val requiredProperties = listOf(
            "keyAlias",
            "keyPassword",
            "storeFile",
            "storePassword",
        )
        val missingProperties = requiredProperties.filter {
            keystoreProperties.getProperty(it).isNullOrBlank()
        }
        if (missingProperties.isNotEmpty()) {
            throw GradleException(
                "Missing release signing properties: ${missingProperties.joinToString()}",
            )
        }
        val storeFile = rootProject.file(keystoreProperties.getProperty("storeFile"))
        if (!storeFile.isFile) {
            throw GradleException("Release keystore not found: ${storeFile.path}")
        }
    }
}

tasks.configureEach {
    if (name in setOf("packageResmiRelease", "bundleResmiRelease")) {
        dependsOn(validateReleaseSigning)
    }
}

android {
    namespace = "com.hurrnn.dagangin"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = keystoreProperties.getProperty("storeFile")
                ?.let { rootProject.file(it) }
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.hurrnn.dagangin"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "distribution"
    productFlavors {
        create("transisi") {
            dimension = "distribution"
            applicationId = "com.example.aplikasi_dagang"
            signingConfig = signingConfigs.getByName("debug")
        }
        create("resmi") {
            dimension = "distribution"
            applicationId = "com.hurrnn.dagangin"
            signingConfig = signingConfigs.getByName("release")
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
