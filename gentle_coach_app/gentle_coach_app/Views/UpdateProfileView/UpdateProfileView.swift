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

    @State private var viewModel: UpdateProfileViewModel?

    var body: some View {
        Form {
            if let viewModel {
                if viewModel.isLoading {
                    Section {
                        HStack {
                            Spacer()
                            ProgressView("Loading profile...")
                            Spacer()
                        }
                    }
                } else {
                    Section("Account") {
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

                    Section("Profile") {
                        if let birthDate = viewModel.birthDate {
                            LabeledContent("Birth Date") {
                                Text(birthDate, style: .date)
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
                }

                if let errorMessage = viewModel.errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                            .font(.footnote)
                    }
                }

                if viewModel.didSave {
                    Section {
                        Text("Profile updated.")
                            .foregroundStyle(.green)
                            .font(.footnote)
                    }
                }

                Section {
                    Button {
                        Task {
                            await viewModel.saveProfile()
                        }
                    } label: {
                        if viewModel.isSaving {
                            ProgressView()
                        } else {
                            Text("Save Changes")
                        }
                    }
                    .disabled(!viewModel.canSave)
                }
            }
        }
        .navigationTitle("Edit Profile")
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
    }
}
