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
    @State private var nutritionRepository = NutritionRepository()
    @State private var eatViewModel = EatViewModel()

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
        .environment(nutritionRepository)
        .environment(eatViewModel)
        .preferredColorScheme(.dark)
        .onChange(of: userStore.token) { _, newToken in
            if newToken == nil {
                moveViewModel.clearSessionData()
                eatViewModel.clearSessionData()
            }
        }
    }
}

#Preview {
    RootView()
}
