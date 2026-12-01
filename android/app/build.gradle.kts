import java.io.File

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// --- Build Number Logic ---
fun readBuildNumber(): Int {
    val buildNoFile = file(".build_no")
    if (!buildNoFile.exists()) {
        buildNoFile.createNewFile()
        buildNoFile.writeText("0")
    }
    return buildNoFile.readText().trim().toIntOrNull() ?: 0
}

fun incrementBuildNumber(): Int {
    val buildNoFile = file(".build_no")
    val current = readBuildNumber()
    val next = current + 1
    buildNoFile.writeText(next.toString())
    println("--- Incrementing Build Number to $next ---")
    return next
}

// Only increment if we are actually assembling a release build
val isReleaseBuild = gradle.startParameter.taskNames.any { it.contains("Release") }
val buildNumber = if (isReleaseBuild) incrementBuildNumber() else readBuildNumber()
// --------------------------


android {
    namespace = "com.example.shopping_list_flutter"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.shopping_list_flutter"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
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


    // --- RENAMING LOGIC ---
    // Instead of changing outputFileName (which confuses Flutter),
    // we copy the file after the build finishes.
    applicationVariants.all {
        val variant = this
        if (variant.buildType.name == "release") {
            variant.assembleProvider.configure {
                doLast {
                    variant.outputs.all {
                        val output = this as? com.android.build.gradle.api.ApkVariantOutput
                        val originalFile = output?.outputFile
                        
                        if (originalFile != null && originalFile.exists()) {
                            val newFileName = "zsl-release (${buildNumber}).apk"
                            // Define where you want the new file. 
                            // This puts it in build/app/outputs/apk/release/
                            val outputDir = originalFile.parentFile 
                            val newFile = File(outputDir, newFileName)
                            
                            originalFile.copyTo(newFile, overwrite = true)
                            
                            println("\n-------------------------------------------------------")
                            println("✓ Renamed APK created at:")
                            println("  ${newFile.absolutePath}")
                            println("-------------------------------------------------------\n")
                        }
                    }
                }
            }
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
