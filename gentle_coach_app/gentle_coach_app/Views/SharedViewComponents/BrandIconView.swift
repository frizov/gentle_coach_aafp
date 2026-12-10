//
//  BrandIconView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import SwiftUI

struct BrandIconView: View {
    var size: CGFloat = 72

    @State private var shineOffset: CGFloat = -1.4

    var body: some View {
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
            .frame(width: size, height: size * 0.9)
            .offset(y: shineOffset * size)
            .blendMode(.plusLighter)
            .mask {
                Image("fossilBrandIcon")
                    .resizable()
                    .scaledToFit()
            }
        }
        .frame(width: size, height: size)
        .task(id: size) {
            while !Task.isCancelled {
                shineOffset = -1.4
                withAnimation(.easeInOut(duration: 1.7)) {
                    shineOffset = 1.4
                }
                try? await Task.sleep(for: .seconds(3.5))
            }
        }
    }
}
