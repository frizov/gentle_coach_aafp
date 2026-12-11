//
//  PhysicalActivityGoalDTOs.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation

struct PhysicalActivityGoalResponseDTO: Codable, Identifiable, Hashable {
    let id: UUID
    let name: String
    let startDate: Date
    let endDate: Date
    let dailyTarget: Int
    let metric: String
    let userID: UUID
}

struct CreatePhysicalActivityGoalDTO: Encodable {
    let name: String
    let startDate: Date
    let endDate: Date
    let dailyTarget: Int
    let metric: String
}

struct UpdatePhysicalActivityGoalDTO: Encodable {
    let name: String?
    let startDate: Date?
    let endDate: Date?
    let dailyTarget: Int?
    let metric: String?
}
