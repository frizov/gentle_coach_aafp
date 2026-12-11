//
//  FoodGroupResponseDTO.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation

struct FoodGroupResponseDTO: Codable, Identifiable, Hashable {
    let id: UUID
    let name: String
}
