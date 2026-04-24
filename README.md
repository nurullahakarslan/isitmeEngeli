# Isitme Kalkan
> Isitme engelli bireyler icin ortam tehlike seslerini algilayip titreşim + bildirim + konum ile acil uyari veren mobil guvenlik yardimcisi.

[![Flutter](https://img.shields.io/badge/Flutter-3.41-blue)]()
[![Offline](https://img.shields.io/badge/offline-ready-green)]()
[![a11y](https://img.shields.io/badge/a11y-screen_reader_uyumlu-success)]()

## Proje Bilgisi
- Ad Soyad: Nurullah Akarslan
- Ogrenci No: 22080410011

## Neden Bu Uygulama?
Isitme engelli bireyler gunluk hayatta korna, bagirma, siren, kapi zili gibi kritik sesli uyari sinyallerini kacirabiliyor. Bu durum ozellikle dis mekanda ya da kalabalik ortamlarda guvenlik riski olusturuyor. Isitme Kalkan, mikrofon ile yuksek riskli ses seviyesini algilayip telefonda guclu titresim, bildirim ve konum logu ureterek kullaniciyi hizli sekilde haberdar eder.

## Ozgun Deger Onerisi
Benzer uygulamalar genelde yalnizca desibel olcer sunuyor. Bu proje ise tek akis icinde 5 mobil ozelligi birlestirir:
- Mikrofon ile gercek zamanli desibel algilama
- Titreşim paterni ile dokunsal acil uyari
- Yerel bildirim ile sessiz ama dikkat cekici alarm
- GPS ile olay anindaki konum kaydi
- Offline gecmis kaydi (internet olmadan)

## MVP Ozellikleri
- Ortam sesini canli dinleme ve dB gostergesi
- Esik degeri ayari (55-100 dB)
- Esik asiminda otomatik acil uyari
- Konumlu olay gecmisi (shared_preferences)
- Tek tusla dinleme baslat/durdur
- Screen reader uyumlu semantic etiketler ve buyuk dokunma alanlari

## Hafta Iceriklerinin Projedeki Kaniti
| Hafta | Konu | Projedeki Karsiligi | Dosya |
|------|------|----------------------|-------|
| 2 | StatefulWidget ve durum yonetimi | Dinleme ac/kapa ve canli dB durumu | `lib/main.dart` |
| 3 | Layout + a11y | Semantics, buyuk butonlar, kontrastli kart yapisi | `lib/main.dart` |
| 6 | Form/ayar etkileşimi | dB esik slider ayari | `lib/main.dart` |
| 8 | Offline-first | Olay gecmisinin local depolanmasi | `lib/main.dart` |
| 9 | Cihaz sensorleri | Mikrofonla noise stream (noise_meter) | `lib/main.dart` |
| 9 | Bildirim | flutter_local_notifications ile acil uyari | `lib/main.dart` |
| 9 | GPS/konum | Geolocator ile olay konumu | `lib/main.dart` |
| 9 | Izinler | Mikrofon, bildirim, konum izin akisi | `lib/main.dart`, `android/app/src/main/AndroidManifest.xml` |

## Kurulum
```bash
flutter pub get
flutter run
```

## Kullanilan Paketler
- noise_meter
- geolocator
- flutter_local_notifications
- vibration
- permission_handler
- shared_preferences
- intl

## Test
```bash
flutter analyze
flutter test
```

## Kullanici Arastirmasi
En az 3 kisiyle yapilan gorusme notlari:
- `docs/user-research.md`

## PRD
Detayli urun gereksinimleri:
- `PRD.md`

## Demo
- Sinif ici canli demo: `flutter run` ile cihaz uzerinde gosterilecektir.
- Hafta sonuna kadar `docs/demo.gif` veya YouTube linki eklenecektir.

## Gizlilik
- Ses ham verisi sunucuya gonderilmez.
- Olay kayitlari yalnizca cihazda saklanir.
- Konum yalnizca esik asildiginda olaya eklenir.

## Lisans
MIT
