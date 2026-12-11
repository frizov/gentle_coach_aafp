//
//  MealFoodInputDTO.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation

struct MealFoodInputDTO: Codable {
    let foodID: UUID?
    let newFood: CreateFoodDTO?
    let quantityInUnits: Int?
    let quantityInGrams: Int?
}
