//
//  Theme.swift
//  EmojilerleSarkiTahminEtme
//
//  Retro kaset teması: renkler, yazı tipi, kalın çerçeveli buton ve kart stilleri.
//

import SwiftUI

enum Theme {
    // MARK: Renkler
    static let background = Color(hex: 0x55B5B0)   // Turkuaz arka plan
    static let backgroundShadow = Color(hex: 0x3E8784)
    static let ink = Color(hex: 0x220E36)          // Koyu mor: çizgiler ve yazılar
    static let cream = Color(hex: 0xFFFBF2)        // Krem: kartlar, kutular
    static let yellow = Color(hex: 0xF7D355)       // Kaset gövdesi
    static let darkYellow = Color(hex: 0xE3B83C)
    static let pink = Color(hex: 0xD13A6D)         // Ana buton, kaset alt kısmı
    static let purple = Color(hex: 0x6B4E85)       // İlerleme çubuğu boşluğu
    static let green = Color(hex: 0x2E9E6A)
    static let accent = pink

    // MARK: Ölçüler
    static let border: CGFloat = 3
    static let corner: CGFloat = 16
    static let depth: CGFloat = 5                  // Alttaki koyu gölgenin kalınlığı

    // MARK: Yazı tipi (yuvarlak ve kalın)
    static func font(_ style: Font.TextStyle, weight: Font.Weight = .heavy) -> Font {
        .system(style, design: .rounded, weight: weight)
    }
}

extension Color {
    /// Renk kodu ile renk: Color(hex: 0xD13A6D)
    init(hex: UInt) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

// MARK: - Kalın çerçeveli buton

/// Basınca aşağı inen, altında koyu gölgesi olan buton.
struct ChunkyButtonStyle: ButtonStyle {
    var fill: Color = Theme.cream
    var text: Color = Theme.ink

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        let shape = RoundedRectangle(cornerRadius: Theme.corner)
        return configuration.label
            .font(Theme.font(.headline))
            .foregroundStyle(text)
            .multilineTextAlignment(.center)
            .padding(.vertical, 12)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity)
            .background(shape.fill(fill))
            .overlay(shape.stroke(Theme.ink, lineWidth: Theme.border))
            .offset(y: pressed ? Theme.depth : 0)
            .background(shape.fill(Theme.ink).offset(y: Theme.depth))
            .opacity(isEnabled ? 1 : 0.5)
            .animation(.easeOut(duration: 0.08), value: pressed)
    }
}

// MARK: - Kart ve yazı kutusu

extension View {
    /// Krem renkli, kalın çerçeveli, altında gölgesi olan kart.
    func chunkyCard(fill: Color = Theme.cream, corner: CGFloat = Theme.corner) -> some View {
        let shape = RoundedRectangle(cornerRadius: corner)
        return self
            .background(shape.fill(fill))
            .overlay(shape.stroke(Theme.ink, lineWidth: Theme.border))
            .background(shape.fill(Theme.ink).offset(y: Theme.depth))
    }

    /// Temaya uygun yazı kutusu görünümü.
    func chunkyField(isError: Bool = false) -> some View {
        let shape = RoundedRectangle(cornerRadius: Theme.corner)
        return self
            .font(Theme.font(.title3, weight: .bold))
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(shape.fill(Theme.cream))
            .overlay(shape.stroke(isError ? Theme.pink : Theme.ink, lineWidth: Theme.border))
    }

    /// Ekranın tamamına turkuaz arka plan.
    func themedBackground() -> some View {
        self
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.background.ignoresSafeArea())
            .tint(Theme.ink)
    }
}

// MARK: - Sallanma efekti

/// Yanlış cevapta kutuyu sağa sola sallar.
/// animatableData her arttığında bir sallanma oynar.
nonisolated struct Shake: GeometryEffect {
    var amount: CGFloat = 8
    var shakesPerUnit = 3
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(
            CGAffineTransform(translationX: amount * sin(animatableData * .pi * CGFloat(shakesPerUnit)), y: 0)
        )
    }
}
