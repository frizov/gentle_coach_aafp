//
//  UpdateFoodDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct UpdateFoodDTO: Content {
    let name: String?
    let healthGrade: Int?
    let countingUnitName: String?
    let countingUnitInG: Int?
    let proteinsPer100g: Int?
    let sugarsPer100g: Int?
    let fatsPer100g: Int?
    let caloriesPer100g: Int?
    let foodGroupID: UUID?
}
