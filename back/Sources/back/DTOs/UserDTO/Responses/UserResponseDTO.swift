//
//  UserDTO.swift
//  back
//
//  Created by Filip Rizov on 07/12/2026.
//

import Vapor

struct UserResponseDTO: Content {
    let id: UUID?
    let firstName: String
    let lastName: String
    let email: String
    let birthDate: Date
    let sex: String
    let height: Int
    let weight: Int
    let accountStatus: Bool
    let createdAt: Date
}

extension User {
    func toDTO() -> UserResponseDTO {
        UserResponseDTO(
            id: self.id,
            firstName: self.firstName,
            lastName: self.lastName,
            email: self.email,
            birthDate: self.birthDate,
            sex: self.sex,
            height: self.height,
            weight: self.weight,
            accountStatus: self.accountStatus,
            createdAt: self.createdAt
        )
    }
}
