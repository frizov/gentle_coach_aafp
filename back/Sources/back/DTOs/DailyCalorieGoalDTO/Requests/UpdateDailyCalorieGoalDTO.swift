//
//  UpdateDailyCalorieGoalDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct UpdateDailyCalorieGoalDTO: Content {
    let name: String?
    let date: Date?
    let calorieTarget: Int?
}
