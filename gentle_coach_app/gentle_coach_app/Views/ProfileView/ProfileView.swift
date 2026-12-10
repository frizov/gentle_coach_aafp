//
//  ProfileView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import SwiftUI

struct ProfileView: View {
    @Environment(UserStore.self) private var userStore
    @Environment(UserRepository.self) private var userRepository
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel: ProfileViewModel?
    @State private var showUpdateSheet = false

    private var rows: [String] {
        guard let profile = viewModel?.profile else { return [] }
        return [
            "Name :  \(profile.firstName)",
            "Surname : \(profile.lastName)",
            "Email : \(profile.email)",
            "Birth date : \(profile.birthDate.formatted(date: .abbreviated, time: .omitted))",
            "Sex : \(profile.sex)",
            "Height : \(profile.height) cm",
            "Weight : \(profile.weight) kg"
        ]
    }

    var body: some View {
        VStack(spacing: 24) {
            headerSection

            if let _ = viewModel?.profile {
                profileCard
                actionButtons
            } else if viewModel?.isLoading == true {
                ProgressView()
                    .tint(Color.accentSaffron)
                    .padding(28)
                    .glassEffect(.regular, in: .rect(cornerRadius: 22))
            } else if let errorMessage = viewModel?.errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(Color.primaryText)
                    .multilineTextAlignment(.center)
                    .padding(20)
                    .glassEffect(.regular, in: .rect(cornerRadius: 22))
            }
        }
        .padding(.horizontal, 40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .bhutaneseOcherBackground()
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "arrowshape.turn.up.left.fill")
                        .foregroundStyle(Color.primaryText)
                }
            }
        }
        .sheet(isPresented: $showUpdateSheet, onDismiss: {
            Task {
                await viewModel?.loadProfile()
            }
        }) {
            UpdateProfileView()
                .presentationDragIndicator(.visible)
        }
        .task {
            if viewModel == nil {
                viewModel = ProfileViewModel(
                    userRepository: userRepository,
                    userStore: userStore
                )
            }
            await viewModel?.loadProfile()
        }
        .preferredColorScheme(.dark)
    }

    private var headerSection: some View {
        VStack(spacing: 10) {
            Image(systemName: "person.crop.circle.badge.magnifyingglass")
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100)
                .symbolRenderingMode(.palette)
                .foregroundStyle(Color.accentSaffron, Color.accentSaffron)

            if let firstName = viewModel?.profile?.firstName {
                Text(firstName)
                    .font(.title2)
                    .tracking(1.5)
                    .foregroundStyle(Color.primaryText)
            }
        }
    }

    private var profileCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.offset) { index, value in
                HStack {
                    Text(value)
                        .font(.body)
                        .foregroundStyle(Color.primaryText)
                    Spacer()
                }
                .padding(.horizontal, 30)
                .padding(.vertical, 12)

                if index < rows.count - 1 {
                    Divider()
                        .overlay(Color.primaryText.opacity(0.15))
                        .padding(.horizontal, 28)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .glassEffect(.regular, in: .rect(cornerRadius: 22))
    }

    private var actionButtons: some View {
        HStack(spacing: 16) {
            Button("Update") {
                showUpdateSheet = true
            }
            .foregroundStyle(Color.primaryText)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .glassEffect(.regular.tint(.accentTerracotta), in: .capsule)

            Button("Sign out") {
                viewModel?.signOut()
            }
            .foregroundStyle(Color.primaryText)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .glassEffect(.regular.tint(.accentLavender), in: .capsule)
        }
        .frame(maxWidth: .infinity)
    }
}

