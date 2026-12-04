# Hayvan Sesleri ve Boyama

Küçük çocuklar için hayvanları tanıtan, seslerini dinleten ve boyama yaptıran bir Flutter uygulaması.
Reklam yok, internet bağlantısı gerekmez.

<a href="https://play.google.com/store/apps/details?id=com.ceydailbilgi.hayvanboya">Google Play'de indir</a>

## Özellikler

- **8 hayvan:** kedi, köpek, koyun, inek, horoz, at, keçi ve aslan
- **Hayvan sesleri:** Hayvanın sayfasındaki hoparlör düğmesine basınca kısa bir animasyonla birlikte hayvanın sesi çalar
- **Boyama:** Alttaki **Boya** düğmesiyle boyama sayfası açılır. Paletten bir renk seçilir, sonra hayvanın boyanacak bölgesine dokunulur. Beyaz renk silgi gibi çalışır.
- **Çevrimdışı:** Bütün sesler ve çizimler uygulamanın içinde; internet gerekmez
- **Reklamsız ve veri toplamaz**

## Nasıl kullanılır?

1. Ana ekranda hayvanlar ızgara halinde listelenir. Bir hayvana dokun.
2. Hayvanın sayfasında **🔊 hoparlör** düğmesine basarak sesini dinle.
3. **Boya** düğmesine basarak boyama sayfasını aç.
4. Bir renk seç ve hayvanın bir bölgesine dokunarak o bölgeyi boya.

## Teknik bilgiler

| | |
|---|---|
| Çatı | Flutter (Dart) |
| Ses | [audioplayers](https://pub.dev/packages/audioplayers) |
| Çizimler | Flutter `CustomPainter` ile kodla çizilir; her hayvan, boyanabilir bölgelerden (`Path`) oluşur |
| Paket adı | `com.ceydailbilgi.hayvanboya` |

### Proje yapısı

```
lib/
  main.dart       Hayvan ızgarası ve hayvan detay sayfası (ses + animasyon)
  boyama.dart     Boyama sayfası ve her hayvanın boyanabilir çizimi
assets/
  sounds/         Hayvan sesleri (.wav)
android/
  key.properties.example   İmza ayarları için örnek dosya
```

## Geliştirme

```bash
flutter pub get
flutter run
```

## Google Play için imzalı sürüm

1. `android/key.properties.example` dosyasını `android/key.properties` adıyla kopyala ve yükleme anahtarının bilgilerini gir.
   `key.properties` ve `.jks` dosyaları `.gitignore` ile dışarıda tutulur; **GitHub'a gönderilmez.**
2. `pubspec.yaml` içindeki `version` değerini artır (`+` işaretinden sonraki sayı, Play'deki son sürüm kodundan büyük olmalı).
3. Derle:
   ```bash
   flutter build appbundle --release
   ```
4. Oluşan `build/app/outputs/bundle/release/app-release.aab` dosyasını Play Console'a yükle.

## Kaynaklar

- **Hayvan çizimleri:** Kodla çizildi (Claude yardımıyla).
- **Hayvan sesleri:** [Mixkit](https://mixkit.co/free-sound-effects/) ücretsiz ses efektleri.

## Geliştirici

Ceyda İlbilgi
