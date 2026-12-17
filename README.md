<div align="center">

<img src="docs/icon.png" width="140" alt="Emojilerle Şarkı ikonu" />

# 📼 Emojilerle Şarkı

**Emojilere bak, şarkıyı bul!**
Retro kaset temalı, Türkçe şarkı tahmin oyunu.

![Platform](https://img.shields.io/badge/platform-iOS%2017%2B-lightgrey?logo=apple)
![Swift](https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-0A84FF)
![Backend](https://img.shields.io/badge/backend-yok-55B5B0)
![Bulmaca](https://img.shields.io/badge/bulmaca-91-D13A6D)

</div>

---

## 🎮 Nasıl oynanır?

Kasetin etiketinde birkaç emoji belirir. Her emoji bir kelimeyi, bir sesi ya da bir kelime oyununu anlatır.
Şarkının adını yaz, **Tahmin et**'e bas.

| Emojiler | Cevap | Neden? |
| :---: | :---: | --- |
| 🥣🏰 | Çanakkale İçinde | çanak + kale |
| 🤪🩸👨 | Delikanlım | deli + kan + lım |
| 🌈 💤💭 🏨 | Renkli Rüyalar Oteli | renkli · rüyalar · otel |
| ⏰/🛑 | Dursun Zaman | üst üste emoji: duran saat |

Takılırsan ipucu al, ama her ipucu puanından düşer. 😉

## ✨ Özellikler

| | Özellik | Açıklama |
| :---: | --- | --- |
| 📼 | **Retro kaset teması** | Dönen makaralar, ilerleme bandı, kalın çerçeveli butonlar |
| 💡 | **3 aşamalı ipucu** | Sanatçı (−20) → ilk harf ve harf sayısı (−30) → 4 şık (−40) |
| 🎲 | **Kategoriler** | Karışık, Pop, Rock, Arabesk, Türkü |
| ⏱️ | **Süreli mod** | Soru başına 30 saniye, kalan her saniye +2 bonus |
| 📅 | **Günün Bulmacası** | Herkese aynı 5 soru, sonucu 🟩🟨⬛ şeklinde paylaş |
| 📤 | **Meydan okuma** | O anki bulmacayı cevapsız olarak arkadaşına gönder |
| 🏅 | **Liderlik tablosu** | Telefonda saklanan en iyi 10 skor |
| ✍️ | **Bulmaca Ekle** | Kendi bulmacanı yaz, kelime → emoji yardımcısıyla hızlıca kur |
| 🔁 | **Tekrar yok** | Görülen bulmacalar, liste bitene kadar tekrar gelmez |
| 🔊 | **Ses ve titreşim** | Doğruda ve yanlışta farklı geri bildirim |

## 📱 Ekran Görüntüleri

<!-- Ekran görüntülerini docs/screenshots/ klasörüne ekleyip aşağıdaki satırın başındaki yorum işaretlerini kaldır. -->
<!--
| Ana ekran | Oyun | Sonuç |
| :---: | :---: | :---: |
| <img src="docs/screenshots/home.png" width="230" /> | <img src="docs/screenshots/game.png" width="230" /> | <img src="docs/screenshots/result.png" width="230" /> |
-->

_Yakında eklenecek._

## 🚀 Çalıştırma

```bash
git clone https://github.com/FundaKayaturk/Emojilerle-ark-Tahmin-Etme.git
open Emojilerle-ark-Tahmin-Etme/EmojilerleSarkiTahminEtme.xcodeproj
```

1. Xcode'da bir iPhone simülatörü seç.
2. **⌘R** ile çalıştır.
3. Gerçek bir cihazda çalıştırmak için *Signing & Capabilities* altından kendi **Team**'ini seç.

## 🧩 Kendi bulmacanı ekle

**Uygulamadan:** Ana ekran → **✍️ Bulmaca Ekle**.

**Koddan:** `EmojilerleSarkiTahminEtme/songs.json` dosyasına bir kayıt ekle:

```json
{
  "id": 200,
  "title": "Kuzu Kuzu",
  "artist": "Tarkan",
  "clues": [{ "emoji": "🐑" }, { "emoji": "🐑" }],
  "altAnswers": [],
  "difficulty": 1,
  "category": "pop",
  "rows": [["🐑", "🐑"]]
}
```

| Yazım | Görünüm |
| --- | --- |
| `"🐑"` | Tek emoji |
| `"🍀/❌"` | ❌, 🍀'nin **üstüne** biner |
| `"☁️(⛓️)"` | ⛓️ ortada büyük, ☁️ **etrafında** |
| `rows` | Emojileri satır satır ve öbek öbek dizer (isteğe bağlı) |

## 🗂️ Proje yapısı

```
EmojilerleSarkiTahminEtme/
├── GameViewModel.swift      # Oyun mantığı: puan, ipucu, süre, tur
├── GameMode.swift           # Kategori, günün bulmacası, sesler, paylaşım
├── GameView.swift           # Oyun ekranı
├── CassetteView.swift       # Kaset çizimi
├── ClueView.swift           # Emoji, üst üste ve çevreleme çizimi
├── HomeView.swift           # Ana ekran
├── ResultView.swift         # Sonuç ekranı
├── Leaderboard*.swift       # Liderlik tablosu
├── AddPuzzleView.swift      # Bulmaca ekleme ekranı
├── CustomPuzzles.swift      # Eklenen bulmacaların saklanması
├── EmojiSuggestions.swift   # Kelime → emoji sözlüğü
├── AnswerChecker.swift      # Türkçe karakterleri tanıyan cevap kontrolü
├── Theme.swift              # Renkler ve buton stilleri
├── Song.swift · SongLoader.swift
└── songs.json               # Bulmacalar
```

## 🛣️ Yol haritası

- [ ] Ekran görüntüleri
- [ ] Game Center liderlik tablosu
- [ ] Meydan okuma bağlantısıyla doğrudan bulmacayı açma
- [ ] Daha fazla arabesk bulmaca

## 📝 Not

Bu, kişisel bir öğrenme projesidir. Şarkı adları ve sanatçı adları yalnızca bulmaca amacıyla kullanılmıştır. Şarkı sözleri uygulamada saklanmaz. Sanatçılarla bir bağlantısı yoktur.

<div align="center">

Made with ❤️ & 🎵 by **Funda Kayatürk**

</div>
