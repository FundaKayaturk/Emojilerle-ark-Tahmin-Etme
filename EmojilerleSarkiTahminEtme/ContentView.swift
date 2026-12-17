//
//  ContentView.swift
//  EmojilerleSarkiTahminEtme
//
//  Ekranlar arası geçişi yönetir: Ana ekran -> Oyun -> Sonuç.
//

import SwiftUI

/// Gidilebilecek ekranlar.
enum Route: Hashable {
    case game(UUID, GameConfig)        // Her yeni tur yeni bir kimlik alır
    case result(GameSummary)
    case leaderboard
    case addPuzzle
}

struct ContentView: View {
    @State private var path: [Route] = []

    var body: some View {
        NavigationStack(path: $path) {
            HomeView(
                onStart: startGame,
                onLeaderboard: { path.append(.leaderboard) },
                onAddPuzzle: { path.append(.addPuzzle) }
            )
            .navigationDestination(for: Route.self) { route in
                switch route {
                case let .game(_, config):
                    GameView(config: config) { summary in
                        path.append(.result(summary))
                    }
                case let .result(summary):
                    ResultView(
                        summary: summary,
                        onPlayAgain: { startGame(summary.config.isDaily ? GameConfig() : summary.config) },
                        onHome: { path.removeAll() }
                    )
                case .leaderboard:
                    LeaderboardView()
                case .addPuzzle:
                    AddPuzzleView()
                }
            }
        }
    }

    private func startGame(_ config: GameConfig) {
        path = [.game(UUID(), config)]
    }
}

#Preview {
    ContentView()
}
