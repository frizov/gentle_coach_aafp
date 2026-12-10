//
//  PlanView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import SwiftUI

struct PlanView: View {
    @Environment(UserStore.self) private var userStore

    var body: some View {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    TabHeaderView(title: "Plan")

                    // Tab content goes here...
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
            .coachTopBanner()
            .bhutaneseOcherBackground()
            .toolbar(.hidden, for: .navigationBar)
    }
}
