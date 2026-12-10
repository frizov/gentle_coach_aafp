//
//  UpdateProfileView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 09/12/2026.
//

import SwiftUI

struct UpdateProfileView: View {
    @Environment(UserStore.self) private var userStore
    @Environment(UserRepository.self) private var userRepository
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel: UpdateProfileViewModel?

    var body: some View {
        Form {
            if let viewModel {
                if viewModel.isLoading {
                    Section {
                        HStack {
                            Spacer()
                            ProgressView("Loading profile...")
                                .tint(Color.accentSaffron)
                            Spacer()
                        }
                    }
                    .listRowBackground(Color.clear)
                } else {
                    headerSection.backgroundStyle(.clear)
                    Section("Type to update profile fields : ") {
                        TextField("First Name", text: Binding(
                            get: { viewModel.firstName },
                            set: { viewModel.firstName = $0 }
                        ))
                        TextField("Last Name", text: Binding(
                            get: { viewModel.lastName },
                            set: { viewModel.lastName = $0 }
                        ))
                        TextField("Email", text: Binding(
                            get: { viewModel.email },
                            set: { viewModel.email = $0 }
                        ))
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled()
                        SecureField("New Password (leave blank to keep)", text: Binding(
                            get: { viewModel.password },
                            set: { viewModel.password = $0 }
                        ))
                    }
                    .listRowBackground(Color.clear)

                    Section("Profile") {
                        if let birthDate = viewModel.birthDate {
                            LabeledContent("Birth Date") {
                                Text(birthDate.formatted(date: .abbreviated, time: .omitted))
                            }
                        }

                        Picker("Sex", selection: Binding(
                            get: { viewModel.sex },
                            set: { viewModel.sex = $0 }
                        )) {
                            Text("M").tag("M")
                            Text("F").tag("F")
                        }

                        Stepper("Height: \(viewModel.height) cm", value: Binding(
                            get: { viewModel.height },
                            set: { viewModel.height = $0 }
                        ), in: 50...300)

                        Stepper("Weight: \(viewModel.weight) kg", value: Binding(
                            get: { viewModel.weight },
                            set: { viewModel.weight = $0 }
                        ), in: 20...500)
                    }
                    .listRowBackground(Color.clear)
                }

                if let errorMessage = viewModel.errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(Color.accentTerracotta)
                            .font(.footnote)
                    }
                    .listRowBackground(Color.clear)
                }

                Section {
                    HStack(spacing: 16) {
                        Spacer()

                        Button("Cancel") {
                            dismiss()
                        }
                        .foregroundStyle(Color.primaryText)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .glassEffect(.regular.tint(.accentLavender), in: .capsule)

                        Button("Save") {
                            Task {
                                await viewModel.saveProfile()
                            }
                        }
                        .foregroundStyle(Color.primaryText)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .glassEffect(.regular.tint(.accentTerracotta), in: .capsule)
                        .disabled(!viewModel.canSave || viewModel.isSaving)

                        Spacer()
                    }
                    .frame(maxWidth: .infinity)
                }
                .listRowBackground(Color.clear)
            }
        }
        .foregroundStyle(Color.primaryText)
        .scrollContentBackground(.hidden)
//        .glassEffect(.regular, in: .rect(cornerRadius: 24))
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .bhutaneseOcherBackground()
        .preferredColorScheme(.dark)
        .task {
            if viewModel == nil {
                let vm = UpdateProfileViewModel(
                    userRepository: userRepository,
                    userStore: userStore
                )
                viewModel = vm
                await vm.loadProfile()
            }
        }
        .onChange(of: viewModel?.didSave) { _, didSave in
            if didSave == true {
                dismiss()
            }
        }
    }
    
    private var headerSection: some View {
        HStack(spacing: 10) {
            Image(systemName: "person.crop.circle.badge.magnifyingglass")
                .resizable()
                .scaledToFit()
                .frame(width: 45, height: 45)
                .symbolRenderingMode(.palette)
                .foregroundStyle(Color.accentSaffron, Color.accentSaffron)

            if let firstName = viewModel?.firstName {
                Text(firstName)
                    .font(.title2)
                    .tracking(1.5)
                    .foregroundStyle(Color.primaryText)
            }
        }
        .frame(maxWidth: .infinity)
        .listRowBackground(Color.clear)
    }
}


