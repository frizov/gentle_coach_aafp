//
//  CreateUserDTO.swift
//  back
//
//  Created by Filip Rizov on 07/12/2026.
//

import Vapor

struct CreateUserDTO: Content, Validatable {
    let firstName: String
    let lastName: String
    var password: String
    let email: String
    let birthDate: Date
    let sex: String
    let height: Int
    let weight: Int
    let foodPreferenceIDs: [UUID]?

    static func validations(_ validations: inout Validations) {
        validations.add("firstName", as: String.self, is: .count(2...Int.max))
        validations.add("lastName", as: String.self, is: .count(2...Int.max))
        validations.add("password", as: String.self, is: .count(5...64))
        validations.add("email", as: String.self, is: .email)
        validations.add("sex", as: String.self, is: !.empty)
        validations.add("height", as: Int.self, is: .range(50...300))
        validations.add("weight", as: Int.self, is: .range(20...500))
    }
}

extension CreateUserDTO {
    func toModel() -> User {
        return User(
            id: nil,
            firstName: firstName,
            lastName: lastName,
            password: password,
            email: email,
            birthDate: birthDate,
            sex: sex,
            height: height,
            weight: weight,
            accountStatus: true,
            createdAt: Date()
        )
    }
}
