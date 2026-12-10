//
//  CreatePhysicalActivityDTO.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import Foundation

struct CreatePhysicalActivityDTO: Codable {
    let name: String
    let date: Date
    let durationSeconds: Int
    let caloriesBurned: Int
    let subcategoryID: UUID
}
