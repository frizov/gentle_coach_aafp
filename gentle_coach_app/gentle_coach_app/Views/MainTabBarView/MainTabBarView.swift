//
//  MainTabBarView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 09/12/2026.
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("Pulse", systemImage: "trapezoid.and.line.horizontal") {
                NavigationStack {
                    PulseView()
                }
            }

            Tab("Eat", systemImage: "fork.knife") {
                NavigationStack {
                    Text("Eat")
                        .navigationTitle("Eat")
                }
            }

            Tab("Move", systemImage: "shoe.running.and.shadow.fill") {
                NavigationStack {
                    Text("Move")
                        .navigationTitle("Move")
                }
            }

            Tab("Plan", systemImage: "pencil.and.scribble") {
                NavigationStack {
                    Text("Plan")
                        .navigationTitle("Plan")
                }
            }
        }
    }
}
