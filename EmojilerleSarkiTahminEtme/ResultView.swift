//
//  ResultView.swift
//  EmojilerleSarkiTahminEtme
//
//  Sonuç ekranı: toplam puan, doğru sayısı, yeni rekor (Adım 8–10).
//

import SwiftUI

struct ResultView: View {
    let summary: GameSummary
    let onPlayAgain: () -> Void
    let onHome: () -> Void

    @AppStorage("highScore") private var highScore = 0
    @State private var isNewRecord = false

    /// Son yazılan isim hatırlanır.
    @AppStorage("playerName") private var playerName = ""
    @State private var canSave = false     // Bu skor tabloya girebilir mi?
    @State private var didSave = false

    private var score: Int { summary.score }
    private var correctCount: Int { summary.correct }
    private var totalCount: Int { summary.total }

    var body: some View {
        ScrollView {
        VStack(spacing: 20) {

            VStack(spacing: 10) {
                Text(isNewRecord ? "🏆" : "📼")
                    .font(.system(size: 72))
                Text("Kaset bitti!")
                    .font(Theme.font(.title))
                Text("\(score) puan")
                    .font(.system(size: 48, weight: .black, design: .rounded))
                Text("\(totalCount) sorudan \(correctCount) tanesini bildin")
                    .font(Theme.font(.headline, weight: .bold))
                Text(summary.outcomes.map(\.rawValue).joined())
                    .font(.system(size: 24))
                if isNewRecord {
                    Text("Yeni rekor! 🎉")
                        .font(Theme.font(.title2))
                        .foregroundStyle(Theme.pink)
                }
            }
            .foregroundStyle(Theme.ink)
            .padding(24)
            .frame(maxWidth: .infinity)
            .chunkyCard(fill: Theme.yellow, corner: 26)

            ShareLink(item: summary.shareText) {
                Text("📤 Sonucu Paylaş")
            }
            .buttonStyle(ChunkyButtonStyle(fill: Theme.yellow))

            leaderboardSection


            Button("Tekrar Oyna ▶︎", action: onPlayAgain)
                .buttonStyle(ChunkyButtonStyle(fill: Theme.pink, text: Theme.cream))

            Button("Ana Ekran", action: onHome)
                .buttonStyle(ChunkyButtonStyle())

        }
        .padding(24)
        }
        .themedBackground()
        .navigationBarBackButtonHidden()
        .onAppear {
            saveHighScore()
            canSave = !summary.config.isDaily && Leaderboard.qualifies(score)
        }
    }

    /// Skor tabloya girebiliyorsa isim sorup kaydeder.
    @ViewBuilder
    private var leaderboardSection: some View {
        if didSave {
            Text("Liderlik tablosuna eklendi 🏅")
                .font(Theme.font(.headline))
                .foregroundStyle(Theme.ink)
        } else if canSave {
            VStack(spacing: 10) {
                Text("Liderlik tablosuna gir!")
                    .font(Theme.font(.headline))
                    .foregroundStyle(Theme.ink)
                HStack(spacing: 12) {
                    TextField("Adın", text: $playerName)
                        .submitLabel(.done)
                        .onSubmit(saveToLeaderboard)
                        .chunkyField()
                    Button("Kaydet", action: saveToLeaderboard)
                        .buttonStyle(ChunkyButtonStyle(fill: Theme.pink, text: Theme.cream))
                        .frame(width: 110)
                        .disabled(playerName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func saveToLeaderboard() {
        let name = playerName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty, !didSave else { return }
        Leaderboard.add(name: name, score: score)
        didSave = true
    }

    /// Puan rekordan yüksekse kaydet.
    private func saveHighScore() {
        if score > highScore {
            highScore = score
            isNewRecord = true
        }
    }
}

#Preview {
    ResultView(
        summary: GameSummary(score: 540, correct: 6, total: 7, outcomes: [.perfect, .withHints, .missed], config: GameConfig()),
        onPlayAgain: { }, onHome: { }
    )
}
