import os
import urllib.request
import json
import time

# Jangan hardcode API key. Set dulu di environment:
#   PowerShell: $env:GEMINI_API_KEY = "xxx"
api_key = os.environ['GEMINI_API_KEY']
url = f'https://generativelanguage.googleapis.com/v1beta/models/gemini-3-flash-preview:generateContent?key={api_key}'

prompt = """
Sebagai Chef Masakan Indonesia, buatkan 2 rekomendasi resep masakan yang lezat menggunakan bahan: Bayam.
Format WAJIB JSON array murni:
[
  {
    "title": "Sayur Bening Bayam Jagung",
    "description": "Sayur berkuah bening segar beraroma temu kunci yang menyehatkan.",
    "category": "Sayur & Sup",
    "cookingTimeMinutes": 15,
    "calories": 95,
    "difficulty": "Mudah",
    "requiredIngredients": ["Bayam", "Bawang Merah", "Bawang Putih", "Garam", "Gula"],
    "steps": [
      {
        "stepNumber": 1,
        "title": "Petik & Cuci Sayur",
        "instruction": "Petik daun bayam segar lalu cuci bersih di air mengalir."
      },
      {
        "stepNumber": 2,
        "title": "Rebus Bumbu & Masak",
        "instruction": "Didihkan air bersama irisan bawang merah dan temu kunci, masukkan bayam masak selama 2 menit."
      }
    ]
  }
]
"""

data = {
    'contents': [{'parts': [{'text': prompt}]}],
    'generationConfig': {
        'temperature': 0.3,
        'maxOutputTokens': 1200,
        'responseMimeType': 'application/json'
    }
}

t0 = time.time()
req = urllib.request.Request(url, data=json.dumps(data).encode(), headers={'Content-Type': 'application/json'})
with urllib.request.urlopen(req, timeout=15) as resp:
    res = json.loads(resp.read().decode())
    print('TIME:', round(time.time() - t0, 2), 's')
    print('OUTPUT:')
    print(res['candidates'][0]['content']['parts'][0]['text'])
