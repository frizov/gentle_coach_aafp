//
//  MealResponseDTO.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation

struct MealResponseDTO: Codable, Identifiable, Hashable {
    let id: UUID
    let name: String
    let type: String
    let date: Date
    let userID: UUID
    let totalCalories: Int
    let totalProteins: Int
    let totalFats: Int
    let totalSugars: Int
    let totalHealthGrade: Int?
    let items: [MealItemResponseDTO]
}
