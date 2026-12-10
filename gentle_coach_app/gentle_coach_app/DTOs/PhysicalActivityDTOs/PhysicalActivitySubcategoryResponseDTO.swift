//
//  PhysicalActivitySubcategoryResponseDTO.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import Foundation

struct PhysicalActivitySubcategoryResponseDTO: Codable, Identifiable, Hashable {
    let id: UUID
    let name: String
    let zenGrade: Int
    let calorieBurn: Int
    let categoryID: UUID
}
