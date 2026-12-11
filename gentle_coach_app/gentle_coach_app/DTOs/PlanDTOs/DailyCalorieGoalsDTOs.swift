//
//  DailyCalorieGoalsDTOs.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation

struct DailyCalorieGoalResponseDTO: Codable, Identifiable, Hashable {
    let id: UUID
    let name: String
    let date: Date
    let calorieTarget: Int
    let userID: UUID
}

struct CreateDailyCalorieGoalDTO: Encodable {
    let name: String
    let date: Date
    let calorieTarget: Int
}

struct UpdateDailyCalorieGoalDTO: Encodable {
    let name: String?
    let date: Date?
    let calorieTarget: Int?
}
