//
//  CreateMealDTO.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation

struct CreateMealDTO: Codable {
    let name: String
    let type: String
    let date: Date
    let foods: [MealFoodInputDTO]?
}
