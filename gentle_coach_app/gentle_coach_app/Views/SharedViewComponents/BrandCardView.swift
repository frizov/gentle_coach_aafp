//
//  BrandCardView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import SwiftUI

struct BrandCardView: View {
    var iconSize: CGFloat = 72
    var showTitle: Bool = true
    var cornerRadius: CGFloat = 30

    @State private var shineOffset: CGFloat = -1.4

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Image("fossilBrandIcon")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(Color.accentSaffron)

                LinearGradient(
                    colors: [
                        .clear,
                        .white.opacity(0.65),
                        .white,
                        .white.opacity(0.65),
                        .clear
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(width: iconSize, height: iconSize * 0.9)
                .offset(y: shineOffset * iconSize)
                .blendMode(.plusLighter)
                .mask {
                    Image("fossilBrandIcon")
                        .resizable()
                        .scaledToFit()
                }
            }
            .frame(width: iconSize, height: iconSize)
            .task(id: iconSize) {
                while !Task.isCancelled {
                    shineOffset = -1.4
                    withAnimation(.easeInOut(duration: 1.7)) {
                        shineOffset = 1.4
                    }
                    try? await Task.sleep(for: .seconds(3.5))
                }
            }

            if showTitle {
                Text("GENTLE\nCOACH")
                    .font(.title3.weight(.medium))
                    .tracking(3)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.primaryText)
            }
        }
        .padding(.horizontal, 40)
        .padding(.vertical, 24)
        .glassEffect(.regular, in: .rect(cornerRadius: cornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(Color.accentSaffron.opacity(0.85), lineWidth: 1.2)
        }
    }
}

#Preview {
    BrandCardView()
        .padding()
        .bhutaneseOcherBackground()
        .preferredColorScheme(.dark)
}
