//
//  PhysicalActivityGoalResponseDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct PhysicalActivityGoalResponseDTO: Content {
    let id: UUID
    let name: String
    let startDate: Date
    let endDate: Date
    let dailyTarget: Int
    let metric: String
    let userID: UUID
}

extension PhysicalActivityGoal {
    func toResponseDTO() throws -> PhysicalActivityGoalResponseDTO {
        return PhysicalActivityGoalResponseDTO(
            id: try requireID(),
            name: name,
            startDate: startDate,
            endDate: endDate,
            dailyTarget: dailyTarget,
            metric: metric,
            userID: $user.id
        )
    }
}
