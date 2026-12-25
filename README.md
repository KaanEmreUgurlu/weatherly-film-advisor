# Weatherly Film Advisor

Günlük hava durumuna, o anki ruh haline ve tercih ettiğin film türüne göre
sana özel film önerileri sunan bir Flutter uygulaması.

## Nasıl çalışır?

1. Uygulama açıldığında konumunu kullanarak **Open-Meteo** üzerinden bulunduğun
   yerin anlık hava durumunu çeker (API anahtarı gerekmez, tamamen ücretsiz).
2. Sırasıyla 3 kısa soru sorar:
   - **"Bugün nasıl hissediyorsun?"** (mutlu, hüzünlü, sakin, enerjik, stresli)
   - **"Ne tür bir film izlemek istersin?"** (aksiyon, komedi, dram, korku, romantik, bilim kurgu, animasyon, belgesel, gerilim, fantastik)
   - **"Kimlerle izleyeceksin?"** (yalnız, sevgilimle, ailemle, arkadaşlarımla)
3. Hava durumu + verdiğin cevaplar bir puanlama motorunda (`lib/services/recommendation_engine.dart`)
   birleştirilir ve en uygun film türleri belirlenir (ör. yağmurlu + hüzünlü ⇒ dram/romantik,
   güneşli + enerjik ⇒ aksiyon/macera; ailenle izleyeceksen korku/gerilim önerilerden çıkarılır).
4. Bu türlere göre **TMDB (The Movie Database)** üzerinden popüler filmler listelenir; bir filme
   dokunarak posterini, konusunu, puanını ve süresini gösteren detay ekranına geçebilirsin.

## Proje yapısı

```
lib/
  main.dart                  Uygulama girişi, .env yükleme
  app.dart                   MaterialApp + Provider kurulumu
  core/
    config/api_config.dart   TMDB anahtarını .env'den okur
    theme/app_theme.dart     Uygulama teması
  models/                    WeatherInfo, QuestionnaireAnswers (Mood/GenrePreference/Company), Movie, MovieDetail
  services/                  LocationService, WeatherService (Open-Meteo), TmdbService, RecommendationEngine
  providers/                 WeatherProvider, RecommendationProvider (Provider ile state management)
  screens/                   HomeScreen (hava durumu + soru akışı), RecommendationScreen, MovieDetailScreen
  widgets/                   WeatherCard, QuestionStep, MovieGridCard
```

## Kurulum

### 1. Bağımlılıkları indir

```bash
flutter pub get
```

### 2. TMDB API anahtarını ayarla

Film verileri **TMDB (The Movie Database)** üzerinden ücretsiz bir API anahtarıyla çekilir:

1. https://www.themoviedb.org adresinde ücretsiz bir hesap oluştur.
2. Hesap ayarlarında **Settings → API** sekmesine git.
3. "Request an API Key" ile **Developer** seçeneğini seç ve kısa formu doldur
   (kişisel/eğitim amaçlı kullanım için genelde anında onaylanır, kredi kartı istenmez).
4. Sana verilen **API Key (v3 auth)** değerini kopyala.
5. Proje kök dizininde `.env.example` dosyasını `.env` olarak kopyala (veya var olan
   `.env` dosyasını düzenle) ve anahtarını yapıştır:

   ```
   TMDB_API_KEY=senin_api_anahtarin
   ```

`.env` dosyası `.gitignore` içinde olduğu için anahtarın kazara commit'lenmez.
Hava durumu tarafı için (Open-Meteo) herhangi bir anahtar gerekmez.

### 3. Çalıştır

```bash
flutter run
```

Konum izni istendiğinde izin vermen gerekiyor; hava durumu bu konuma göre hesaplanıyor.

## Test ve statik analiz

```bash
flutter analyze   # statik analiz
flutter test      # widget testi + puanlama motoru (recommendation engine) testleri
```

## Notlar

- `RecommendationEngine`, hava durumu / ruh hali / tür tercihi / eşlik durumuna göre
  ağırlıklı bir puanlama yaparak en uygun 3 TMDB tür id'sini seçer; eşleştirme
  mantığını değiştirmek için `lib/services/recommendation_engine.dart` dosyasındaki
  tabloları düzenlemen yeterli.
- State management için `provider` paketi kullanıldı (`WeatherProvider`,
  `RecommendationProvider`).
- TMDB anahtarı ayarlanmadan uygulama çalışsa da film önerisi ekranında
  anlaşılır bir hata mesajı gösterilir.
