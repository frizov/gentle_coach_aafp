//
//  PhysicalActivityResponseDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct PhysicalActivityResponseDTO: Content {
    let id: UUID
    let name: String
    let date: Date
    let durationSeconds: Int
    let caloriesBurned: Int
    let userID: UUID
    let subcategoryID: UUID
}

extension PhysicalActivity {
    func toResponseDTO() throws -> PhysicalActivityResponseDTO {
        return PhysicalActivityResponseDTO(
            id: try requireID(),
            name: name,
            date: date,
            durationSeconds: durationSeconds,
            caloriesBurned: caloriesBurned,
            userID: $user.id,
            subcategoryID: $subcategory.id
        )
    }
}

