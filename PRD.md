# Isitme Kalkan - Product Requirements Document

## Proje Sahibi
- Ad Soyad: Nurullah Akarslan
- Ogrenci No: 22080410011

## 1. Problem Tanimi
- Hedef kullanici: Isitme engelli ve agir isitme kaybi yasayan bireyler.
- Problem: Korna, bagirma, siren, kapi zili gibi kritik sesli uyarilar kacirilabiliyor. Bu durum ozellikle dis mekanda guvenlik riski olusturuyor.
- Kanit:
  - 3 kullanici gorusmesi ozeti `docs/user-research.md` dosyasinda.
  - WHO ve yerel isitme kaybi raporlarina gore erken uyari erisimi guvenlikte kritik.

## 2. Cozum Onerisi
- Mobilin rolu neden kritik:
  - Mikrofon: Ortam ses seviyesini anlik olcer.
  - Titreşim: Isitsel bilgi yerine dokunsal alarm verir.
  - Bildirim: Uygulama on planda degilken bile uyari iletir.
  - GPS: Olay anini konum bilgisiyle kaydeder.
  - Offline: Internet olmasa da temel islevleri surdurur.
- Deger onermesi:
  - "Tehlike sesini duyamasan da telefonun seni titreşimle aninda uyarsin."
- Benzersizlik:
  - Siradan desibel olcer uygulamalarindan farkli olarak acil titreşim, konumlu olay kaydi ve sessiz bildirim akisini tek deneyimde birlestirir.

## 3. Rakip Analizi
| Rakip | Eksigi | Bizim farkimiz |
|-------|--------|----------------|
| Generic sound meter app'ler | Sadece dB gosterir, guvenlik odagi yok | Esik asilinca otomatik acil aksiyon |
| Akilli saat uyarilari | Cihaz bagimliligi ve ek maliyet | Tek telefonla calisan cozum |
| Genel engelli yardim app'leri | Ses tehlikesine ozel degil | Isitme engelli odakli tek problem-tek cozum |

## 4. Kullanici Hikayeleri (User Stories)
- US-1: Isitme engelli bir kullanici olarak, riskli ses oldugunda telefonu avucumda titreşimle hissetmek istiyorum.
- US-2: Kullanici olarak uyari esigini bulundugum ortama gore ayarlamak istiyorum.
- US-3: Kullanici olarak internet olmadan da tehlike kayitlarimi gorebilmek istiyorum.
- US-4: Kullanici olarak olay anindaki konumu sonradan bakabilmek istiyorum.

## 5. MVP Kapsami (Bu Hafta)
- [x] Gercek zamanli ses izleme (noise_meter)
- [x] Esik bazli otomatik alarm mekanizmasi
- [x] Guclu titreşim patern uyarisi
- [x] Yerel bildirim gonderimi
- [x] Konum cekme ve olaya ekleme
- [x] Olay gecmisini local saklama (shared_preferences)
- [x] Erişilebilir ve buyuk dokunma alanli arayuz

## 6. Teknik Mimari
- Framework: Flutter 3.41+
- Dil: Dart 3.11+
- Ana dosya: `lib/main.dart`
- Paketler:
  - `noise_meter` (mikrofon desibel stream)
  - `geolocator` (konum)
  - `flutter_local_notifications` (bildirim)
  - `vibration` (haptic alarm)
  - `permission_handler` (izin akislari)
  - `shared_preferences` (offline gecmis)
  - `intl` (tarih formatlama)
- Veri saklama:
  - Basit JSON listesi local shared preferences icinde tutulur.

## 7. Erisilebilirlik (a11y) Beyani
- [x] Baslat/durdur eylemleri minimum 48x48 dp ustu dokunma alanina sahip.
- [x] Kritik butonlarda semantics label tanimli.
- [x] Metinler yuksek okunabilirlik icin buyuk ve sade.
- [x] Renk tek basina anlam tasimaz; metin ve ikonla desteklenir.
- [x] TalkBack/VoiceOver testleri sinif ici gercek cihazda tamamlanacak.

## 8. Gizlilik ve Guvenlik
- Ham ses kaydi sunucuya aktarilmaz, yalnizca dB degeri kullanilir.
- Olay verileri cihazda local tutulur.
- Konum bilgisi yalnizca uyari aninda kaydedilir.
- Ilk acilista kullaniciya gerekli izinlerin amaci net aciklanir.

## 9. Gelecek Asamalar (MVP Disi)
- Ses tipini ayirma (siren, korna, bagirma) icin edge ML modeli
- Acil kisilere otomatik SMS/konum paylasimi
- Akilli saat entegrasyonu
- Cift dil destegi (TR + EN)
- Disa aktarilabilir olay raporu (PDF/CSV)
