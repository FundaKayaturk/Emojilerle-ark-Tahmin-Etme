//
//  CassetteView.swift
//  EmojilerleSarkiTahminEtme
//
//  Oyunun kalbi: emojileri bir müzik kasetinin etiketinde gösterir.
//

import SwiftUI

struct CassetteView: View {
    let clues: [Clue]
    var rows: [[String]]? = nil  // Verilirse bu satır düzeni kullanılır
    let progress: Double        // 0...1, turun ne kadarı bitti
    var isSpinning = true

    var body: some View {
        VStack(spacing: 0) {
            label
            tapeWindow
            Trapezoid()
                .fill(Theme.darkYellow)
                .overlay(Trapezoid().stroke(Theme.ink, lineWidth: Theme.border))
                .frame(height: 22)
                .padding(.horizontal, 48)
                .padding(.top, 10)
        }
        .padding(.horizontal, 14)
        .padding(.top, 14)
        .background(RoundedRectangle(cornerRadius: 26).fill(Theme.yellow))
        .clipShape(RoundedRectangle(cornerRadius: 26))
        .overlay(RoundedRectangle(cornerRadius: 26).stroke(Theme.ink, lineWidth: 4))
        .overlay(alignment: .topLeading) { screw.padding(8) }
        .overlay(alignment: .topTrailing) { screw.padding(8) }
        .background(RoundedRectangle(cornerRadius: 26).fill(Theme.backgroundShadow).offset(y: 8))
    }

    // MARK: Etiket: sadece emojiler

    private var label: some View {
        let layout: [[String]] = rows ?? stride(from: 0, to: clues.count, by: perRow).map {
            clues[$0..<min($0 + perRow, clues.count)].map(\.emoji)
        }
        return VStack(spacing: 14) {
            ForEach(Array(layout.enumerated()), id: \.offset) { _, row in
                HStack(spacing: 22) {
                    ForEach(Array(row.enumerated()), id: \.offset) { _, group in
                        ClueView(text: group, size: emojiSize)
                    }
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 22)
        .frame(maxWidth: .infinity, minHeight: 130)
        .background(Theme.cream)
        .clipShape(UnevenRoundedRectangle(topLeadingRadius: 14, topTrailingRadius: 14))
        .overlay(
            UnevenRoundedRectangle(topLeadingRadius: 14, topTrailingRadius: 14)
                .stroke(Theme.ink, lineWidth: Theme.border)
        )
    }

    /// Bir satırda en fazla kaç emoji.
    private var perRow: Int { clues.count <= 4 ? 4 : (clues.count <= 8 ? 4 : 5) }

    private var emojiSize: CGFloat {
        clues.count <= 3 ? 56 : 44
    }

    // MARK: Pembe bölüm: makaralar ve ilerleme

    private var tapeWindow: some View {
        HStack(spacing: 12) {
            ReelView(isSpinning: isSpinning)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.purple)
                    Capsule()
                        .fill(Theme.yellow)
                        .frame(width: max(12, geo.size.width * progress))
                        .animation(.easeInOut, value: progress)
                }
            }
            .frame(height: 14)
            ReelView(isSpinning: isSpinning)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Capsule().fill(Theme.ink))
        .padding(.horizontal, 28)
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity)
        .background(Theme.pink)
        .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 14, bottomTrailingRadius: 14))
        .overlay(
            UnevenRoundedRectangle(bottomLeadingRadius: 14, bottomTrailingRadius: 14)
                .stroke(Theme.ink, lineWidth: Theme.border)
        )
    }

    private var screw: some View {
        Circle().fill(Theme.ink).frame(width: 9, height: 9)
    }
}

// MARK: - Makara

/// Kasetin dönen makarası.
struct ReelView: View {
    var isSpinning = true
    @State private var angle: Double = 0

    var body: some View {
        ZStack {
            Circle().fill(Theme.cream)
            ForEach(0..<6, id: \.self) { i in
                Capsule()
                    .fill(Theme.ink)
                    .frame(width: 4, height: 9)
                    .offset(y: -12)
                    .rotationEffect(.degrees(Double(i) * 60))
            }
            Circle().fill(Theme.ink).frame(width: 16, height: 16)
        }
        .frame(width: 40, height: 40)
        .rotationEffect(.degrees(angle))
        .onAppear {
            guard isSpinning else { return }
            withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
                angle = 360
            }
        }
    }
}

// MARK: - Kasetin alt çıkıntısı

nonisolated struct Trapezoid: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + 18, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - 18, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

#Preview {
    CassetteView(
        clues: [Clue(emoji: "🍅", word: "domates"), Clue(emoji: "🌶️", word: "biber"), Clue(emoji: "🍆", word: "patlıcan")],
        progress: 0.3
    )
    .padding()
    .themedBackground()
}
