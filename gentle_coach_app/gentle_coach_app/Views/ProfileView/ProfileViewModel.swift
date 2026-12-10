//
//  ProfileViewModel.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class ProfileViewModel {
    private let userRepository: UserRepository
    private let userStore: UserStore

    var profile: UserResponseDTO?
    var isLoading = false
    var errorMessage: String?

    init(userRepository: UserRepository, userStore: UserStore) {
        self.userRepository = userRepository
        self.userStore = userStore
    }

    func loadProfile() async {
        guard !isLoading else { return }

        guard let token = userStore.token, !token.isEmpty else {
            errorMessage = "Missing authentication token."
            return
        }

        isLoading = true
        errorMessage = nil

        if let fetchedProfile = await userRepository.getProfile(token: token) {
            profile = fetchedProfile
        } else if profile == nil {
            errorMessage = "Unable to load profile."
        }

        isLoading = false
    }

    func signOut() {
        userStore.deleteToken()
    }
}
