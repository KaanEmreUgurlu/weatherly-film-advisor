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

### Başlangıç
- `main.dart`: Supabase'i başlatır, servisleri oluşturup uygulamaya verir.
- `app.dart`: Oturum yoksa `AuthScreen`, varsa `RootScreen` gösterir. Kullanıcıya ait
  provider'ları kullanıcı kimliğiyle (`ValueKey(userId)`) kurar; hesap değişince hepsi sıfırlanır.

### core
- `api_config.dart`: Supabase adresi, herkese açık anahtar, görsel adresi üretimi.
- `app_theme.dart`: Açık ve koyu tema, havaya göre renkler.
- `validators.dart`: Form kontrolleri. Uygunsa `null`, değilse hata mesajı döner.
- `run_action.dart`: Bir işlemi çalıştırır, hata olursa SnackBar gösterir.

### models
- `movie.dart`, `movie_detail.dart`: Liste için kısa, detay ekranı için geniş film bilgisi.
- `movie_review.dart`: Film + puan + not.
- `app_user.dart`, `city.dart`, `weather_info.dart`, `questionnaire_answers.dart`.
- `library_list.dart`: Üç listenin enum'u. `load_status.dart`: yükleniyor / yüklendi / hata.

### services
- `auth_service.dart`: Kayıt, giriş, çıkış; hata kodlarını Türkçeye çevirir.
- `library_service.dart`: `saved_movies` tablosu. `review_service.dart`: `movie_reviews` tablosu.
- `data_exception.dart`: Veritabanı hatalarını anlaşılır mesaja çevirir (`guardData`).
- `tmdb_service.dart`: Filmleri ara sunucudan ister.
- `weather_service.dart`, `location_service.dart`: Hava durumu, şehir arama, konum.
- `recommendation_engine.dart`: Cevapları ve havayı film sorgusuna çevirir. İnternete çıkmaz.

### providers
- `auth_provider.dart`: Kullanıcı kim, işlem sürüyor mu, hata var mı.
- `weather_provider.dart`: Hava durumu ve seçili şehir.
- `recommendation_provider.dart`: Üç sorunun cevapları, öneriler, sayfalama.
- `library_provider.dart`: Üç liste. `review_provider.dart`: Puanlar ve notlar.

### screens ve widgets
- `auth_screen`, `root_screen` (alt menü), `home_screen` (sorular), `recommendation_screen`,
  `movie_detail_screen`, `library_screen`, `profile_screen`.
- `review_sheet` (puan formu), `password_field`, `error_view`, `movie_grid`, `movie_grid_card`,
  `review_card`, `question_step`, `weather_card`, `city_search_sheet`, `content_width`.

### supabase
- `migrations/...sql`: İki tablo ve erişim kuralları.
- `functions/tmdb`: Film verisi ara sunucusu. `functions/tmdb-image`: Afiş ara sunucusu.

## 3. Veri nasıl akıyor?

### Giriş
1. `AuthScreen._submit()` formu doğrular (`_formKey.currentState!.validate()`).
2. `AuthProvider.signIn()` → `AuthService.signIn()` → Supabase.
3. Supabase bir jeton (JWT) döner; paket bunu cihazda saklar.
4. `userChanges` akışı yeni kullanıcıyı bildirir, `AuthProvider` `notifyListeners()` çağırır.
5. `app.dart` içindeki `Selector` kullanıcı kimliğinin değiştiğini görür, ana ekranı açar.

Bu yüzden girişten sonra elle sayfa değiştirme (`Navigator.push`) yoktur.

### Öneri
1. `HomeScreen` üç cevabı `RecommendationProvider`'a yazar.
2. `RecommendationEngine.buildQuery()` sorguyu üretir: seçilen tür **zorunlu**; ruh hali
   (2 puan), hava (1 puan) ve kiminle izlendiği (1 puan) **sıralamayı** etkiler.
3. `TmdbService.discoverMovies()` ara sunucuya sorar, o da TMDB'ye.
4. `_ranked()` filmleri puana göre sıralar.

Örnek: Yağmur + hüzünlü + komedi → komediler gelir; aynı zamanda dram olanlar 3 puanla başa geçer.

### Favoriye ekleme
1. `LibraryProvider.toggle()` listeyi **hemen** değiştirir, ekran beklemez.
2. `LibraryService.save()` veritabanına yazar.
3. Yazma başarısızsa eski liste geri konur ve hata gösterilir.

### Puan verme
1. Detay ekranı filmi `showReviewSheet(context, movie)` ile forma **gönderir**.
2. Form doğrulanır, `ReviewProvider.save()` çağrılır: kayıt yoksa `insert`, varsa `update`.
3. Form `Navigator.pop(message)` ile sonucu detay ekranına **geri döndürür**.

## 4. Kriterler kodda nerede?

| Kriter | Yer |
|---|---|
| Model sınıfları, OOP | `models/`, servis ve provider sınıfları |
| Yeniden kullanılabilir bileşen | `widgets/` (`ErrorView`, `PasswordField`, `ReviewCard`) |
| State yönetimi | `providers/` + `ChangeNotifier` |
| Callback | `QuestionStep`, `MovieGridCard.onTap`, `ErrorView.onRetry` |
| Ekrana veri gönderme | `MovieDetailScreen(movie: movie)` |
| Ekrandan veri alma | `showReviewSheet`, çıkış onayı diyaloğu |
| Form ve doğrulama | `auth_screen.dart`, `review_sheet.dart`, `validators.dart` |
| Kimlik doğrulama | `auth_service.dart`, `auth_provider.dart` |
| Yetkilendirme | SQL dosyasındaki RLS kuralları, `functions/tmdb` içindeki `isSignedIn` |
| Create / Read / Update / Delete | `review_service.dart` içindeki dört metot |
| Hata yönetimi | `guardData`, `AuthService._guard`, `ErrorView`, `runAction` |
| REST API | `tmdb_service.dart`, `weather_service.dart` |

## 5. Sorulabilecek sorular

**Neden Provider kullandın, `setState` yetmez miydi?**
`setState` yalnızca kendi widget'ını yeniler. Favoriler hem detay hem liste hem profil
ekranında gerekiyor; Provider aynı veriyi hepsine verir. Yalnızca bir widget'ı ilgilendiren
durumlarda (şifreyi göster/gizle) yine `setState` kullandım.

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
Satır yoksa ekler, varsa günceller. Aynı film geçmişte iki kez görünmesin diye kullandım.

**Neden film bilgisini `jsonb` olarak sakladın?**
Listeyi göstermek için her filmi yeniden TMDB'ye sormamak için. Dezavantajı, TMDB'deki
bir değişikliğin kayıtlı filme yansımamasıdır; detay ekranı güncel bilgiyi çeker.

**İnternet yoksa ne olur?**
Servis 15 saniye sonra vazgeçer ve anlaşılır bir hata fırlatır. Provider durumu `error`
yapar, ekranda mesaj ve "Tekrar dene" düğmesi görünür.

**`_request` sayacı ne işe yarıyor?**
Kullanıcı hızlıca şehir değiştirirse eski isteğin cevabı geç gelebilir. Her istek numara
alır; numarası eskiyen cevap yok sayılır.

**Farklı ekran boyutlarına nasıl uyuyor?**
`ContentWidth` geniş ekranda içeriği ortalar, film ızgarası genişliğe göre sütun sayısını
kendisi belirler. Testler 360 ve 1600 piksel genişlikte çalışıyor.

## 6. Senden küçük değişiklik istenirse

| İstek | Nerede |
|---|---|
| Tema rengi | `app_theme.dart` → `_seed` |
| En kısa şifre uzunluğu | `validators.dart` → `minPasswordLength` |
| Yeni ruh hali | `questionnaire_answers.dart` (enum) + `recommendation_engine.dart` (`_moodGenres`) |
| Yağmurda önerilen türler | `recommendation_engine.dart` → `_weatherGenres` |
| Geçmişte tutulan film sayısı | `library_list.dart` → `history(limit: 50)` |
| Menüye yeni sekme | `root_screen.dart` |

Bunlardan ikisini sınavdan önce kendin yapıp geri al; en iyi çalışma budur.

## 7. Değerlendirme günü

- Ücretsiz Supabase projesi yaklaşık bir hafta az kullanılırsa duraklar. Bir gün önce
  uygulamayı açıp giriş yap ve öneri al.
- Uygulamayı okulun ağında önceden dene; sorun olursa telefonunun internetini kullan.
- Önceden bir hesap aç, birkaç film puanla; ekranlar boş görünmesin.
