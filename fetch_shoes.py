import urllib.request
import re
import json

url = 'https://pngimg.com/gallery/running-shoes'
req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'})
try:
    with urllib.request.urlopen(req) as resp:
        html = resp.read().decode('utf-8', errors='ignore')
        imgs = re.findall(r'src=["\'](https://pngimg\.com/uploads/running_shoes/[^"\']+)["\']', html)
        print("Found direct uploads:", len(imgs), imgs[:5])
        if not imgs:
            imgs = re.findall(r'href=["\'](/image/\d+)["\']', html)
            print("Found image pages:", len(imgs), imgs[:5])
except Exception as e:
    print("Error:", e)
