//
//  GameMode.swift
//  EmojilerleSarkiTahminEtme
//
//  Oyun ayarları (kategori, süre, günün bulmacası), tur özeti,
//  görülen bulmacaları hatırlama ve ses efektleri.
//

import Foundation
import AudioToolbox

// MARK: - Kategori

enum SongCategory: String, CaseIterable, Hashable, Identifiable {
    case karisik, pop, rock, arabesk, turku
    var id: String { rawValue }

    var title: String {
        switch self {
        case .karisik: "🎲 Karışık"
        case .pop: "🎤 Pop"
        case .rock: "🎸 Rock"
        case .arabesk: "🎻 Arabesk"
        case .turku: "🪕 Türkü"
        }
    }

    func includes(_ song: Song) -> Bool {
        self == .karisik || song.category == rawValue || (song.category == nil && self == .pop)
    }
}

// MARK: - Oyun ayarı

struct GameConfig: Hashable {
    var category: SongCategory = .karisik
    var isTimed = false        // Her soruya 30 saniye
    var isDaily = false        // Günün bulmacası: herkese aynı 5 soru

    static let daily = GameConfig(category: .karisik, isTimed: false, isDaily: true)
}

// MARK: - Tur özeti (sonuç ekranına gider)

/// Her sorunun sonucu: 🟩 ipucusuz doğru, 🟨 ipucuyla doğru, ⬛ pas / süre bitti
enum QuestionOutcome: String, Hashable {
    case perfect = "🟩", withHints = "🟨", missed = "⬛"
}

struct GameSummary: Hashable {
    let score: Int
    let correct: Int
    let total: Int
    let outcomes: [QuestionOutcome]
    let config: GameConfig

    /// Paylaşılacak metin: Wordle gibi.
    var shareText: String {
        let title = config.isDaily ? "📼 Emojilerle Şarkı – Günün Bulmacası \(DailyPuzzle.todayKey)" : "📼 Emojilerle Şarkı"
        return "\(title)\n\(outcomes.map(\.rawValue).joined())\n\(correct)/\(total) doğru · \(score) puan"
    }
}

// MARK: - Görülen bulmacalar

enum SeenPuzzles {
    private static let key = "seenPuzzleIDs"

    static func load() -> Set<Int> {
        Set(UserDefaults.standard.array(forKey: key) as? [Int] ?? [])
    }

    static func markSeen(_ ids: [Int]) {
        UserDefaults.standard.set(Array(load().union(ids)), forKey: key)
    }

    /// Önce görülmemişlerden seçer; yetmezse görülenlerden tamamlar.
    /// Hepsi görüldüyse listeyi sıfırlar.
    static func pick(_ count: Int, from songs: [Song]) -> [Song] {
        var seen = load()
        if songs.allSatisfy({ seen.contains($0.id) }) {
            let others = seen.subtracting(songs.map(\.id))
            UserDefaults.standard.set(Array(others), forKey: key)
            seen = others
        }
        let fresh = songs.filter { !seen.contains($0.id) }.shuffled()
        let old = songs.filter { seen.contains($0.id) }.shuffled()
        return Array((fresh + old).prefix(count))
    }
}

// MARK: - Günün bulmacası

enum DailyPuzzle {
    static let count = 5

    /// Bugünün anahtarı: "2026-12-17"
    static var todayKey: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: .now)
    }

    /// Aynı gün herkese aynı 5 şarkı (sadece hazır bulmacalardan).
    static func songs(from all: [Song]) -> [Song] {
        var rng = SeededGenerator(seed: UInt64(bitPattern: todayKey.hashValueStable))
        return Array(all.sorted { $0.id < $1.id }.shuffled(using: &rng).prefix(count))
    }

    private static let playedKey = "dailyPlayedDate"
    static var playedToday: Bool {
        UserDefaults.standard.string(forKey: playedKey) == todayKey
    }
    static func markPlayed() {
        UserDefaults.standard.set(todayKey, forKey: playedKey)
    }
}

/// Her cihazda aynı sonucu veren basit rastgele sayı üreteci.
nonisolated struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed == 0 ? 0x9E3779B97F4A7C15 : seed }
    mutating func next() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
}

extension String {
    /// Her açılışta aynı kalan hash (Swift'in hashValue'su her açılışta değişir).
    var hashValueStable: Int64 {
        var h: Int64 = 5381
        for b in utf8 { h = (h &* 33) &+ Int64(b) }
        return h
    }
}

// MARK: - Ses efektleri

enum Sounds {
    static func correct() { AudioServicesPlaySystemSound(1407) }  // kısa "başarılı" sesi
    static func wrong() { AudioServicesPlaySystemSound(1053) }    // kısa uyarı sesi
    static func tick() { AudioServicesPlaySystemSound(1104) }     // klavye tıkı (son saniyeler)
}
