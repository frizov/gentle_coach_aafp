//
//  UpdateMealDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct UpdateMealDTO: Content {
    let name: String?
    let type: String?
    let date: Date?
}
