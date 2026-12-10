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
        .preferredColorScheme(.dark)
    }
}

#Preview {
    RootView()
}
