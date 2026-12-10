//
//  PhysicalActivityCategoryResponseDTO.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import Foundation

struct PhysicalActivityCategoryResponseDTO: Codable, Identifiable, Hashable {
    let id: UUID
    let name: String
}
