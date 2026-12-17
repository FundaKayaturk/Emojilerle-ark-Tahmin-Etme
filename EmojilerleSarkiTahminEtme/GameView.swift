//
//  GameView.swift
//  EmojilerleSarkiTahminEtme
//
//  Oyun ekranı (retro kaset teması). Mantık GameViewModel'de.
//

import SwiftUI

struct GameView: View {
    /// Tur bitince çağrılır.
    let onFinish: (GameSummary) -> Void

    @State private var game: GameViewModel

    init(config: GameConfig = GameConfig(), onFinish: @escaping (GameSummary) -> Void) {
        self.onFinish = onFinish
        _game = State(initialValue: GameViewModel(config: config))
    }
    @FocusState private var isFieldFocused: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                if let song = game.currentSong {
                    header
                    CassetteView(
                        clues: song.clues,
                        rows: song.rows,
                        progress: progress
                    )
                    .scaleEffect(game.isCorrect == true ? 1.03 : 1)
                    .animation(.spring(response: 0.3, dampingFraction: 0.4), value: game.isCorrect)

                    hintsView(for: song)
                    statusView(for: song)
                    answerArea
                } else {
                    Text("Şarkı bulunamadı 😕")
                        .font(Theme.font(.title3))
                }
            }
            .padding(20)
        }
        .scrollDismissesKeyboard(.interactively)
        .themedBackground()
        .sensoryFeedback(.success, trigger: game.correctCount)
        .sensoryFeedback(.error, trigger: game.wrongAttempts)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .onChange(of: game.isFinished) { _, finished in
            if finished {
                onFinish(game.summary)
            }
        }
        .task(id: game.currentIndex) {
            guard game.config.isTimed else { return }
            while !Task.isCancelled && !game.isQuestionDone {
                try? await Task.sleep(for: .seconds(1))
                if Task.isCancelled { break }
                game.tick()
            }
        }
    }

    private var progress: Double {
        guard !game.roundSongs.isEmpty else { return 0 }
        let done = game.currentIndex + (game.isQuestionDone ? 1 : 0)
        return Double(done) / Double(game.roundSongs.count)
    }

    // MARK: - Üst bilgi

    private var header: some View {
        HStack(spacing: 8) {
            pill("🎵 \(game.currentIndex + 1)/\(game.roundSongs.count)")
            Spacer()
            if game.config.isTimed {
                pill("⏱️ \(game.timeLeft)")
                    .foregroundStyle(game.timeLeft <= 5 ? Theme.pink : Theme.ink)
            }
            pill("⭐️ \(game.score)")
            if let song = game.currentSong {
                ShareLink(item: challengeText(for: song)) {
                    Text("📤")
                        .font(Theme.font(.headline))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .chunkyCard(corner: 20)
                }
            }
        }
    }

    /// Arkadaşa meydan okuma mesajı: sadece emojiler, cevap yok.
    private func challengeText(for song: Song) -> String {
        let lines = song.rows?.map { $0.joined(separator: "  ") } ?? [song.emojiText]
        return "🎵 Bu hangi şarkı? Bil bakalım!\n\n" + lines.joined(separator: "\n") + "\n\n📼 Emojilerle Şarkı"
    }

    private func pill(_ text: String) -> some View {
        Text(text)
            .font(Theme.font(.headline))
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .chunkyCard(corner: 20)
    }

    // MARK: - İpuçları

    @ViewBuilder
    private func hintsView(for song: Song) -> some View {
        if game.hintsUsed > 0 {
            VStack(alignment: .leading, spacing: 8) {
                Text("🎤 Sanatçı: \(song.artist)")
                if game.hintsUsed >= 2 {
                    Text("🔤 \(game.titlePattern)")
                        .font(.system(.body, design: .monospaced, weight: .bold))
                }
                if game.hintsUsed >= 3, !game.isQuestionDone {
                    Text("🎯 Şıklardan birini seç:")
                    ForEach(game.choices, id: \.self) { title in
                        Button(title) { game.choose(title) }
                            .buttonStyle(ChunkyButtonStyle())
                    }
                }
            }
            .font(Theme.font(.body, weight: .bold))
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .chunkyCard(fill: Theme.yellow)
        }
    }

    // MARK: - Durum mesajı

    @ViewBuilder
    private func statusView(for song: Song) -> some View {
        if game.isCorrect == true {
            VStack(spacing: 4) {
                Text("Doğru! +\(game.lastPoints) 🎉")
                    .font(Theme.font(.title2))
                    .foregroundStyle(Theme.cream)
                Text("\(song.title) – \(song.artist)")
                    .font(Theme.font(.headline, weight: .bold))
                    .foregroundStyle(Theme.ink)
            }
            .transition(.scale.combined(with: .opacity))
        } else if game.didPass {
            VStack(spacing: 4) {
                Text("Pas geçtin, cevap:")
                    .font(Theme.font(.headline, weight: .bold))
                Text("\(song.title) – \(song.artist)")
                    .font(Theme.font(.title3))
            }
            .foregroundStyle(Theme.ink)
        } else if game.isCorrect == false {
            Text("Olmadı, tekrar dene 🙂")
                .font(Theme.font(.headline))
                .foregroundStyle(Theme.cream)
        } else {
            Text("Emojiler nakarattan bir satır. Şarkının adı ne?")
                .font(Theme.font(.headline))
                .foregroundStyle(Theme.ink)
        }
    }

    // MARK: - Cevap ve butonlar

    @ViewBuilder
    private var answerArea: some View {
        if game.isQuestionDone {
            Button("Sonraki ▶︎", action: game.nextQuestion)
                .buttonStyle(ChunkyButtonStyle(fill: Theme.pink, text: Theme.cream))
        } else {
            HStack(spacing: 12) {
                TextField("Şarkının adı", text: $game.answer)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .focused($isFieldFocused)
                    .onSubmit { game.submitAnswer() }
                    .chunkyField(isError: game.isCorrect == false)
                    .modifier(Shake(animatableData: CGFloat(game.wrongAttempts)))
                    .animation(.default, value: game.wrongAttempts)

                Button("Tahmin et", action: game.submitAnswer)
                    .buttonStyle(ChunkyButtonStyle(fill: Theme.pink, text: Theme.cream))
                    .frame(width: 120)
                    .disabled(game.answer.trimmingCharacters(in: .whitespaces).isEmpty)
            }

            HStack(spacing: 12) {
                Button(action: game.takeHint) {
                    VStack(spacing: 2) {
                        Text("💡 İpucu")
                        Text(hintCostText)
                            .font(Theme.font(.subheadline, weight: .semibold))
                    }
                }
                .disabled(!game.canTakeHint)

                Button(action: game.pass) {
                    VStack(spacing: 2) {
                        Text("Pas geç")
                        Text("0 puan")
                            .font(Theme.font(.subheadline, weight: .semibold))
                    }
                }
            }
            .buttonStyle(ChunkyButtonStyle())
        }
    }

    /// Bir sonraki ipucunun bedeli: "−30 puan"
    private var hintCostText: String {
        guard let cost = game.nextHintCost else { return "ipucu kalmadı" }
        if game.score < cost { return "puan yetmiyor" }
        return "−\(cost) puan"
    }
}

#Preview {
    NavigationStack {
        GameView { _ in }
    }
}
