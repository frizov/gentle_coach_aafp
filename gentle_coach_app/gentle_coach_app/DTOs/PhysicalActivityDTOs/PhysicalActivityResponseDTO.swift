//
//  PhysicalActivityResponseDTO.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import Foundation

struct PhysicalActivityResponseDTO: Codable, Identifiable, Hashable {
    let id: UUID
    let name: String
    let date: Date
    let durationSeconds: Int
    let caloriesBurned: Int
    let userID: UUID
    let subcategoryID: UUID
}
