//
//  UpdatePhysicalActivityGoalDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct UpdatePhysicalActivityGoalDTO: Content {
    let name: String?
    let startDate: Date?
    let endDate: Date?
    let dailyTarget: Int?
    let metric: String?
}
