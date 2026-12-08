//
//  UpdateWeightGoalDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct UpdateWeightGoalDTO: Content {
    let name: String?
    let startDate: Date?
    let endDate: Date?
    let weightKg: Int?
}
