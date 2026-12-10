#!/usr/bin/env bash
# بيجهّز نسخة الاستضافة علشان تفتح أسرع:
#  - كل ملفات JavaScript في ملف واحد مضغوط (بدل 25 ملف بيتحملوا ورا بعض)
#  - كل CSS في ملف واحد مضغوط
#  - الخطوط من الموقع نفسه بس (من غير Google Fonts) ومعاها preload للخط الأساسي
#  - رقم النسخة في اللينكات، فالمتصفح بيحتفظ بالملفات سنة ويجيب الجديد أول ما يطلع تحديث
# الاستخدام: dev/build-host.sh <فولدر الموقع> <رقم النسخة>
set -euo pipefail
SITE="$1"; VER="${2:-dev}"
V=$(printf '%s' "$VER" | tr -c 'A-Za-z0-9.' '-' | cut -c1-24)
cd "$SITE"

ESB="npx --yes esbuild@0.24.0"
$ESB js/app.js --bundle --format=esm --minify --target=es2020 --charset=utf8 --legal-comments=none \
  --external:./vendor/* --external:https://* --outfile=js/app.min.js --log-level=warning
cat css/fonts.css css/app.css > /tmp/all.css
$ESB /tmp/all.css --minify --charset=utf8 --loader:.css=css --log-level=warning > css/all.min.css

# الخط العربي العادي (400) بيتحمل بدري
PRE=$(python3 - <<'PY'
import re
css = open('css/fonts.css').read()
for blk in re.findall(r'@font-face\s*{[^}]*}', css):
    if 'font-weight: 400' in blk and 'U+0600' in blk:
        m = re.search(r"url\(([^)]+)\)", blk)
        if m: print(m.group(1).strip("'\"").replace('../', '')); break
PY
)

python3 - "$V" "$PRE" <<'PY'
import re, sys
v, pre = sys.argv[1], sys.argv[2]
h = open('index.html', encoding='utf-8').read()
h = re.sub(r'\s*<link rel="preconnect"[^>]*>', '', h)
h = re.sub(r'\s*<link href="https://fonts.googleapis.com[^>]*>', '', h)
h = re.sub(r'<link rel="stylesheet" href="css/fonts.css">\s*<link rel="stylesheet" href="css/app.css">',
           f'<link rel="stylesheet" href="css/all.min.css?v={v}">', h)
if pre:
    h = h.replace('<link rel="manifest"', f'<link rel="preload" href="{pre}" as="font" type="font/woff2" crossorigin>\n  <link rel="manifest"', 1)
h = h.replace('<script type="module" src="js/app.js"></script>', f'<script type="module" src="js/app.min.js?v={v}"></script>')
assert f'app.min.js?v={v}' in h and f'all.min.css?v={v}' in h, 'index.html مش زي المتوقع'
open('index.html', 'w', encoding='utf-8').write(h)
PY

# الملفات اللي ليها رقم نسخة بتتخزن عند المتصفح سنة، ومضغوطة
for d in js css fonts img; do
  [ -d "$d" ] || continue
  cat > "$d/.htaccess" <<'HT'
<IfModule mod_expires.c>
  ExpiresActive On
  ExpiresDefault "access plus 1 year"
</IfModule>
<IfModule mod_headers.c>
  Header set Cache-Control "public, max-age=31536000, immutable"
</IfModule>
<IfModule mod_deflate.c>
  AddOutputFilterByType DEFLATE application/javascript text/javascript text/css image/svg+xml
</IfModule>
HT
done
# الصور والخطوط من غير رقم نسخة: أسبوع بس
sed -i 's/max-age=31536000, immutable/max-age=604800/; s/plus 1 year/plus 7 days/' img/.htaccess 2>/dev/null || true
echo "✔ نسخة الاستضافة اتجهزت: $(du -k js/app.min.js | cut -f1)KB JS و $(du -k css/all.min.css | cut -f1)KB CSS — النسخة $V"
