//
//  WeightGoalDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct WeightGoalResponseDTO: Content {
    let id: UUID
    let name: String
    let startDate: Date
    let endDate: Date
    let weightKg: Int
    let userID: UUID
}

extension WeightGoal {
    func toResponseDTO() throws -> WeightGoalResponseDTO {
        return WeightGoalResponseDTO(
            id: try requireID(),
            name: name,
            startDate: startDate,
            endDate: endDate,
            weightKg: weightKg,
            userID: $user.id
        )
    }
}
