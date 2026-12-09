//
//  PusleView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 09/12/2026.
//

import SwiftUI

struct PulseView: View {
    @Environment(UserStore.self) private var userStore

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Pulse")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                NavigationLink {
                    UpdateProfileView()
                } label: {
                    Label("Edit Profile", systemImage: "person.crop.circle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal)

                Button(role: .destructive) {
                    userStore.deleteToken()
                } label: {
                    Text("Sign Out")
                }
                .padding(.top, 8)
            }
            .navigationTitle("Pulse")
        }
    }
}
