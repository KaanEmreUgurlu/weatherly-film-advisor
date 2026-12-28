// Afiş ara sunucusu: TMDB görsellerini kullanıcının ağından bağımsız getirir.
// Gizli bilgi içermediği için giriş istemez.

// Örnek: /w500/abc123.jpg
const ALLOWED_PATH = /^\/(w185|w500|w780)\/[A-Za-z0-9]+\.(jpg|png)$/

const CORS = { 'Access-Control-Allow-Origin': '*' }

Deno.serve(async (req) => {
  if (req.method !== 'GET') {
    return new Response(null, { status: 405, headers: CORS })
  }

  const path = new URL(req.url).pathname
    .replace(/^(\/functions\/v1)?\/tmdb-image/, '')
  if (!ALLOWED_PATH.test(path)) {
    return new Response(null, { status: 404, headers: CORS })
  }

  try {
    const image = await fetch(`https://image.tmdb.org/t/p${path}`)
    if (!image.ok) {
      return new Response(null, { status: image.status, headers: CORS })
    }
    return new Response(image.body, {
      headers: {
        ...CORS,
        'Content-Type': image.headers.get('Content-Type') ?? 'image/jpeg',
        // Görseller değişmez; cihaz bir hafta boyunca yeniden indirmez.
        'Cache-Control': 'public, max-age=604800, immutable',
      },
    })
  } catch (_) {
    return new Response(null, { status: 502, headers: CORS })
  }
})
