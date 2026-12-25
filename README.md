# Weatherly Film Advisor

Günlük hava durumuna, o anki ruh haline ve tercih ettiğin film türüne göre
sana özel film önerileri sunan bir Flutter uygulaması.

## Özellikler

- **Hava durumu:** cihaz konumu veya elle seçilen şehir (Open-Meteo, anahtar gerekmez).
- **3 soru:** ruh hali, film türü, kimlerle izleneceği.
- **Öneriler:** seçilen tür her filmde bulunur; hava, ruh hali ve eşlik durumu sıralamayı belirler.
  Aileyle izlerken korku ve gerilim sonuçlardan tamamen çıkarılır.
- **Film detayı:** fragman, oyuncular ve Türkiye'de izlenebileceği platformlar (JustWatch verisi).
- **Listeler:** favoriler, izleneceklerim ve geçmiş (cihazda saklanır).
- **Tasarım:** açık/koyu tema, hava durumuna göre değişen üst panel, telefona ve geniş ekrana uyum.

## Demo modu

TMDB anahtarı yoksa uygulama **kurgusal örnek filmlerle** çalışır. Gerçek filmler için aşağıdaki kurulumu yap.

## Web'e yayınlarken dikkat

`.env` web derlemesine dosya olarak eklenir; siteyi açan herkes TMDB anahtarını okuyabilir.
Herkese açık yayından önce istekleri kendi sunucun üzerinden geçir.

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
flutter test      # birim ve uçtan uca widget testleri
```

## Veri kaynakları

- Film verisi: [TMDB](https://www.themoviedb.org). Bu ürün TMDB API'sini kullanır ancak TMDB tarafından onaylanmamış veya sertifikalandırılmamıştır.
- Hava durumu ve şehir arama: [Open-Meteo](https://open-meteo.com).
- İzleme platformları: JustWatch (TMDB üzerinden).
