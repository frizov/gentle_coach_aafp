//
//  WeightGoalDTOs.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation

struct WeightGoalResponseDTO: Codable, Identifiable, Hashable {
    let id: UUID
    let name: String
    let startDate: Date
    let endDate: Date
    let weightKg: Int
    let userID: UUID
}

struct CreateWeightGoalDTO: Encodable {
    let name: String
    let startDate: Date
    let endDate: Date
    let weightKg: Int
}

struct UpdateWeightGoalDTO: Encodable {
    let name: String?
    let startDate: Date?
    let endDate: Date?
    let weightKg: Int?
}
