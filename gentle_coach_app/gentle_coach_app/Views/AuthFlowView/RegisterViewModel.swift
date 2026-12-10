//
//  RegisterViewModel.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 09/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class RegisterViewModel {
    var firstName = ""
    var lastName = ""
    var email = ""
    var password = ""
    var birthDate = Calendar.current.date(byAdding: .year, value: -25, to: Date()) ?? Date()
    var sex = "M"
    var height = 175
    var weight = 70

    var isLoading = false
    var errorMessage: String?

    private let userRepository: UserRepository
    private let userStore: UserStore

    init(userRepository: UserRepository, userStore: UserStore) {
        self.userRepository = userRepository
        self.userStore = userStore
    }

    var canSubmit: Bool {
        !firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        password.count >= 5 &&
        !isLoading
    }

    func registerAndLogin() async {
        guard canSubmit else { return }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        let dto = CreateUserDTO(
            firstName: firstName.trimmingCharacters(in: .whitespacesAndNewlines),
            lastName: lastName.trimmingCharacters(in: .whitespacesAndNewlines),
            password: password,
            email: email.trimmingCharacters(in: .whitespacesAndNewlines),
            birthDate: birthDate,
            sex: sex,
            height: height,
            weight: weight,
            foodPreferenceIDs: nil
        )

        do {
            let auth = try await userRepository.registerAndLogin(registerRequest: dto)
            if !userStore.setToken(token: auth.token) {
                errorMessage = "Account created, but failed to save token."
            }
        } catch let APIError.httpError(_, message) {
            errorMessage = message
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
