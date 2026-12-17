//
//  ClueView.swift
//  EmojilerleSarkiTahminEtme
//
//  Tek bir emoji ipucunu çizer. İki özel yazım var:
//   "🍀/❌"       -> ❌ işareti 🍀'nin ÜSTÜNE biner (üst üste emoji)
//   "☁️(⛓️)"     -> ⛓️ ortada büyük, ☁️ etrafında küçük küçük (çevreleme)
//  Diğer her şey olduğu gibi yan yana yazılır.
//

import SwiftUI

struct ClueView: View {
    let text: String
    let size: CGFloat

    var body: some View {
        if let o = overlayParts {
            ZStack {
                Text(o.0)
                Text(o.1)
                    .font(.system(size: size * 1.1))
                    .opacity(0.9)
            }
            .font(.system(size: size))
        } else if let r = surroundParts {
            ZStack {
                ForEach(0..<6, id: \.self) { i in
                    Text(r.0)
                        .font(.system(size: size * 0.45))
                        .offset(x: cos(Double(i) * .pi / 3) * size * 0.85,
                                y: sin(Double(i) * .pi / 3) * size * 0.7)
                }
                Text(r.1).font(.system(size: size))
            }
            .frame(width: size * 2.2, height: size * 1.8)
        } else {
            Text(text)
                .font(.system(size: size))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
        }
    }

    /// "A/B" -> (A, B)
    private var overlayParts: (String, String)? {
        let parts = text.split(separator: "/", maxSplits: 1).map(String.init)
        return parts.count == 2 ? (parts[0], parts[1]) : nil
    }

    /// "A(B)" -> (A, B)
    private var surroundParts: (String, String)? {
        guard text.hasSuffix(")"), let open = text.firstIndex(of: "(") else { return nil }
        let around = String(text[..<open])
        let center = String(text[text.index(after: open)..<text.index(before: text.endIndex)])
        return around.isEmpty || center.isEmpty ? nil : (around, center)
    }
}

#Preview {
    HStack(spacing: 20) {
        ClueView(text: "🍀/❌", size: 56)
        ClueView(text: "☁️(⛓️)", size: 56)
        ClueView(text: "😭", size: 56)
    }
}
