//
//  UserRepository.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 09/12/2026.
//

import Foundation

@MainActor
@Observable
final class UserRepository {

    let webService = WebService()

    func login(loginRequestDTO: LoginRequestDTO) async -> AuthDTO? {
        do {
            return try await webService.apiCall(
                url: "login",
                method: "POST",
                responseType: AuthDTO.self,
                body: loginRequestDTO
            )
        } catch {
            print("Erreur API : \(error.localizedDescription), \(error)")
            return nil
        }
    }

    func registerAndLogin(registerRequest: CreateUserDTO) async -> AuthDTO? {
        do {
            _ = try await webService.apiCall(
                url: "register",
                method: "POST",
                responseType: UserResponseDTO.self,
                body: registerRequest
            )

            return await login(
                loginRequestDTO: LoginRequestDTO(
                    email: registerRequest.email,
                    password: registerRequest.password
                )
            )
        } catch {
            print("Erreur API : \(error.localizedDescription), \(error)")
            return nil
        }
    }

    func getProfile(token: String) async -> UserResponseDTO? {
        do {
            return try await webService.apiCall(
                url: "users/profile",
                method: "GET",
                responseType: UserResponseDTO.self,
                token: token
            )
        } catch {
            print("Erreur API : \(error.localizedDescription), \(error)")
            return nil
        }
    }

    func updateProfile(updateDTO: UpdateUserDTO, token: String) async -> UserResponseDTO? {
        do {
            return try await webService.apiCall(
                url: "users/profile",
                method: "PUT",
                responseType: UserResponseDTO.self,
                body: updateDTO,
                token: token
            )
        } catch {
            print("Erreur API : \(error.localizedDescription), \(error)")
            return nil
        }
    }
}
