//
//  Song.swift
//  EmojilerleSarkiTahminEtme
//
//  Bir bulmacanın verisi: şarkı adı, sanatçı ve emoji ipuçları.
//  Telif notu: şarkı sözlerinin tamamı tutulmaz, sadece emojiye denk gelen tek kelimeler.
//

import Foundation

/// Ekranda gösterilen tek bir emoji. (word alanı isteğe bağlı, oyunda gösterilmez.)
struct Clue: Codable, Hashable {
    let emoji: String
    var word: String? = nil
}

/// Tahmin edilecek bir şarkı.
struct Song: Codable, Identifiable {
    let id: Int
    let title: String        // Doğru cevap
    let artist: String       // 1. ipucu
    let clues: [Clue]        // Ekranda gösterilecek emojiler, sırasıyla
    let altAnswers: [String] // Kabul edilen başka yazılışlar
    let difficulty: Int      // 1 kolay, 2 orta, 3 zor
    var rows: [[String]]? = nil  // İsteğe bağlı: emojileri satır satır, öbek öbek göster
    var category: String? = nil   // pop, rock, arabesk, turku

    /// Tüm emojileri yan yana tek bir metin olarak verir: "🍅🌶️🍆"
    var emojiText: String {
        clues.map(\.emoji).joined(separator: " ")
    }
}
