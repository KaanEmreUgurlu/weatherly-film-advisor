// Film verisi ara sunucusu: uygulama buraya sorar, burası gizli anahtarla TMDB'ye.
import { createClient } from 'npm:@supabase/supabase-js@2.121.0'

const TMDB_URL = 'https://api.themoviedb.org/3'

// Yalnızca uygulamanın ihtiyaç duyduğu iki adrese izin verilir.
const ALLOWED_PATH = /^\/(discover\/movie|movie\/\d+)$/

const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers':
    'authorization, apikey, content-type, x-client-info',
}

function reply(status: number, body: string) {
  return new Response(body, {
    status,
    headers: { ...CORS, 'Content-Type': 'application/json; charset=utf-8' },
  })
}

const fail = (status: number, message: string) =>
  reply(status, JSON.stringify({ message }))

/** İstekteki jeton (JWT) geçerli bir kullanıcıya mı ait? */
async function isSignedIn(req: Request): Promise<boolean> {
  const token = req.headers.get('Authorization')?.replace('Bearer ', '')
  if (!token) return false
  const keys = JSON.parse(Deno.env.get('SUPABASE_PUBLISHABLE_KEYS')!)
  const supabase = createClient(Deno.env.get('SUPABASE_URL')!, keys['default'])
  const { data, error } = await supabase.auth.getUser(token)
  return !error && data.user !== null
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: CORS })
  if (req.method !== 'GET') return fail(405, 'Yalnızca GET desteklenir.')

  const url = new URL(req.url)
  const path = url.pathname.replace(/^(\/functions\/v1)?\/tmdb/, '')
  if (!ALLOWED_PATH.test(path)) return fail(404, 'Bu adres desteklenmiyor.')

  const key = Deno.env.get('TMDB_API_KEY')
  if (!key) return fail(503, 'TMDB_API_KEY tanımlı değil.')

  try {
    if (!(await isSignedIn(req))) return fail(401, 'Giriş yapman gerekiyor.')

    url.searchParams.set('api_key', key)
    const response = await fetch(`${TMDB_URL}${path}?${url.searchParams}`)
    if (!response.ok) {
      console.error('TMDB hatası', response.status)
      return fail(502, 'TMDB isteği başarısız oldu.')
    }
    return reply(200, await response.text())
  } catch (_) {
    // Hata metni gizli anahtarı içeren adresi taşıyabilir, bu yüzden yazılmaz.
    return fail(502, 'TMDB servisine ulaşılamadı.')
  }
})
