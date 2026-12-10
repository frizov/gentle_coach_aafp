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

    var body: some View {
        VStack(spacing: 12) {
            BrandIconView(size: iconSize)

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
