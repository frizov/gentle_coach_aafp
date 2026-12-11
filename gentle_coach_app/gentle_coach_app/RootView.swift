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
    @State private var planRepository = PlanRepository()
    @State private var planViewModel = PlanViewModel()
    @State private var notificationRepository = NotificationRepository()
    @State private var notificationManager = NotificationManager()
    @State private var pulseViewModel = PulseViewModel()
    
    var body: some View {
        Group {
            if userStore.token == nil {
                AuthFlowView()
            } else {
                MainTabView()
            }
        }
        .preferredColorScheme(.dark)
        .environment(userStore)
        .environment(userRepository)
        .environment(physicalActivityRepository)
        .environment(moveViewModel)
        .environment(nutritionRepository)
        .environment(eatViewModel)
        .environment(planRepository)
        .environment(planViewModel)
        .environment(notificationRepository)
        .environment(notificationManager)
        .environment(pulseViewModel)
        .onChange(of: userStore.token) { _, newToken in
            if newToken == nil {
                moveViewModel.clearSessionData()
                eatViewModel.clearSessionData()
                planViewModel.clearSessionData()
                notificationManager.clearSessionData()
                pulseViewModel.clearSessionData()
            }
        }
    }
}

#Preview {
    RootView()
}
