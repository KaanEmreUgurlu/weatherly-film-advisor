# Weatherly Film Advisor

Günlük hava durumuna, o anki ruh haline ve tercih ettiğin film türüne göre
sana özel film önerileri sunan bir Flutter uygulaması.

## Özellikler

- **Hesap:** e-posta ve şifreyle kayıt, giriş, çıkış; oturum uygulama kapansa da sürer.
- **Hava durumu:** cihaz konumu veya elle seçilen şehir (Open-Meteo, anahtar gerekmez).
- **3 soru:** ruh hali, film türü, kimlerle izleneceği.
- **Öneriler:** seçilen tür her filmde bulunur; hava, ruh hali ve eşlik durumu sıralamayı belirler.
  Aileyle izlerken korku ve gerilim sonuçlardan tamamen çıkarılır.
- **Film detayı:** fragman, oyuncular ve Türkiye'de izlenebileceği platformlar (JustWatch verisi).
- **Puan ve not:** filmlere 1-10 puan ve not eklenir, düzenlenir, silinir.
- **Listeler:** favoriler, izleneceklerim, puanladıklarım ve geçmiş; hesaba kayıtlıdır.
- **Tasarım:** açık/koyu tema, hava durumuna göre değişen üst panel, telefona ve geniş ekrana uyum.

## Mimari

```
Flutter uygulaması
   ├─► Supabase Auth ............ kayıt, giriş, oturum
   ├─► Supabase veritabanı ...... listeler, puanlar, notlar (RLS ile korunur)
   ├─► tmdb, tmdb-image ──► TMDB  filmler ve afişler (ara sunucu)
   └─► Open-Meteo ............... hava durumu ve şehir arama
```

| Klasör | Görevi |
|---|---|
| `lib/models` | Veri sınıfları |
| `lib/services` | Sunucularla konuşan sınıflar |
| `lib/providers` | Ekranların durumu (state) |
| `lib/screens` | Ekranlar |
| `lib/widgets` | Birden çok yerde kullanılan parçalar |
| `lib/core` | Ayarlar, tema, form kontrolleri |
| `supabase` | Veritabanı tabloları ve ara sunucu kodu |

## Güvenlik

- TMDB anahtarı uygulamada değil, Supabase'in gizli değerlerinde durur.
- `lib/core/config/api_config.dart` içindeki Supabase anahtarı herkese açık türdendir (publishable);
  veriyi RLS kuralları korur: her kullanıcı yalnızca kendi satırlarına erişir.
- `tmdb` ara sunucusu yalnızca giriş yapmış kullanıcıya yanıt verir.

## Çalıştırma

```bash
flutter pub get
flutter run
```

Kendi Supabase projenle kurmak için:

1. `supabase/migrations` içindeki SQL'i çalıştır, `supabase/functions` içindeki iki işlevi yayınla.
2. **Edge Functions → Secrets** bölümüne `TMDB_API_KEY` değerini ekle
   ([TMDB](https://www.themoviedb.org) hesabında Settings → API → API Key).
3. **Authentication → Sign In / Providers → User Signups** altında "Confirm email" seçeneğini kapat.
4. `lib/core/config/api_config.dart` içindeki adresi ve publishable anahtarı değiştir.

## Test ve statik analiz

```bash
flutter analyze
flutter test
```

## Veri kaynakları

- Film verisi: [TMDB](https://www.themoviedb.org). Bu ürün TMDB API'sini kullanır ancak TMDB tarafından onaylanmamış veya sertifikalandırılmamıştır.
- Hava durumu ve şehir arama: [Open-Meteo](https://open-meteo.com).
- İzleme platformları: JustWatch (TMDB üzerinden).
