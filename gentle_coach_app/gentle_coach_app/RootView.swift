//
//  RootView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 09/12/2026.
//

import SwiftUI

struct RootView: View {
    @State private var userStore = UserStore()
    @State private var userRepository = UserRepository()
    @State private var physicalActivityRepository = PhysicalActivityRepository()
    @State private var moveViewModel = MoveViewModel()

    var body: some View {
        Group {
            if userStore.token == nil {
                AuthFlowView()
            } else {
                MainTabView()
            }
        }
        .environment(userStore)
        .environment(userRepository)
        .environment(physicalActivityRepository)
        .environment(moveViewModel)
        .preferredColorScheme(.dark)
        .onChange(of: userStore.token) { _, newToken in
            if newToken == nil {
                moveViewModel.clearSessionData()
            }
        }
    }
}

#Preview {
    RootView()
}
