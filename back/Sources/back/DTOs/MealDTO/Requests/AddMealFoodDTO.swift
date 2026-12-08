//
//  AddMealFoodDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct AddMealFoodDTO: Content, Validatable {
    let foodID: UUID
    let quantityInUnits: Int?
    let quantityInGrams: Int?

    static func validations(_ validations: inout Validations) {
        validations.add("quantityInUnits", as: Int.self, is: .custom("must be positive") { $0 > 0 }, required: false)
        validations.add("quantityInGrams", as: Int.self, is: .custom("must be positive") { $0 > 0 }, required: false)
    }
}

