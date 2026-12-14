#!/bin/sh
# Builds the public site for sagasociety.art from site/ into hosted/ (GitHub Pages repo tyleralterman/sagasociety.art).
# After running: cd hosted && git add -A && git commit -m "..." && git push
set -e
cd "$(dirname "$0")"
mkdir -p hosted
rsync -a --delete --exclude .git --exclude CNAME --exclude about --exclude manifesto --exclude apply \
  --exclude 404.html --exclude .nojekyll --exclude robots.txt --exclude sitemap.xml --exclude site.webmanifest \
  --exclude img/tdog_bird.webp --exclude tools --exclude work site/ hosted/
python3 - <<'PY'
import os, re, json, html
src = open('site/index.html').read()
SITE = 'https://sagasociety.art'
NAME = 'SAGA: the Society for the Advancement of Games as Art'
DESC = ('SAGA is a post-code club in Brooklyn for people exploring games as art, using generative AI to turn '
        'wild visions into playable demos. Thursdays 6:30–8:30pm, Jan 21 – Mar 4, 2027, at Fractal Campus.')
PAGES = {
  '':          ('SAGA: the Society for the Advancement of Games as Art', DESC, 'img/r3_plaza.webp'),
  'about/':    ('About · SAGA', 'Meet Tyler, who runs SAGA, and ask him anything about the club: what you will make, whether you need to code, and when and where we meet.', 'img/bg_labyrinth.webp'),
  'manifesto/':('Manifesto · SAGA', 'The SAGA manifesto on games as art. Being written; coming soon.', 'img/r3_desert_bones.webp'),
  'apply/':    ('Apply · SAGA', 'Apply to join SAGA, a club for making games as art in Brooklyn. Thursdays, Jan 21 – Mar 4, 2027.', 'img/r3_rooftops.webp'),
}
event = {
  "@context": "https://schema.org", "@type": "EventSeries", "name": NAME, "description": DESC,
  "url": SITE + "/", "image": SITE + "/og.jpg",
  "startDate": "2027-01-21T18:30:00-05:00", "endDate": "2027-03-04T20:30:00-05:00",
  "eventAttendanceMode": "https://schema.org/OfflineEventAttendanceMode", "eventStatus": "https://schema.org/EventScheduled",
  "location": {"@type": "Place", "name": "Fractal Campus",
               "address": {"@type": "PostalAddress", "streetAddress": "111 Conselyea St", "addressLocality": "Brooklyn",
                           "addressRegion": "NY", "addressCountry": "US"}},
  "organizer": {"@type": "Organization", "name": "SAGA", "url": SITE + "/"}}
noscript = ('<noscript><div style="max-width:640px;margin:40px auto;padding:0 20px;color:#f6eedb;font:18px/1.6 Georgia,serif">'
  '<h1>SAGA</h1><p><em>the Society for the Advancement of Games as Art</em></p>'
  '<p>SAGA is a post-code club for people exploring the potential of games as art. We explore generative AI as a tool for even '
  'nontechnical amateurs to beam their wild visions directly into the computer. By the end of the semester, you will have built and showcased a playable demo.</p>'
  '<p><b>When:</b> Thursdays, 6:30–8:30pm<br><b>Dates:</b> Jan 21 – Mar 4, 2027 · 6 sessions · no class Feb 11<br>'
  '<b>Where:</b> Fractal Campus, 111 Conselyea St, Brooklyn</p>'
  '<p><a style="color:#f3d79a" href="https://docs.google.com/forms/d/e/1FAIpQLSdmv2FNLd2ZzMbSUiTaM2xPZpl-r_8BUcrkXvaBYgb3ugansA/viewform">Apply here</a>. '
  'This site is a painted game; turn on JavaScript to walk through it.</p></div></noscript>')
LD = json.dumps(event).replace('<', '\\u003c')
# the words and conversation T-DOG wrote in the Claude version (db site/text, site/conv), saved to baked_raw.json;
# uploaded pictures and films live in site/media/<asset id>.<ext>
BAKED = ''
if os.path.exists('baked_raw.json'):
    B = json.load(open('baked_raw.json'))
    media = {f.split('.')[0]: f for f in os.listdir('site/media')} if os.path.isdir('site/media') else {}
    for it in B.get('conv', {}).get('items', []):
        keep = []
        for m in it.get('media', []):
            f = media.get(m.get('id'))
            if not f: continue
            m = dict(m, url='/media/' + f, type='video/mp4' if f.endswith('.mp4') else 'image/' + f.rsplit('.', 1)[1])
            keep.append(m)
        it['media'] = keep
    BAKED = '<script>window.SAGA_BAKED=' + json.dumps(B).replace('<', '\\u003c') + '</script>\n'
for path, (title, desc, bg) in PAGES.items():
    e = html.escape
    head = (f'<base href="/" data-hosted>\n<meta name="description" content="{e(desc)}">\n'
      f'<link rel="canonical" href="{SITE}/{path}">\n<meta name="theme-color" content="#0d0a14">\n'
      f'<meta property="og:type" content="website">\n<meta property="og:site_name" content="SAGA">\n'
      f'<meta property="og:title" content="{e(title)}">\n<meta property="og:description" content="{e(desc)}">\n'
      f'<meta property="og:url" content="{SITE}/{path}">\n<meta property="og:image" content="{SITE}/og.jpg">\n'
      f'<meta property="og:image:width" content="1200">\n<meta property="og:image:height" content="630">\n'
      f'<meta name="twitter:card" content="summary_large_image">\n'
      f'<link rel="icon" type="image/png" href="/favicon.png">\n<link rel="apple-touch-icon" href="/apple-touch-icon.png">\n'
      f'<link rel="manifest" href="/site.webmanifest">\n<link rel="preload" as="image" href="/{bg}" fetchpriority="high">\n'
      f'<script type="application/ld+json">{LD}</script>\n' + BAKED)
    h = src.replace('<meta charset="utf-8">', '', 1).replace('<head>', '<head><meta charset="utf-8">\n' + head, 1)
    h = re.sub(r'<title>[^<]*</title>', f'<title>{e(title)}</title>', h, count=1)
    h = h.replace('<link rel="artifact-thumbnail" href="thumb.jpg">', '', 1)
    h = h.replace('<body>', '<body>' + noscript, 1)
    os.makedirs('hosted/' + path, exist_ok=True)
    open('hosted/' + path + 'index.html', 'w').write(h)
    if path == '':
        open('hosted/404.html', 'w').write(h)
open('hosted/CNAME', 'w').write('sagasociety.art\n')
open('hosted/.nojekyll', 'w').write('')
open('hosted/robots.txt', 'w').write(f'User-agent: *\nAllow: /\nSitemap: {SITE}/sitemap.xml\n')
open('hosted/sitemap.xml', 'w').write('<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'
  + ''.join(f'  <url><loc>{SITE}/{p}</loc></url>\n' for p in PAGES) + '</urlset>\n')
open('hosted/site.webmanifest', 'w').write(json.dumps({"name": NAME, "short_name": "SAGA", "start_url": "/",
  "display": "standalone", "background_color": "#0d0a14", "theme_color": "#0d0a14",
  "icons": [{"src": "/icon-192.png", "sizes": "192x192", "type": "image/png"}, {"src": "/icon-512.png", "sizes": "512x512", "type": "image/png"}]}, indent=1))
PY
echo built
