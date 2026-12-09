//
//  RegisterView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 09/12/2026.
//

import SwiftUI

struct RegisterView: View {
    @State private var viewModel: RegisterViewModel
    @Environment(\.dismiss) private var dismiss

    init(userRepository: UserRepository, userStore: UserStore) {
        _viewModel = State(
            initialValue: RegisterViewModel(
                userRepository: userRepository,
                userStore: userStore
            )
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Account") {
                    TextField("First Name", text: $viewModel.firstName)
                    TextField("Last Name", text: $viewModel.lastName)
                    TextField("Email", text: $viewModel.email)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled()
                    SecureField("Password (min 5 chars)", text: $viewModel.password)
                }

                Section("Profile") {
                    DatePicker("Birth Date", selection: $viewModel.birthDate, displayedComponents: .date)
                    Picker("Sex", selection: $viewModel.sex) {
                        Text("M").tag("M")
                        Text("F").tag("F")
                    }
                    Stepper("Height: \(viewModel.height) cm", value: $viewModel.height, in: 50...300)
                    Stepper("Weight: \(viewModel.weight) kg", value: $viewModel.weight, in: 20...500)
                }

                if let errorMessage = viewModel.errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                            .font(.footnote)
                    }
                }

                Section {
                    Button {
                        Task {
                            await viewModel.registerAndLogin()
                        }
                    } label: {
                        if viewModel.isLoading {
                            ProgressView()
                        } else {
                            Text("Create Account")
                        }
                    }
                    .disabled(!viewModel.canSubmit)
                }
            }
            .navigationTitle("Register")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}
