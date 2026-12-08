//
//  DailyCalorieGoalResponseDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct DailyCalorieGoalResponseDTO: Content {
    let id: UUID
    let name: String
    let date: Date
    let calorieTarget: Int
    let userID: UUID
}

extension DailyCalorieGoal {
    func toResponseDTO() throws -> DailyCalorieGoalResponseDTO {
        return DailyCalorieGoalResponseDTO(
            id: try requireID(),
            name: name,
            date: date,
            calorieTarget: calorieTarget,
            userID: $user.id
        )
    }
}

