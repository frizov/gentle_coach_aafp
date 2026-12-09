//
//  CreateUserDTO.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 09/12/2026.
//

import Foundation

struct CreateUserDTO: Encodable {
    let firstName: String
    let lastName: String
    let password: String
    let email: String
    let birthDate: Date
    let sex: String
    let height: Int
    let weight: Int
    let foodPreferenceIDs: [UUID]?
}
