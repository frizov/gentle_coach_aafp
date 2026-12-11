//
//  MealItemResponseDTO.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation

struct MealItemResponseDTO: Codable, Identifiable, Hashable {
    let id: UUID
    let foodID: UUID
    let foodName: String
    let quantityInUnits: Int
    let quantityInGrams: Int
    let calories: Int
    let proteins: Int
    let fats: Int
    let sugars: Int
}
