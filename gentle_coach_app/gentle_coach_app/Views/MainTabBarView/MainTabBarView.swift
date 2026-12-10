//
//  MainTabBarView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 09/12/2026.
//

import SwiftUI

struct MainTabView: View {
    @State private var showSplash = true
    @State private var brandAppeared = false

    var body: some View {
        ZStack {
            if showSplash {
                splashView
                    .transition(.opacity)
            } else {
                tabBarContent
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.45), value: showSplash)
        .task {
            withAnimation(.easeOut(duration: 0.65)) {
                brandAppeared = true
            }
            try? await Task.sleep(for: .seconds(2.4))
            showSplash = false
        }
    }

    private var splashView: some View {
        ZStack {
            Color.clear
                .bhutaneseOcherBackground()

            BrandCardView()
                .opacity(brandAppeared ? 1 : 0)
                .scaleEffect(brandAppeared ? 1 : 0.96)
        }
    }

    private var tabBarContent: some View {
        TabView {
            Tab("Pulse", systemImage: "trapezoid.and.line.horizontal") {
                NavigationStack {
                    PulseView()
                }
            }

            Tab("Eat", systemImage: "fork.knife") {
                NavigationStack {
                    EatView()
                }
            }

            Tab("Move", systemImage: "shoe.running.and.shadow.fill") {
                NavigationStack {
                    MoveView()
                }
            }

            Tab("Plan", systemImage: "pencil.and.scribble") {
                NavigationStack {
                    PlanView()
                }
            }
        }
        .tint(Color.accentSaffron)
    }
}

#Preview {
    MainTabView()
        .environment(UserStore())
        .preferredColorScheme(.dark)
}
