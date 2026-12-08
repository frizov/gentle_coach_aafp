//
//  PhysicalActivitySubcategoryResponseDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct PhysicalActivitySubcategoryResponseDTO: Content {
    let id: UUID
    let name: String
    let zenGrade: Int
    let calorieBurn: Int
    let categoryID: UUID
}

extension PhysicalActivitySubcategory {
    func toResponseDTO() throws -> PhysicalActivitySubcategoryResponseDTO {
        return PhysicalActivitySubcategoryResponseDTO(
            id: try requireID(),
            name: name,
            zenGrade: zenGrade,
            calorieBurn: calorieBurn,
            categoryID: $category.id
        )
    }
}
