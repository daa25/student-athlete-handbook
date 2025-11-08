"""
generate_affiliate_site.py
Builds the Student-Athlete Handbook site with affiliate/product data.
"""

import os, json, shutil
from pathlib import Path
from datetime import datetime

ROOT = Path(__file__).parent
OUT_DIR = ROOT / "out-affiliate-site"
ASSETS_DIR = ROOT / "assets"
PDF_SOURCE = ROOT / "Best_Practices_Handbook.pdf"

def ensure_dirs():
    OUT_DIR.mkdir(exist_ok=True)
    (OUT_DIR / "assets").mkdir(exist_ok=True)
    print(f"[+] Output folder: {OUT_DIR}")

def copy_static_assets():
    if ASSETS_DIR.exists():
        for item in ASSETS_DIR.iterdir():
            dest = OUT_DIR / "assets" / item.name
            if item.is_file():
                shutil.copy(item, dest)
        print("[+] Copied static assets.")
    if PDF_SOURCE.exists():
        shutil.copy(PDF_SOURCE, OUT_DIR / "Best_Practices_Handbook.pdf")
        print("[+] Handbook PDF copied.")

def build_index_html():
    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Student-Athlete Handbook</title>
<style>
body {{
  font-family: Arial, sans-serif;
  background: #f4f4f4;
  color: #222;
  margin: 0; padding: 0;
}}
header {{
  background: #1e40af;
  color: white;
  text-align: center;
  padding: 2rem;
}}
section {{
  padding: 1.5rem 2rem;
}}
a.button {{
  background: #2563eb;
  color: white;
  padding: 0.7rem 1.2rem;
  border-radius: 6px;
  text-decoration: none;
}}
</style>
</head>
<body>
<header>
  <h1>🏈 Student-Athlete Handbook</h1>
  <p>Daily Routines • Workouts • Nutrition • Game-Day Focus</p>
</header>
<section>
  <h2>Download Handbook</h2>
  <p>Access your personalized handbook below.</p>
  <a href="Best_Practices_Handbook.pdf" class="button">Download PDF</a>
</section>
<section>
  <h2>Recommended Gear</h2>
  <ul>
    <li>Resistance Bands</li>
    <li>Compression Shirts</li>
    <li>Hydration Bottles</li>
    <li>Workout Shoes</li>
  </ul>
</section>
<footer style="text-align:center;padding:2rem;">
  <small>&copy; {datetime.now().year} Coach D Training & Performance</small>
</footer>
</body>
</html>"""
    (OUT_DIR / "index.html").write_text(html, encoding="utf-8")
    print("[+] index.html generated.")

def main():
    print("=== Building Student-Athlete Handbook site ===")
    ensure_dirs()
    copy_static_assets()
    build_index_html()
    print("✅ Site generated successfully!")
    print(f"Open: {OUT_DIR / 'index.html'}")

if __name__ == "__main__":
    main()
