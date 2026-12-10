//
//  AuthFlowView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import SwiftUI

struct AuthFlowView: View {
    @Environment(UserStore.self) private var userStore
    @Environment(UserRepository.self) private var userRepository

    @State private var stage: AuthStage = .intro
    @State private var loginViewModel: LoginViewModel?
    @State private var registerViewModel: RegisterViewModel?

    private enum AuthStage: Equatable {
        case intro
        case login
        case register
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: stage == .register ? 18 : 24) {
                if stage != .intro {
                    Spacer(minLength: stage == .register ? 4 : 28)
                }

                BrandCardView()
                    .scaleEffect(stage == .intro ? 1.0 : (stage == .register ? 0.78 : 0.88))
                    .onTapGesture {
                        guard stage == .intro else { return }
                        withAnimation(.spring(response: 0.55, dampingFraction: 0.82)) {
                            stage = .login
                        }
                    }

                if stage == .login, let loginViewModel {
                    loginSection(viewModel: loginViewModel)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                } else if stage == .register, let registerViewModel {
                    registerSection(viewModel: registerViewModel)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                if stage != .intro {
                    Spacer(minLength: 20)
                }
            }
            .padding(.horizontal, 36)
            .frame(maxWidth: .infinity, minHeight: 720)
        }
        .scrollDismissesKeyboard(.interactively)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .bhutaneseOcherBackground()
        .preferredColorScheme(.dark)
        .task {
            if loginViewModel == nil {
                loginViewModel = LoginViewModel(
                    userRepository: userRepository,
                    userStore: userStore
                )
            }

            if registerViewModel == nil {
                registerViewModel = RegisterViewModel(
                    userRepository: userRepository,
                    userStore: userStore
                )
            }

            if stage == .intro {
                try? await Task.sleep(for: .seconds(1.5))
                guard !Task.isCancelled, stage == .intro else { return }
                withAnimation(.spring(response: 0.55, dampingFraction: 0.82)) {
                    stage = .login
                }
            }
        }
    }

    private func loginSection(viewModel: LoginViewModel) -> some View {
        let canLogin = !viewModel.isLoading && !viewModel.email.isEmpty && !viewModel.password.isEmpty

        return VStack(spacing: 14) {
            TextField("email", text: Binding(
                get: { viewModel.email },
                set: { viewModel.email = $0 }
            ))
            .textInputAutocapitalization(.never)
            .keyboardType(.emailAddress)
            .autocorrectionDisabled()
            .foregroundStyle(Color.primaryText)
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .glassEffect(.regular, in: .rect(cornerRadius: 16))

            SecureField("password", text: Binding(
                get: { viewModel.password },
                set: { viewModel.password = $0 }
            ))
            .foregroundStyle(Color.primaryText)
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .glassEffect(.regular, in: .rect(cornerRadius: 16))

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(Color.accentTerracotta)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 14) {
                Button("Register") {
                    registerViewModel?.errorMessage = nil
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.84)) {
                        stage = .register
                    }
                }
                .foregroundStyle(Color.primaryText)
                .padding(.horizontal, 20)
                .padding(.vertical, 11)
                .glassEffect(.regular.tint(.accentLavender), in: .capsule)

                Button {
                    Task {
                        await viewModel.login()
                    }
                } label: {
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(Color.primaryText)
                    } else {
                        Text("Login")
                    }
                }
                .foregroundStyle(Color.primaryText)
                .padding(.horizontal, 24)
                .padding(.vertical, 11)
                .glassEffect(.regular.tint(.accentTerracotta), in: .capsule)
                .disabled(!canLogin)
                .opacity(canLogin ? 1.0 : 0.6)
            }
            .padding(.top, 6)
        }
    }

    private func registerSection(viewModel: RegisterViewModel) -> some View {
        @Bindable var viewModel = viewModel

        return VStack(spacing: 14) {
            VStack(spacing: 0) {
                registerField("first name", text: $viewModel.firstName)
                rowDivider
                registerField("surname", text: $viewModel.lastName)
                rowDivider
                registerField("email", text: $viewModel.email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .autocorrectionDisabled()
                rowDivider
                registerSecureField("password (min 5 chars)", text: $viewModel.password)
                rowDivider
                HStack {
                    Text("birth date")
                        .foregroundStyle(Color.primaryText.opacity(0.45))
                    Spacer()
                    DatePicker("", selection: $viewModel.birthDate, in: ...Date(), displayedComponents: .date)
                        .labelsHidden()
                        .tint(Color.accentSaffron)
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 7)
                rowDivider
                HStack {
                    Text("sex")
                        .foregroundStyle(Color.primaryText.opacity(0.45))
                    Spacer()
                    Picker("sex", selection: $viewModel.sex) {
                        Text("M").tag("M")
                        Text("F").tag("F")
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 120)
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 7)
                rowDivider
                Stepper(value: $viewModel.height, in: 50...300) {
                    HStack(spacing: 4) {
                        Text("height:")
                            .foregroundStyle(Color.primaryText.opacity(0.45))
                        Text("\(viewModel.height) cm")
                    }
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 8)
                rowDivider
                Stepper(value: $viewModel.weight, in: 20...500) {
                    HStack(spacing: 4) {
                        Text("weight:")
                            .foregroundStyle(Color.primaryText.opacity(0.45))
                        Text("\(viewModel.weight) kg")
                    }
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 8)
            }
            .foregroundStyle(Color.primaryText)
            .frame(maxWidth: .infinity)
            .glassEffect(.regular, in: .rect(cornerRadius: 22))

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(Color.accentTerracotta)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 14) {
                Button("Back") {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.84)) {
                        stage = .login
                    }
                }
                .foregroundStyle(Color.primaryText)
                .padding(.horizontal, 20)
                .padding(.vertical, 11)
                .glassEffect(.regular.tint(.accentLavender), in: .capsule)

                Button {
                    Task {
                        await viewModel.registerAndLogin()
                    }
                } label: {
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(Color.primaryText)
                    } else {
                        Text("Sign up")
                    }
                }
                .foregroundStyle(Color.primaryText)
                .padding(.horizontal, 24)
                .padding(.vertical, 11)
                .glassEffect(.regular.tint(.accentTerracotta), in: .capsule)
                .disabled(!viewModel.canSubmit)
                .opacity(viewModel.canSubmit ? 1.0 : 0.6)
            }
        }
    }

    private func registerField(_ placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text)
            .font(.body)
            .padding(.horizontal, 22)
            .padding(.vertical, 11)
    }

    private func registerSecureField(_ placeholder: String, text: Binding<String>) -> some View {
        SecureField(placeholder, text: text)
            .font(.body)
            .padding(.horizontal, 22)
            .padding(.vertical, 11)
    }

    private var rowDivider: some View {
        Divider()
            .overlay(Color.primaryText.opacity(0.15))
            .padding(.horizontal, 20)
    }
}
