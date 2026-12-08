//
//  CreateWeightGoalDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct CreateWeightGoalDTO: Content, Validatable {
    let name: String
    let startDate: Date
    let endDate: Date
    let weightKg: Int
    static func validations(_ validations: inout Validations) {
        validations.add("name", as: String.self, is: !.empty && .count(2...255))
        validations.add("weightKg", as: Int.self, is: .range(20...500))
    }
}

extension CreateWeightGoalDTO {
    func toModel(userID: UUID) -> WeightGoal {
        return WeightGoal(
            name: name,
            startDate: startDate,
            endDate: endDate,
            weightKg: weightKg,
            userID: userID
        )
    }
}

