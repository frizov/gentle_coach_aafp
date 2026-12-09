//
//  LoginViewModel.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 09/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class LoginViewModel {
    var email = ""
    var password = ""
    var isLoading = false
    var errorMessage: String?

    private let userRepository: UserRepository
    private let userStore: UserStore

    init(userRepository: UserRepository, userStore: UserStore) {
        self.userRepository = userRepository
        self.userStore = userStore
    }

    func login() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        let dto = LoginRequestDTO(
            email: email.trimmingCharacters(in: .whitespacesAndNewlines),
            password: password
        )

        guard let auth = await userRepository.login(loginRequestDTO: dto) else {
            errorMessage = "Invalid email or password."
            return
        }

        if !userStore.setToken(token: auth.token) {
            errorMessage = "Failed to save token."
        }
    }
}
