//
//  SongLoader.swift
//  EmojilerleSarkiTahminEtme
//
//  songs.json dosyasını uygulamanın içinden okur.
//

import Foundation

enum SongLoader {
    /// songs.json içindeki tüm şarkıları döndürür. Bir sorun olursa boş liste döner.
    static func loadSongs() -> [Song] {
        guard let url = Bundle.main.url(forResource: "songs", withExtension: "json") else {
            print("songs.json bulunamadı")
            return []
        }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode([Song].self, from: data)
        } catch {
            print("songs.json okunamadı: \(error)")
            return []
        }
    }
}
