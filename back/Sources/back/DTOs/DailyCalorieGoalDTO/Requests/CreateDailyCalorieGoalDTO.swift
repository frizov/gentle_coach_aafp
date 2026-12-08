//
//  CreateDailyCalorieGoalDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct CreateDailyCalorieGoalDTO: Content, Validatable {
    let name: String
    let date: Date
    let calorieTarget: Int
    static func validations(_ validations: inout Validations) {
        validations.add("name", as: String.self, is: !.empty && .count(2...255))
        validations.add("calorieTarget", as: Int.self, is: .range(500...15000))
    }
}

extension CreateDailyCalorieGoalDTO {
    func toModel(userID: UUID) -> DailyCalorieGoal {
        return DailyCalorieGoal(
            name: name,
            date: date,
            calorieTarget: calorieTarget,
            userID: userID
        )
    }
}
