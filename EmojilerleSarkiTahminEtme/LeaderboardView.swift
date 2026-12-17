//
//  LeaderboardView.swift
//  EmojilerleSarkiTahminEtme
//
//  Liderlik tablosu ekranı: bu telefondaki en iyi 10 skor.
//

import SwiftUI

struct LeaderboardView: View {
    @State private var entries: [ScoreEntry] = []

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                Text("🏅 Liderlik Tablosu")
                    .font(Theme.font(.largeTitle, weight: .black))
                    .foregroundStyle(Theme.ink)
                    .padding(.bottom, 8)

                if entries.isEmpty {
                    VStack(spacing: 8) {
                        Text("📼").font(.system(size: 56))
                        Text("Henüz skor yok")
                            .font(Theme.font(.title3))
                        Text("Bir tur oyna, adını tabloya yazdır!")
                            .font(Theme.font(.subheadline, weight: .bold))
                    }
                    .foregroundStyle(Theme.ink)
                    .padding(24)
                    .frame(maxWidth: .infinity)
                    .chunkyCard()
                } else {
                    ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                        HStack(spacing: 12) {
                            Text(medal(for: index))
                                .font(Theme.font(.title3))
                                .frame(width: 36)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(entry.name)
                                    .font(Theme.font(.headline))
                                Text(entry.date, format: .dateTime.day().month().year())
                                    .font(Theme.font(.caption, weight: .semibold))
                                    .opacity(0.7)
                            }
                            Spacer()
                            Text("\(entry.score)")
                                .font(Theme.font(.title2))
                        }
                        .foregroundStyle(Theme.ink)
                        .padding(14)
                        .chunkyCard(fill: index == 0 ? Theme.yellow : Theme.cream)
                    }
                }
            }
            .padding(20)
        }
        .themedBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .onAppear { entries = Leaderboard.load() }
    }

    private func medal(for index: Int) -> String {
        switch index {
        case 0: "🥇"
        case 1: "🥈"
        case 2: "🥉"
        default: "\(index + 1)."
        }
    }
}

#Preview {
    NavigationStack {
        LeaderboardView()
    }
}
