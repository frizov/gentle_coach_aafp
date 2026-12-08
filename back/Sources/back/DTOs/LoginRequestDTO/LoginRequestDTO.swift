//
//  LoginRequestDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor

struct LoginRequestDTO: Content {
    let email: String
    let password: String
}
