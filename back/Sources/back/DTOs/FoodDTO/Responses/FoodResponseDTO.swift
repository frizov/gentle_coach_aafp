//
//  FoodResponseDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct FoodResponseDTO: Content {
    let id: UUID
    let name: String
    let healthGrade: Int
    let countingUnitName: String
    let countingUnitInG: Int
    let proteinsPer100g: Int
    let sugarsPer100g: Int
    let fatsPer100g: Int
    let caloriesPer100g: Int
    let foodGroupID: UUID
}

extension Food {
    func toResponseDTO() throws -> FoodResponseDTO {
        return FoodResponseDTO(
            id: try requireID(),
            name: name,
            healthGrade: healthGrade,
            countingUnitName: countingUnitName,
            countingUnitInG: countingUnitInG,
            proteinsPer100g: proteinsPer100g,
            sugarsPer100g: sugarsPer100g,
            fatsPer100g: fatsPer100g,
            caloriesPer100g: caloriesPer100g,
            foodGroupID: $foodGroup.id
        )
    }
}
