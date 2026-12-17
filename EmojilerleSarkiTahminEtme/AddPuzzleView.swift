//
//  AddPuzzleView.swift
//  EmojilerleSarkiTahminEtme
//
//  "Bulmaca Ekle" ekranı: şarkı adı, sanatçı ve emojileri yaz, kaydet.
//

import SwiftUI

struct AddPuzzleView: View {
    @State private var title = ""
    @State private var artist = ""
    @State private var emojis = ""
    @State private var puzzles: [Song] = []
    @State private var savedMessage = false
    @State private var helperWord = ""

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        !emojis.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("✍️ Bulmaca Ekle")
                    .font(Theme.font(.largeTitle, weight: .black))
                    .foregroundStyle(Theme.ink)

                if !emojis.isEmpty {
                    CassetteView(
                        clues: emojis.split(separator: " ").map { Clue(emoji: String($0)) },
                        progress: 0.5
                    )
                }

                helperView

                VStack(alignment: .leading, spacing: 6) {
                    label("Emojiler")
                    TextField("👀 💵 🙌🔥 ...", text: $emojis)
                        .chunkyField()
                    Text("Boşluk = ayrı emoji. 🍀/❌ = üst üste. ☁️(⛓️) = ortada ⛓️, etrafında ☁️.")
                        .font(Theme.font(.caption, weight: .semibold))
                        .foregroundStyle(Theme.ink.opacity(0.8))
                }
                VStack(alignment: .leading, spacing: 6) {
                    label("Şarkının adı (doğru cevap)")
                    TextField("Küsme Aşka", text: $title).chunkyField()
                }
                VStack(alignment: .leading, spacing: 6) {
                    label("Sanatçı")
                    TextField("Oğuzhan Koç", text: $artist).chunkyField()
                }

                Button("Kaydet", action: save)
                    .buttonStyle(ChunkyButtonStyle(fill: Theme.pink, text: Theme.cream))
                    .disabled(!canSave)

                if savedMessage {
                    Text("Eklendi! Bir sonraki turda karşına çıkabilir 🎉")
                        .font(Theme.font(.headline))
                        .foregroundStyle(Theme.ink)
                }

                if !puzzles.isEmpty {
                    label("Eklediğin bulmacalar (\(puzzles.count))")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 8)
                    ForEach(puzzles) { song in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(song.emojiText).font(.title3)
                                Text("\(song.title) – \(song.artist)")
                                    .font(Theme.font(.subheadline, weight: .bold))
                            }
                            Spacer()
                            Button("Sil") {
                                CustomPuzzles.delete(id: song.id)
                                puzzles = CustomPuzzles.load()
                            }
                            .font(Theme.font(.subheadline))
                            .foregroundStyle(Theme.pink)
                        }
                        .foregroundStyle(Theme.ink)
                        .padding(12)
                        .chunkyCard()
                    }
                }
            }
            .padding(20)
        }
        .scrollDismissesKeyboard(.interactively)
        .themedBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .onAppear { puzzles = CustomPuzzles.load() }
    }

    // MARK: - Emoji yardımcısı

    private var helperView: some View {
        VStack(alignment: .leading, spacing: 8) {
            label("💡 Emoji yardımcısı")
            TextField("Bir kelime yaz: esir, şans, ay...", text: $helperWord)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .chunkyField()
            let options = EmojiSuggestions.suggestions(for: helperWord)
            if !helperWord.isEmpty {
                if options.isEmpty {
                    Text("Öneri yok. Emoji klavyesinde aramayı dene.")
                        .font(Theme.font(.caption, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(options, id: \.self) { emoji in
                                Button {
                                    emojis += (emojis.isEmpty || emojis.hasSuffix(" ") ? "" : " ") + emoji
                                    helperWord = ""
                                } label: {
                                    Text(emoji).font(.system(size: 32))
                                        .padding(6)
                                        .chunkyCard(corner: 12)
                                }
                            }
                        }
                        .padding(.vertical, 6)
                    }
                    Text("Dokununca emoji listesine eklenir.")
                        .font(Theme.font(.caption, weight: .semibold))
                        .foregroundStyle(Theme.ink.opacity(0.8))
                }
            }
        }
        .padding(14)
        .chunkyCard(fill: Theme.yellow)
    }

    private func label(_ text: String) -> some View {
        Text(text)
            .font(Theme.font(.headline))
            .foregroundStyle(Theme.ink)
    }

    private func save() {
        CustomPuzzles.add(
            title: title.trimmingCharacters(in: .whitespaces),
            artist: artist.trimmingCharacters(in: .whitespaces).isEmpty ? "Bilinmiyor" : artist.trimmingCharacters(in: .whitespaces),
            emojiText: emojis
        )
        title = ""; artist = ""; emojis = ""
        puzzles = CustomPuzzles.load()
        savedMessage = true
    }
}

#Preview {
    NavigationStack { AddPuzzleView() }
}
