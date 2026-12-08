//
//  CreateFoodGroupDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct CreateFoodGroupDTO: Content, Validatable {
    let name: String
    static func validations(_ validations: inout Validations) {
        validations.add("name", as: String.self, is: !.empty && .count(2...255))
    }
}

extension CreateFoodGroupDTO {
    func toModel() -> FoodGroup {
        return FoodGroup(name: name)
    }
}
