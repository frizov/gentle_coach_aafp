//
//  CreateMealDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct CreateMealDTO: Content, Validatable {
    let name: String
    let type: String
    let date: Date
    let foods: [MealFoodInputDTO]?

    static func validations(_ validations: inout Validations) {
        validations.add("name", as: String.self, is: !.empty && .count(2...255))
        validations.add("type", as: String.self, is: !.empty && .count(2...255))
    }
}

struct MealFoodInputDTO: Content {
    let foodID: UUID?
    let newFood: CreateFoodDTO?
    let quantityInUnits: Int?
    let quantityInGrams: Int?
}

extension CreateMealDTO {
    func toModel(userID: UUID) -> Meal {
        return Meal(
            name: name,
            type: type,
            date: date,
            userID: userID
        )
    }
}
