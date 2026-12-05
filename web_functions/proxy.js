// وسيط خاص بموقع هدف على Cloudflare Pages: يجيب الأخبار والمصادر اللي تمنع المتصفح (CORS)
// يمرر فقط للمواقع اللي يستخدمها التطبيق، ويحفظ النتيجة 5 دقايق
const ALLOW = [
  'news.google.com',
  'feeds.bbci.co.uk',
  'www.skysports.com',
  'www.theguardian.com',
  'www.skynewsarabia.com',
  'en.wikipedia.org',
  'translate.googleapis.com',
  'www.thesportsdb.com',
  'site.api.espn.com',
  'site.web.api.espn.com',
];

export async function onRequest({ request }) {
  const target = new URL(request.url).searchParams.get('url');
  if (!target) return new Response('missing url', { status: 400 });
  let u;
  try {
    u = new URL(target);
  } catch {
    return new Response('bad url', { status: 400 });
  }
  if (u.protocol !== 'https:' || !ALLOW.includes(u.hostname)) {
    return new Response('forbidden', { status: 403 });
  }
  const up = await fetch(u.toString(), {
    headers: { 'User-Agent': 'Mozilla/5.0 (compatible; HadafScores/1.0)' },
    cf: { cacheTtl: 300, cacheEverything: true },
  });
  const res = new Response(up.body, up);
  res.headers.set('Access-Control-Allow-Origin', '*');
  res.headers.set('Cache-Control', 'public, max-age=300');
  res.headers.delete('Set-Cookie');
  return res;
}
