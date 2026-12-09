//
//  LoginView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 09/12/2026.
//

import SwiftUI

struct LoginView: View {
    @Environment(UserStore.self) private var userStore
    @Environment(UserRepository.self) private var userRepository

    @State private var viewModel: LoginViewModel?
    @State private var showRegister = false

    var body: some View {
        Form {
            if let viewModel {
                Section("Login") {
                    TextField("Email", text: Binding(
                        get: { viewModel.email },
                        set: { viewModel.email = $0 }
                    ))
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .autocorrectionDisabled()

                    SecureField("Password", text: Binding(
                        get: { viewModel.password },
                        set: { viewModel.password = $0 }
                    ))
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
                            await viewModel.login()
                        }
                    } label: {
                        if viewModel.isLoading {
                            ProgressView()
                        } else {
                            Text("Sign In")
                        }
                    }
                    .disabled(viewModel.isLoading || viewModel.email.isEmpty || viewModel.password.isEmpty)
                }
            }

            Section {
                Button("Create an account") {
                    showRegister = true
                }
            }
        }
        .task {
            if viewModel == nil {
                viewModel = LoginViewModel(
                    userRepository: userRepository,
                    userStore: userStore
                )
            }
        }
        .sheet(isPresented: $showRegister) {
            RegisterView(userRepository: userRepository, userStore: userStore)
        }
    }
}
