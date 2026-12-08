//
//  FoodGroupResponseDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct FoodGroupResponseDTO: Content {
    let id: UUID
    let name: String
}

extension FoodGroup {
    func toResponseDTO() throws -> FoodGroupResponseDTO {
        return FoodGroupResponseDTO(
            id: try requireID(),
            name: name
        )
    }
}
