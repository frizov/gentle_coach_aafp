//
//  UpdateUserDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor

struct UpdateUserDTO: Content {
    let firstName: String?
    let lastName: String?
    let email: String?
    let password: String?
    let sex: String?
    let height: Int?
    let weight: Int?
    let foodPreferenceIDs: [UUID]?
}
