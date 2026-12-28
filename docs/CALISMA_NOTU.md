# Çalışma notu

Bu notu kod yanında açıkken oku. Önce büyük resmi, sonra "Veri nasıl akıyor?"
bölümünü anla; soruları en sona bırak ve cevapları kendi cümlelerinle söylemeyi dene.

## 1. Büyük resim

Uygulama dört katmandan oluşur. Her katman yalnızca bir altındakini bilir:

```
Ekran (screens, widgets)   → kullanıcının gördüğü
   ↕ watch / read
Provider (providers)       → ekranın durumu: veri, yükleniyor, hata
   ↕
Servis (services)          → internetle konuşur
   ↕
Sunucu                     → Supabase, TMDB, Open-Meteo
```

Model sınıfları (`models`) bu katmanlar arasında taşınan veridir.

**Neden böyle?** Tasarımı değiştirirken veritabanı koduna, sunucuyu değiştirirken
ekranlara dokunmak gerekmez. Testlerde de gerçek servis yerine sahtesi verilebilir.

## 2. Dosyalar

Yanında ⭐ olanlardan başla; projenin mantığı onlarda.

### Başlangıç
- `main.dart`: Supabase'i başlatır, servisleri oluşturup uygulamaya verir.
- ⭐ `app.dart`: Oturum yoksa `AuthScreen`, varsa `RootScreen` gösterir. Kullanıcıya ait
  provider'ları kullanıcı kimliğiyle (`ValueKey(userId)`) kurar; hesap değişince hepsi sıfırlanır.

### core
- `api_config.dart`: Supabase adresi, herkese açık anahtar, ara sunucu adresleri.
- `app_theme.dart`: Açık ve koyu tema.
- `validators.dart`: Form kontrolleri. Uygunsa `null`, değilse hata mesajı döner.
- `app_exception.dart`: Kullanıcıya gösterilecek hata sınıfı ve veritabanı hatalarını çeviren `guardData`.
- `get_json.dart`: İki REST API'nin ortak GET isteği.

### models
- `movie.dart`: Film. `movie_review.dart`: Film + puan + not.
- `answers.dart`: Üç sorunun seçenekleri. `genre.dart`: TMDB tür numaraları.
- `weather_info.dart`, `city.dart`, `app_user.dart`.

### services
- `auth_service.dart`: Kayıt, giriş, çıkış; hata kodlarını Türkçeye çevirir.
- ⭐ `review_service.dart`: `movie_reviews` tablosunda ekleme, okuma, güncelleme, silme.
- `favorite_service.dart`: `saved_movies` tablosunda favoriler.
- `tmdb_service.dart`: Filmleri ara sunucudan ister. `weather_service.dart`: Hava ve şehir arama.
- ⭐ `recommendation_query.dart`: Cevapları ve havayı film aramasına çevirir, filmleri sıralar.

### providers
- ⭐ `auth_provider.dart`: Kullanıcı kim, işlem sürüyor mu, hata var mı.
- `weather_provider.dart`: Seçili şehir ve hava.
- `favorite_provider.dart`: Favoriler. ⭐ `review_provider.dart`: Puanlar ve notlar.

### screens ve widgets
- ⭐ `auth_screen` (giriş/kayıt), `root_screen` (alt menü), ⭐ `home_screen` (sorular),
  `recommendation_screen`, `movie_detail_screen`, `library_screen`.
- ⭐ `review_sheet` (puan formu), `question`, `weather_card`, `city_search_sheet`,
  `movie_grid`, `poster`, `error_view`, `content_width`.

### supabase
- `migrations/...sql`: İki tablo ve erişim kuralları.
- `functions/tmdb`: Film verisi ara sunucusu. `functions/tmdb-image`: Afiş ara sunucusu.

## 3. Veri nasıl akıyor?

### Giriş
1. `AuthScreen._submit()` formu doğrular (`_formKey.currentState!.validate()`).
2. `AuthProvider.signIn()` → `AuthService.signIn()` → Supabase.
3. Supabase bir jeton (JWT) döner; paket bunu cihazda saklar.
4. `AuthProvider` yeni kullanıcıyı servisten okur ve `notifyListeners()` çağırır.
5. `app.dart` içindeki `Selector` kullanıcı kimliğinin değiştiğini görür, ana ekranı açar.

Bu yüzden girişten sonra elle sayfa değiştirme (`Navigator.push`) yoktur.

### Öneri
1. `HomeScreen` cevapları kendi içinde `setState` ile tutar. Üçüncü cevapta bir
   `RecommendationQuery` oluşturup `RecommendationScreen(query: query)` ile **gönderir**.
2. `RecommendationScreen` açılınca `TmdbService.fetchRecommendations(query)` çağrılır.
   Servis ara sunucuya, o da TMDB'ye sorar.
3. `query.rank()` filmleri sıralar: seçilen tür **zorunlu**; ruh hali 2, hava 1, kiminle
   izlendiği 1 puan verir ve yalnızca **sıralamayı** etkiler.
4. `FutureBuilder` yükleniyor, hata veya film listesini gösterir.

Örnek: Yağmur + hüzünlü + komedi → komediler gelir; aynı zamanda dram olanlar 3 puanla başa geçer.

### Favoriye ekleme
1. Kalp düğmesi `FavoriteProvider.toggle(movie)` çağırır.
2. `FavoriteService.add()` veritabanına yazar.
3. Yazma başarılıysa liste güncellenir ve `notifyListeners()` ile kalp dolar. Başarısızsa
   liste değişmez, ekranın altında hata mesajı çıkar.

### Puan verme
1. Detay ekranı filmi `showReviewSheet(context, movie)` ile forma **gönderir**.
2. Form doğrulanır, `ReviewProvider.save()` çağrılır: kayıt yoksa `insert`, varsa `update`.
3. Form `Navigator.pop(message)` ile sonucu detay ekranına **geri döndürür**.

## 4. Kriterler kodda nerede?

| Kriter | Yer |
|---|---|
| Model sınıfları, OOP | `models/`, servis ve provider sınıfları |
| Yeniden kullanılabilir bileşen | `widgets/` (`ErrorView`, `Question`, `MovieGrid`) |
| State yönetimi | `providers/` + `ChangeNotifier` |
| Callback | `Question.onSelected`, `ErrorView.onRetry` |
| Ekrana veri gönderme | `RecommendationScreen(query: query)`, `MovieDetailScreen(movie: movie)` |
| Ekrandan veri alma | `showReviewSheet`, `showCitySearch` |
| Form ve doğrulama | `auth_screen.dart`, `review_sheet.dart`, `validators.dart` |
| Kimlik doğrulama | `auth_service.dart`, `auth_provider.dart` |
| Yetkilendirme | SQL dosyasındaki RLS kuralları, `functions/tmdb` içindeki `isSignedIn` |
| Create / Read / Update / Delete | `review_service.dart` içindeki dört metot |
| Hata yönetimi | `AppException`, `guardData`, `getJson`, `ErrorView` |
| REST API | `get_json.dart`, `tmdb_service.dart`, `weather_service.dart` |

## 5. Sorulabilecek sorular

**Neden Provider kullandın, `setState` yetmez miydi?**
`setState` yalnızca kendi widget'ını yeniler. Favoriler hem detay hem liste ekranında
gerekiyor; Provider aynı veriyi ikisine de verir. Yalnızca bir ekranı ilgilendiren
durumlarda (üç sorunun cevapları) `setState` kullandım.

**`context.watch` ile `context.read` farkı nedir?**
`watch` dinler, veri değişince ekran yeniden çizilir. `read` bir kez okur; düğmeye basınca
işlem yapmak için kullanılır.

**`notifyListeners()` ne yapar?**
Provider'ı dinleyen widget'lara "değiştim, yeniden çizil" der.

**`StatelessWidget` ile `StatefulWidget` farkı?**
İlki dışarıdan gelen veriyi gösterir. İkincisinin kendi değişen durumu vardır, örneğin
`AuthScreen` metin kutularını ve giriş/kayıt kipini tutar.

**`dispose` neden var?**
`TextEditingController` gibi nesneler ekran kapanınca bellekte kalmasın diye bırakılır.

**`Future`, `async`, `await` nedir?**
İnternet isteği zaman alır. `Future` "sonra gelecek sonuç" demektir, `await` onu bekler;
bu sırada arayüz donmaz.

**Doğrulama nasıl çalışıyor?**
Her alanın `validator`'ı vardır. `validate()` hepsini çalıştırır; biri mesaj döndürürse
form gönderilmez, mesaj alanın altında görünür.

**Şifreler nerede?**
Uygulamada saklanmaz. Supabase şifrenin kendisini değil özetini (hash) saklar.

**Oturum uygulama kapanınca nasıl sürüyor?**
Supabase paketi jetonu cihazda saklar, `Supabase.initialize` açılışta geri yükler.

**Kimlik doğrulama ile yetkilendirme farkı?**
Doğrulama "sen kimsin?" (giriş), yetkilendirme "neye erişebilirsin?" (RLS) sorusudur.

**RLS nedir?**
Row Level Security: veritabanının her satır için uyguladığı kural. Bizde
`auth.uid() = user_id`, yani satırın sahibi değilsen göremez ve değiştiremezsin.
Sorgularda kullanıcı filtresi olmamasının nedeni budur; biri uygulamayı atlasa da çalışır.

**`using` ile `with check` farkı?**
`using` hangi mevcut satırlara erişilebileceğini, `with check` yazılan yeni satırın
kurala uyup uymadığını denetler. İkincisi başkası adına kayıt eklemeyi engeller.

**API anahtarı kodda duruyor, bu açık değil mi?**
Oradaki "publishable" anahtar herkese açık olmak için tasarlanmıştır, tek başına veri
vermez. Gizli olan TMDB anahtarı uygulamada yoktur, sunucuda durur.

**Ara sunucu neden var?**
İki neden: TMDB anahtarını gizlemek ve bazı ağlarda TMDB adresleri çözülemediği için
filmlerin yine de gelmesini sağlamak.

**`upsert` nedir?**
Satır yoksa ekler, varsa üzerine yazar. Aynı film favorilere iki kez eklenmesin diye kullandım.

**Neden film bilgisini `jsonb` olarak sakladın?**
Listeyi göstermek için her filmi yeniden TMDB'ye sormamak için. Dezavantajı, TMDB'deki
bir değişikliğin (örneğin puanın) kayıtlı filme yansımamasıdır.

**İnternet yoksa ne olur?**
İstek en geç 15 saniyede vazgeçer ve `AppException` fırlatılır. Provider mesajı `error`
içine yazar, ekranda mesaj ve "Tekrar dene" düğmesi görünür.

**`WeatherProvider.load` içindeki `requested != city` kontrolü neden var?**
Kullanıcı hızlıca şehir değiştirirse eski şehrin cevabı sonradan gelebilir. Şehir artık
aynı değilse o cevap yok sayılır.

**`saved_movies` tablosunda neden `list` sütunu var?**
Aynı tabloda birden çok liste tutulabilsin diye. Şu an yalnızca `favorites` kullanılıyor;
"izleneceklerim" gibi bir liste eklemek için yeni tablo gerekmez.

**Farklı ekran boyutlarına nasıl uyuyor?**
`ContentWidth` geniş ekranda içeriği ortalar, film ızgarası genişliğe göre sütun sayısını
kendisi belirler. Testler 360 ve 1600 piksel genişlikte çalışıyor.

## 6. Senden küçük değişiklik istenirse

| İstek | Nerede |
|---|---|
| Tema rengi | `app_theme.dart` → `_seed` |
| En kısa şifre uzunluğu | `validators.dart` → `newPassword` |
| Yeni ruh hali veya film türü | `answers.dart` → `Mood`, `GenreChoice` |
| Yağmurda önerilen türler | `weather_info.dart` → `WeatherCondition.rain` |
| Açılıştaki şehir | `weather_provider.dart` → `city` |
| Menüye yeni sekme | `root_screen.dart` |

Bunlardan ikisini sınavdan önce kendin yapıp geri al; en iyi çalışma budur.

## 7. Değerlendirme günü

- Ücretsiz Supabase projesi yaklaşık bir hafta az kullanılırsa duraklar. Bir gün önce
  uygulamayı açıp giriş yap ve öneri al.
- Uygulamayı okulun ağında önceden dene; sorun olursa telefonunun internetini kullan.
- Önceden bir hesap aç, birkaç film puanla; ekranlar boş görünmesin.
