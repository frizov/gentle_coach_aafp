//
//  UpdateProfileViewModel.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 09/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class UpdateProfileViewModel {
    var firstName = ""
    var lastName = ""
    var email = ""
    var password = ""
    var birthDate: Date?
    var sex = "M"
    var height = 175
    var weight = 70

    var isLoading = false
    var isSaving = false
    var errorMessage: String?
    var didSave = false

    private let userRepository: UserRepository
    private let userStore: UserStore

    init(userRepository: UserRepository, userStore: UserStore) {
        self.userRepository = userRepository
        self.userStore = userStore
    }

    var canSave: Bool {
        !firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        (password.isEmpty || password.count >= 5) &&
        !isSaving &&
        !isLoading
    }

    func loadProfile() async {
        guard let token = userStore.getToken() ?? userStore.token else {
            errorMessage = "Missing authentication token."
            return
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        guard let profile = await userRepository.getProfile(token: token) else {
            errorMessage = "Could not load profile."
            return
        }

        apply(profile: profile)
    }

    func saveProfile() async {
        guard canSave else { return }
        guard let token = userStore.getToken() ?? userStore.token else {
            errorMessage = "Missing authentication token."
            return
        }

        isSaving = true
        errorMessage = nil
        didSave = false
        defer { isSaving = false }

        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)

        let dto = UpdateUserDTO(
            firstName: firstName.trimmingCharacters(in: .whitespacesAndNewlines),
            lastName: lastName.trimmingCharacters(in: .whitespacesAndNewlines),
            email: email.trimmingCharacters(in: .whitespacesAndNewlines),
            password: trimmedPassword.isEmpty ? nil : trimmedPassword,
            sex: sex,
            height: height,
            weight: weight,
            foodPreferenceIDs: nil
        )

        guard let updated = await userRepository.updateProfile(updateDTO: dto, token: token) else {
            errorMessage = "Failed to update profile."
            return
        }

        apply(profile: updated)
        password = ""
        didSave = true
    }

    private func apply(profile: UserResponseDTO) {
        firstName = profile.firstName
        lastName = profile.lastName
        email = profile.email
        birthDate = profile.birthDate
        sex = profile.sex
        height = profile.height
        weight = profile.weight
    }
}
