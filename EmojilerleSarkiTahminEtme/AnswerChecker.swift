//
//  AnswerChecker.swift
//  EmojilerleSarkiTahminEtme
//
//  Oyuncunun yazdığı cevabı şarkı adıyla karşılaştırır.
//  Büyük/küçük harf, Türkçe karakter (ı/i, ş/s, ğ/g, ü/u, ö/o, ç/c),
//  noktalama ve fazla boşluk farkları önemsenmez.
//

import Foundation

enum AnswerChecker {
    /// Metni karşılaştırmaya hazır hale getirir.
    /// Örnek: "  Domates, BİBER   Patlıcan! " -> "domates biber patlican"
    static func normalize(_ text: String) -> String {
        let lower = text.lowercased(with: Locale(identifier: "tr_TR"))

        let turkishMap: [Character: Character] = [
            "ı": "i", "ş": "s", "ğ": "g", "ü": "u", "ö": "o", "ç": "c", "â": "a", "î": "i", "û": "u"
        ]
        let simplified = String(lower.map { turkishMap[$0] ?? $0 })

        // Harf ve rakam dışındaki her şeyi boşluğa çevir, sonra fazla boşlukları at.
        let lettersOnly = simplified.map { $0.isLetter || $0.isNumber ? $0 : " " }
        return String(lettersOnly)
            .split(separator: " ")
            .joined(separator: " ")
    }

    /// Cevap doğru mu? Şarkı adını ve kabul edilen diğer yazılışları kontrol eder.
    static func isCorrect(_ answer: String, for song: Song) -> Bool {
        let guess = normalize(answer)
        guard !guess.isEmpty else { return false }
        let accepted = [song.title] + song.altAnswers
        return accepted.contains { normalize($0) == guess }
    }
}
