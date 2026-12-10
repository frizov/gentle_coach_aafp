//
//  UpdatePhysicalActivityDTO.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import Foundation

struct UpdatePhysicalActivityDTO: Codable {
    var name: String?
    var date: Date?
    var durationSeconds: Int?
    var caloriesBurned: Int?
    var subcategoryID: UUID?
}
