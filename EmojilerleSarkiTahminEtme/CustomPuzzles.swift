//
//  CustomPuzzles.swift
//  EmojilerleSarkiTahminEtme
//
//  Oyuncunun "Bulmaca Ekle" ekranından eklediği bulmacalar. Telefonda saklanır.
//

import Foundation

enum CustomPuzzles {
    private static let key = "customPuzzles"

    static func load() -> [Song] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let songs = try? JSONDecoder().decode([Song].self, from: data) else { return [] }
        return songs
    }

    static func save(_ songs: [Song]) {
        if let data = try? JSONEncoder().encode(songs) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    /// Yeni bulmaca ekler. Emoji grupları boşlukla ayrılır: "👀 💵 🙌🔥"
    static func add(title: String, artist: String, emojiText: String) {
        var songs = load()
        let groups = emojiText.split(separator: " ").map { Clue(emoji: String($0)) }
        let newID = 100_000 + (songs.map(\.id).max() ?? 0) + 1
        songs.append(Song(id: newID, title: title, artist: artist, clues: groups, altAnswers: [], difficulty: 2))
        save(songs)
    }

    static func delete(id: Int) {
        save(load().filter { $0.id != id })
    }
}
