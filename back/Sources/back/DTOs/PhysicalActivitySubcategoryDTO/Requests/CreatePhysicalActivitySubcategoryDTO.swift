//
//  PhysicalActivitySubcategoryDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

//
//  PhysicalActivitySubcategoryDTOs.swift
//  back
//

import Vapor
import Fluent

struct CreatePhysicalActivitySubcategoryDTO: Content, Validatable {
    let name: String
    let zenGrade: Int
    let calorieBurn: Int
    let categoryID: UUID
    static func validations(_ validations: inout Validations) {
        validations.add("name", as: String.self, is: !.empty && .count(2...255))
        validations.add("calorieBurn", as: Int.self, is: .range(0...100000))
    }
}

extension CreatePhysicalActivitySubcategoryDTO {
    func toModel() -> PhysicalActivitySubcategory {
        return PhysicalActivitySubcategory(
            name: name,
            zenGrade: zenGrade,
            calorieBurn: calorieBurn,
            categoryID: categoryID
        )
    }
}
