# Rebuild site/index.html and baked_raw.json from hosted/index.html (the reverse of build_hosted.sh).
# Use after another thread edited the built pages in the repo.
import re,json
h=open('hosted/index.html').read()
i=h.index('<head><meta charset="utf-8">\n');j=h.index('<script>window.SAGA_BAKED=');k=h.index('</script>\n',j)+10
json.dump(json.loads(h[j+len('<script>window.SAGA_BAKED='):k-10]),open('baked_raw.json','w'),ensure_ascii=False)
h=h[:i]+'<head>'+h[k:]
h=h.replace('<head><meta name="viewport"','<head><meta charset="utf-8"><meta name="viewport"',1)
h=re.sub(r'<title>[^<]*</title>','<title>SAGA: a post-code club for games as art</title><link rel="artifact-thumbnail" href="thumb.jpg">',h,count=1)
a=h.index('<body><noscript>');b=h.index('</noscript>',a)+11
open('site/index.html','w').write(h[:a]+'<body>'+h[b:])
