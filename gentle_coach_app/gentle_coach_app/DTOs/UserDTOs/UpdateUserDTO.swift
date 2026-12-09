//
//  UpdateUserDTO.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 09/12/2026.
//

import Foundation

struct UpdateUserDTO: Encodable {
    let firstName: String?
    let lastName: String?
    let email: String?
    let password: String?
    let sex: String?
    let height: Int?
    let weight: Int?
    let foodPreferenceIDs: [UUID]?
}
