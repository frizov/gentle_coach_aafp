//
//  LoginRequestDTO.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 09/12/2026.
//

import Foundation

struct LoginRequestDTO: Encodable {
    let email: String
    let password: String
}
