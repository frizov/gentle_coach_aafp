//
//  CreateFoodDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct CreateFoodDTO: Content, Validatable {
    let name: String
    let healthGrade: Int
    let countingUnitName: String
    let countingUnitInG: Int
    let proteinsPer100g: Int
    let sugarsPer100g: Int
    let fatsPer100g: Int
    let caloriesPer100g: Int
    let foodGroupID: UUID
    static func validations(_ validations: inout Validations) {
        validations.add("name", as: String.self, is: !.empty && .count(2...255))
        validations.add("countingUnitName", as: String.self, is: !.empty && .count(1...255))
        validations.add("countingUnitInG", as: Int.self, is: .range(1...100000))
        validations.add("proteinsPer100g", as: Int.self, is: .range(0...1000))
        validations.add("sugarsPer100g", as: Int.self, is: .range(0...1000))
        validations.add("fatsPer100g", as: Int.self, is: .range(0...1000))
        validations.add("caloriesPer100g", as: Int.self, is: .range(0...100000))
        validations.add("healthGrade", as: Int.self, is: .range(1...5))
    }
}

extension CreateFoodDTO {
    func toModel() -> Food {
        return Food(
            name: name,
            healthGrade: healthGrade,
            countingUnitName: countingUnitName,
            countingUnitInG: countingUnitInG,
            proteinsPer100g: proteinsPer100g,
            sugarsPer100g: sugarsPer100g,
            fatsPer100g: fatsPer100g,
            caloriesPer100g: caloriesPer100g,
            foodGroupID: foodGroupID
        )
    }
}
