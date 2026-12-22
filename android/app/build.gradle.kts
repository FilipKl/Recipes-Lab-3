import com.google.gms.googleservices.GoogleServicesTask
import java.util.Properties
import org.apache.tools.ant.filters.ReplaceTokens

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Prefer the unmodified file downloaded from the Firebase console.
if (file("google-services.json").isFile) {
    apply(plugin = "com.google.gms.google-services")
} else {
    val envFile = rootProject.file("../.env")
    val defaults = Properties()
    if (envFile.isFile) envFile.reader().use { defaults.load(it) }

    val keys = listOf(
        "FIREBASE_PROJECT_NUMBER", "FIREBASE_PROJECT_ID", "FIREBASE_STORAGE_BUCKET",
        "FIREBASE_APP_ID", "FIREBASE_API_KEY",
    )
    val values = keys.associateWith { key ->
        (providers.environmentVariable(key).orNull ?: defaults.getProperty(key, "")).trim()
    }

    // A plain clone uses local notifications only. Never process an incomplete template.
    if (values.values.any { it.isNotEmpty() }) {
        val missing = values.filterValues { it.isEmpty() }.keys
        require(missing.isEmpty()) { "Missing Firebase settings: ${missing.joinToString()}" }
        for ((key, value) in values) {
            require(value.matches(Regex("[A-Za-z0-9._:-]+"))) { "Invalid Firebase setting: $key" }
        }

        apply(plugin = "com.google.gms.google-services")
        val output = layout.buildDirectory.dir("generated/firebase")
        val generateConfig = tasks.register<Sync>("generateFirebaseConfig") {
            inputs.properties(values)
            from("google-services.json.template")
            into(output)
            rename { "google-services.json" }
            filter<ReplaceTokens>("tokens" to values)
        }
        // Set the input after the plugin registers its default files for each variant.
        androidComponents.onVariants { variant ->
            val name = variant.name.replaceFirstChar { it.uppercase() }
            tasks.named<GoogleServicesTask>("process${name}GoogleServices") {
                dependsOn(generateConfig)
                googleServicesJsonFiles.set(listOf(output.get().file("google-services.json").asFile))
            }
        }
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}

android {
    namespace = "com.example.recipes"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "mk.finki.mis.recipes.lab3"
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

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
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
