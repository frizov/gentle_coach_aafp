//
//  UserResponseDTO.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 09/12/2026.
//

import Foundation

struct UserResponseDTO: Decodable {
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
