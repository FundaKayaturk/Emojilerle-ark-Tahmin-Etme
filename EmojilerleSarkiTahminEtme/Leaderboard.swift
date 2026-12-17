//
//  Leaderboard.swift
//  EmojilerleSarkiTahminEtme
//
//  Telefonda saklanan liderlik tablosu: en iyi 10 skor.
//

import Foundation

/// Tablodaki bir satır.
struct ScoreEntry: Codable, Identifiable {
    var id = UUID()
    let name: String
    let score: Int
    let date: Date
}

enum Leaderboard {
    static let maxEntries = 10
    private static let key = "leaderboard"

    /// Kayıtlı skorlar, büyükten küçüğe.
    static func load() -> [ScoreEntry] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let entries = try? JSONDecoder().decode([ScoreEntry].self, from: data) else {
            return []
        }
        return entries
    }

    /// Bu puan tabloya girer mi?
    static func qualifies(_ score: Int) -> Bool {
        guard score > 0 else { return false }
        let entries = load()
        return entries.count < maxEntries || score > (entries.last?.score ?? 0)
    }

    /// Yeni skoru ekle, sırala, ilk 10'u sakla.
    static func add(name: String, score: Int) {
        var entries = load()
        entries.append(ScoreEntry(name: name, score: score, date: .now))
        entries.sort { $0.score > $1.score }
        entries = Array(entries.prefix(maxEntries))
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
