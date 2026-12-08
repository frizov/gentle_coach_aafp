//
//  CreatePhysicalCategoryDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct CreatePhysicalActivityCategoryDTO: Content, Validatable {
    let name: String
    static func validations(_ validations: inout Validations) {
        validations.add("name", as: String.self, is: !.empty && .count(2...255))
    }
}

extension CreatePhysicalActivityCategoryDTO {
    func toModel() -> PhysicalActivityCategory {
        return PhysicalActivityCategory(name: name)
    }
}
