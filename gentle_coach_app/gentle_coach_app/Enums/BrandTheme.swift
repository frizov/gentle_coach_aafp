//
//  BrandTheme.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 09/12/2026.
//

import SwiftUI

enum BrandTheme {
    /// "Bhutanese Ocher" background from Figma
    static var bhutaneseOcher: some View {
        GeometryReader { proxy in
            ZStack {
                // Base Linear layer (100% opacity)
                LinearGradient(
                    stops: [
                        .init(color: .backgroundGradientDark, location: 0.0),
                        .init(color: .backgroundGradientLight, location: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                
                RadialGradient(
                    stops: [
                        .init(color: .backgroundGradientGlow, location: 0.0),
                        .init(color: .backgroundGradientGlow.opacity(0), location: 1.0)
                    ],
                    center: UnitPoint(x: 0.5, y: 0.06),
                    startRadius: 0,
                    endRadius: max(proxy.size.width, proxy.size.height) * 0.45
                )
                .opacity(0.45)
            }
        }
        .ignoresSafeArea()
    }
}

extension View {
    func bhutaneseOcherBackground() -> some View {
        background(BrandTheme.bhutaneseOcher)
    }
}

/*
 Use as view modifier :
 
 VStack {
     BrandLogoCard(size: 230)
 }
 .frame(maxWidth: .infinity, maxHeight: .infinity)
 .bhutaneseOcherBackground()
 
 Use directly in Zstack :
 
 ZStack {
     BrandTheme.bhutaneseOcher

     BrandLogoCard(size: 230)
 }
 */
