//
//  UpdatePhysicalActivityDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct UpdatePhysicalActivityDTO: Content {
    let name: String?
    let date: Date?
    let durationSeconds: Int?
    let caloriesBurned: Int?
    let subcategoryID: UUID?
}

