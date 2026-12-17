//
//  GameViewModel.swift
//  EmojilerleSarkiTahminEtme
//
//  Oyunun beyni: hangi sorudayız, puan kaç, cevap doğru mu?
//  Kategori, süre modu ve günün bulmacası da burada.
//

import Foundation
import Observation

@Observable
final class GameViewModel {
    /// Bir turda en fazla kaç soru sorulur.
    static let questionsPerRound = 10

    static let secondsPerQuestion = 30

    private let allSongs: [Song]
    let config: GameConfig

    private(set) var roundSongs: [Song] = []   // Bu turun soruları (karışık sırada)
    private(set) var currentIndex = 0          // Kaçıncı sorudayız
    private(set) var score = 0                 // Toplam puan
    private(set) var correctCount = 0          // Kaç soru doğru bilindi
    private(set) var isCorrect: Bool? = nil    // nil: bu soruda henüz tahmin yok
    private(set) var isFinished = false        // Tur bitti mi?
    private(set) var hintsUsed = 0             // Bu soruda kaç ipucu açıldı (0–3)
    private(set) var didPass = false           // Bu soru pas geçildi mi?
    private(set) var choices: [String] = []    // 3. ipucu: 4 şık
    private(set) var wrongAttempts = 0         // Bu sorudaki yanlış deneme sayısı (sallanma için)
    private(set) var outcomes: [QuestionOutcome] = []   // Her sorunun sonucu (paylaşım için)
    private(set) var timeLeft = GameViewModel.secondsPerQuestion
    private(set) var lastPoints = 0            // Son doğru cevabın kazandırdığı puan

    var answer = ""                            // Oyuncunun yazdığı cevap

    init(config: GameConfig = GameConfig(), songs: [Song] = SongLoader.loadSongs() + CustomPuzzles.load()) {
        self.config = config
        self.allSongs = songs
        startNewRound()
    }

    /// Tur bitince sonuç ekranına giden özet.
    var summary: GameSummary {
        GameSummary(score: score, correct: correctCount, total: roundSongs.count, outcomes: outcomes, config: config)
    }

    /// Ekrandaki şarkı.
    var currentSong: Song? {
        roundSongs.indices.contains(currentIndex) ? roundSongs[currentIndex] : nil
    }

    // MARK: Puan kuralları
    /// Her tur bu kadar puanla başlar (ipucu alabilmek için).
    static let startingScore = 100
    /// Doğru cevap her zaman bu kadar puan kazandırır.
    static let pointsPerCorrect = 100
    /// İpuçlarının bedeli toplam puandan düşer: 1. ipucu 20, 2. ipucu 30, 3. ipucu 40.
    static let hintCosts = [20, 30, 40]
    static var maxHints: Int { hintCosts.count }

    /// Bu soruda doğru cevap kaç puan kazandırır. Süre modunda kalan her saniye +2 bonus.
    var pointsForThisQuestion: Int {
        Self.pointsPerCorrect + (config.isTimed ? timeLeft * 2 : 0)
    }

    /// Sıradaki ipucunun bedeli (ipucu kalmadıysa nil).
    var nextHintCost: Int? {
        hintsUsed < Self.maxHints ? Self.hintCosts[hintsUsed] : nil
    }

    /// Soru bitti mi? (Doğru bilindi ya da pas geçildi.)
    var isQuestionDone: Bool { isCorrect == true || didPass }

    /// Daha ipucu alınabilir mi?
    /// Puanın yetmiyorsa ipucu alınamaz.
    var canTakeHint: Bool {
        guard !isQuestionDone, let cost = nextHintCost else { return false }
        return score >= cost
    }

    /// 2. ipucu: ilk harf ve harf sayısı. Örnek: "Kuzu Kuzu" -> "K _ _ _   _ _ _ _"
    var titlePattern: String {
        guard let title = currentSong?.title else { return "" }
        var isFirstLetter = true
        let words = title.split(separator: " ").map { word in
            word.map { char -> String in
                if isFirstLetter { isFirstLetter = false; return String(char) }
                return char.isLetter ? "_" : String(char)
            }.joined(separator: " ")
        }
        return words.joined(separator: "   ")
    }

    /// Bir sonraki ipucunu aç.
    func takeHint() {
        guard canTakeHint, let cost = nextHintCost else { return }
        score -= cost
        hintsUsed += 1
        if hintsUsed == Self.maxHints { makeChoices() }
    }

    /// Doğru şarkı + 3 rastgele başka şarkı, karışık sırada.
    private func makeChoices() {
        guard let song = currentSong else { return }
        let others = allSongs.filter { $0.id != song.id }.shuffled().prefix(3).map(\.title)
        choices = ([song.title] + others).shuffled()
    }

    /// Şıklardan birine basınca.
    func choose(_ title: String) {
        answer = title
        submitAnswer()
    }

    /// Soruyu pas geç: puan yok, doğru cevap gösterilir.
    func pass() {
        guard !isQuestionDone else { return }
        didPass = true
        outcomes.append(.missed)
    }

    /// Süre modunda her saniye çağrılır.
    func tick() {
        guard config.isTimed, !isQuestionDone, !isFinished, timeLeft > 0 else { return }
        timeLeft -= 1
        if timeLeft <= 5 && timeLeft > 0 { Sounds.tick() }
        if timeLeft == 0 {
            Sounds.wrong()
            pass()
        }
    }

    /// Yeni tur: soruları seç, puanları sıfırla.
    func startNewRound() {
        if config.isDaily {
            roundSongs = DailyPuzzle.songs(from: SongLoader.loadSongs())
        } else {
            let pool = allSongs.filter { config.category.includes($0) }
            roundSongs = SeenPuzzles.pick(Self.questionsPerRound, from: pool)
            SeenPuzzles.markSeen(roundSongs.map(\.id))
        }
        outcomes = []
        currentIndex = 0
        score = Self.startingScore
        correctCount = 0
        resetQuestionState()
        isFinished = roundSongs.isEmpty
    }

    /// Cevabı kontrol et, doğruysa puanı ekle.
    func submitAnswer() {
        guard let song = currentSong, !isQuestionDone else { return }
        if AnswerChecker.isCorrect(answer, for: song) {
            lastPoints = pointsForThisQuestion
            isCorrect = true
            score += lastPoints
            correctCount += 1
            outcomes.append(hintsUsed == 0 ? .perfect : .withHints)
            Sounds.correct()
        } else {
            isCorrect = false
            wrongAttempts += 1
            Sounds.wrong()
        }
    }

    /// Sonraki soruya geç; son soruysa turu bitir.
    func nextQuestion() {
        if currentIndex + 1 < roundSongs.count {
            currentIndex += 1
            resetQuestionState()
        } else {
            if config.isDaily { DailyPuzzle.markPlayed() }
            isFinished = true
        }
    }

    private func resetQuestionState() {
        answer = ""
        isCorrect = nil
        hintsUsed = 0
        didPass = false
        wrongAttempts = 0
        choices = []
        timeLeft = Self.secondsPerQuestion
    }
}
