//
//  UpdatePhysicalActivitySubcategoryDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct UpdatePhysicalActivitySubcategoryDTO: Content {
    let name: String?
    let zenGrade: Int?
    let calorieBurn: Int?
    let categoryID: UUID?
}
