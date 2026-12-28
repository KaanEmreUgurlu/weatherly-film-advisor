# Weatherly: hesap, bulut kayıt ve ara sunucu tasarımı

> **Güncelleme (28.12.2026):** Koda çalışmayı kolaylaştırmak için uygulama sadeleştirildi.
> İzleneceklerim, geçmiş, cihaz konumu, fragman, oyuncular, platformlar, profil ekranı ve
> şifre tekrarı alanı çıkarıldı. Aşağıda bunlardan söz eden yerler ilk sürümü anlatır.
> Veritabanı ve ara sunucu değişmedi.

## Amaç

Uygulamayı "İleri Mobil Programlama Dönem Sonu Projesi" kriterlerine uydurmak:
kimlik doğrulama, form doğrulama, tam CRUD, veri güvenliği ve sunum.
Kod sade ve kolay açıklanabilir kalmalı.

## Kapsam dışı

Misafir girişi, şifre sıfırlama, sosyal giriş, eski yerel listelerin taşınması.

## Değerlendirilen yollar

| Yol | Artı | Eksi |
|---|---|---|
| Auth + veritabanı + ara sunucu (**seçildi**) | Tüm eksikleri kapatır, DNS sorununu çözer | Biraz daha fazla kod |
| Auth + veritabanı | Daha az kod | TMDB anahtarı uygulamada kalır |

## Ekranlar

- `app.dart`: oturum yoksa `AuthScreen`, varsa `RootScreen`.
- `AuthScreen`: tek form, giriş ve kayıt kipi. Ad, e-posta, şifre, şifre tekrarı.
- `ProfileScreen`: ad, e-posta, sayılar, çıkış.
- `ReviewSheet`: 1-10 puan, en fazla 500 karakter not; ekle, düzenle, sil.
- `LibraryScreen`: Favoriler, İzleneceklerim, Puanladıklarım, Geçmiş.

## Veri

- `saved_movies (user_id, list, movie_id, movie, added_at)`
- `movie_reviews (user_id, movie_id, movie, rating, note, created_at, updated_at)`
- İki tabloda da RLS açık: kullanıcı yalnızca `user_id = auth.uid()` satırlarına erişir.

## Ara sunucu

- `tmdb`: oturum açmış kullanıcı ister; yalnızca film listesi ve film detayı yolları açık.
- `tmdb-image`: herkese açık; yalnızca belirli boyutlardaki TMDB görsellerini verir.
- TMDB anahtarı yalnızca Supabase gizli değerlerinde (`TMDB_API_KEY`) durur.

## Hata yönetimi

Servisler Türkçe mesajlı istisna fırlatır; provider'lar durumu tutar, ekranlar gösterir.
Kaydetme başarısız olursa ekrandaki değişiklik geri alınır.

## Doğrulama

Birim ve widget testleri; iki ayrı hesapla RLS denemesi; Chrome ve Android emülatörü.
