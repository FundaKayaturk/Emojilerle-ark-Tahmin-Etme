//
//  HomeView.swift
//  EmojilerleSarkiTahminEtme
//
//  Ana ekran (retro kaset teması): kategori, mod seçimi, en yüksek puan.
//

import SwiftUI

struct HomeView: View {
    let onStart: (GameConfig) -> Void
    let onLeaderboard: () -> Void
    let onAddPuzzle: () -> Void

    /// Telefonda saklanan en yüksek puan.
    @AppStorage("highScore") private var highScore = 0
    @State private var category: SongCategory = .karisik
    @State private var dailyPlayed = DailyPuzzle.playedToday

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                CassetteView(
                    clues: [Clue(emoji: "🎵"), Clue(emoji: "🙂"), Clue(emoji: "🎤")],
                    progress: 0.35
                )

                VStack(spacing: 6) {
                    Text("Emojilerle Şarkı")
                        .font(Theme.font(.largeTitle, weight: .black))
                    Text("Emojilerden şarkıyı bul!")
                        .font(Theme.font(.headline, weight: .bold))
                }
                .foregroundStyle(Theme.ink)

                Text("🏆 En yüksek puan: \(highScore)")
                    .font(Theme.font(.headline))
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .chunkyCard(fill: Theme.yellow, corner: 20)

                categoryPicker

                Button("Başla ▶︎") { onStart(GameConfig(category: category)) }
                    .font(Theme.font(.title2))
                    .buttonStyle(ChunkyButtonStyle(fill: Theme.pink, text: Theme.cream))

                HStack(spacing: 12) {
                    Button(action: { onStart(GameConfig(category: category, isTimed: true)) }) {
                        VStack(spacing: 2) {
                            Text("⏱️ Süreli")
                            Text("30 sn, hızlıya bonus")
                                .font(Theme.font(.caption, weight: .semibold))
                        }
                    }
                    Button(action: { onStart(.daily) }) {
                        VStack(spacing: 2) {
                            Text("📅 Günün")
                            Text(dailyPlayed ? "bugün oynadın ✓" : "5 soru, herkese aynı")
                                .font(Theme.font(.caption, weight: .semibold))
                        }
                    }
                    .disabled(dailyPlayed)
                }
                .buttonStyle(ChunkyButtonStyle())

                HStack(spacing: 12) {
                    Button("🏅 Liderlik", action: onLeaderboard)
                    Button("✍️ Bulmaca Ekle", action: onAddPuzzle)
                }
                .buttonStyle(ChunkyButtonStyle())
            }
            .padding(24)
        }
        .themedBackground()
        .onAppear { dailyPlayed = DailyPuzzle.playedToday }
    }

    /// Kategori seçici: yatay kaydırılabilir etiketler.
    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(SongCategory.allCases) { item in
                    Button { category = item } label: {
                        Text(item.title)
                            .font(Theme.font(.subheadline))
                            .foregroundStyle(category == item ? Theme.cream : Theme.ink)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .chunkyCard(fill: category == item ? Theme.ink : Theme.cream, corner: 18)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 2)
        }
    }
}

#Preview {
    HomeView(onStart: { _ in }, onLeaderboard: { }, onAddPuzzle: { })
}
