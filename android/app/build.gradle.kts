import java.io.FileInputStream
import java.io.InputStreamReader
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties().apply {
    // UTF-8 ile oku: şifrede Türkçe karakter (ı, ş, ğ…) olsa da doğru okunur.
    if (keystorePropertiesFile.exists()) {
        InputStreamReader(FileInputStream(keystorePropertiesFile), Charsets.UTF_8).use { load(it) }
    }
}

android {
    namespace = "com.ceydailbilgi.hayvanboya"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Google Play'deki paket adı. Yayındaki uygulama için DEĞİŞTİRİLEMEZ.
        applicationId = "com.ceydailbilgi.hayvanboya"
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

    // Yükleme anahtarı bilgileri android/key.properties dosyasından okunur.
    // Bu dosya ve .jks anahtarı .gitignore ile GitHub'a gönderilmez.
    // Örnek: android/key.properties.example
    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            if (keystorePropertiesFile.exists()) {
                signingConfig = signingConfigs.getByName("release")
            } else {
                // Anahtar yoksa imzasız derlenir; Play bunu kabul etmez, debug anahtarıyla
                // imzalanmış bir sürümün yanlışlıkla yüklenmesini de böylece önleriz.
                logger.warn("android/key.properties bulunamadı: release derlemesi imzasız olacak.")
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
