//
//  CreatePhysicalActivityGoalDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct CreatePhysicalActivityGoalDTO: Content, Validatable {
    let name: String
    let startDate: Date
    let endDate: Date
    let dailyTarget: Int
    let metric: String
    static func validations(_ validations: inout Validations) {
        validations.add("name", as: String.self, is: !.empty && .count(2...255))
        validations.add("dailyTarget", as: Int.self, is: .range(1...100000))
        validations.add("metric", as: String.self, is: !.empty && .count(1...255))
    }
}

extension CreatePhysicalActivityGoalDTO {
    func toModel(userID: UUID) -> PhysicalActivityGoal {
        return PhysicalActivityGoal(
            name: name,
            startDate: startDate,
            endDate: endDate,
            dailyTarget: dailyTarget,
            metric: metric,
            userID: userID
        )
    }
}
