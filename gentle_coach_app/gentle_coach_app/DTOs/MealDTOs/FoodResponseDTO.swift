//
//  FoodResponseDTO.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation

struct FoodResponseDTO: Codable, Identifiable, Hashable {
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

