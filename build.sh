set -e
mkdir -p public/assets
cp src/index.html public/index.html
python3 - <<'PY'
from pathlib import Path
page = Path('public/index.html')
page.write_text(page.read_text().replace('<meta name="twitter:card" content="summary">', Path('src/meta.html').read_text().strip()))
PY
grep -q 'og-v3.png' public/index.html
cp favicon.svg favicon.ico apple-touch-icon.png public/
cp assets/logo-email.png assets/og-v3.png public/assets/
mkdir -p public/assets/app public/demo/green-directions public/demo/mint public/demo/home-assets
cp assets/app/*.png public/assets/app/
cp demo-source/green-directions/index.html demo-source/green-directions/app.js demo-source/green-directions/base.css demo-source/green-directions/premium.css public/demo/green-directions/
cp -R demo-source/green-directions/assets public/demo/green-directions/
cp -R demo-source/mint/logos public/demo/mint/
cp demo-source/home-assets/* public/demo/home-assets/
cat > public/demo/index.html <<'EOF'
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta http-equiv="refresh" content="0;url=/demo/green-directions/?direction=forest&amp;dark=accent&amp;theme=dark&amp;embed=1"><title>Paevos app demo</title></head><body><a href="/demo/green-directions/?direction=forest&amp;dark=accent&amp;theme=dark&amp;embed=1">Open Paevos demo</a></body></html>
EOF
cp assets/og-v3.png public/assets/og.png
cp assets/og-v3.png public/assets/og-v2.png
