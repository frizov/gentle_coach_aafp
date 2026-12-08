//
//  PhysicalActivityCategoryResponseDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct PhysicalActivityCategoryResponseDTO: Content {
    let id: UUID
    let name: String
}

extension PhysicalActivityCategory {
    func toResponseDTO() throws -> PhysicalActivityCategoryResponseDTO {
        return PhysicalActivityCategoryResponseDTO(
            id: try requireID(),
            name: name
        )
    }
}
