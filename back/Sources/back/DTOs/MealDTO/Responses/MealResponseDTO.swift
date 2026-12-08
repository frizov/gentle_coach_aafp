//
//  MealResponseDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct MealItemResponseDTO: Content {
    let id: UUID
    let foodID: UUID
    let foodName: String
    let quantityInUnits: Int
    let quantityInGrams: Int
    let calories: Int
    let proteins: Int
    let fats: Int
    let sugars: Int
}

struct MealResponseDTO: Content {
    let id: UUID
    let name: String
    let type: String
    let date: Date
    let userID: UUID
    let totalCalories: Int
    let totalProteins: Int
    let totalFats: Int
    let totalSugars: Int
    let totalHealthGrade: Int?
    let items: [MealItemResponseDTO]
}

// helper needed to calculate the total nutrients of a meal

/* note for later:
Because toResponseDTO(pivots:) expects pivot.food (@Parent(key: "food_id")) to already be loaded, make sure any caller passes MealFood models fetched with .with(\.$food)—otherwise Fluent will throw an error when accessing pivot.food.
 */
extension Meal {
    func toResponseDTO(pivots: [MealFood]) throws -> MealResponseDTO {
        var totalCaloriesDouble = 0.0
        var totalProteinsDouble = 0.0
        var totalFatsDouble = 0.0
        var totalSugarsDouble = 0.0
        var weightedHealthGradeSum = 0.0
        var totalGramsForGrade = 0

        let items = try pivots.map { pivot in
            let food = pivot.food
            let grams: Int
            let units: Int
            if let explicitGrams = pivot.quantityInGrams > 0 ? pivot.quantityInGrams : nil {
                grams = explicitGrams
                units = pivot.quantityInUnits > 0
                    ? pivot.quantityInUnits
                    : max(1, Int((Double(explicitGrams) / Double(max(1, food.countingUnitInG))).rounded()))
            } else {
                let effectiveUnits = max(1, pivot.quantityInUnits)
                units = effectiveUnits
                grams = effectiveUnits * food.countingUnitInG
            }

            let scale = Double(grams) / 100.0
            let caloriesDouble = Double(food.caloriesPer100g) * scale
            let proteinsDouble = Double(food.proteinsPer100g) * scale
            let fatsDouble = Double(food.fatsPer100g) * scale
            let sugarsDouble = Double(food.sugarsPer100g) * scale

            totalCaloriesDouble += caloriesDouble
            totalProteinsDouble += proteinsDouble
            totalFatsDouble += fatsDouble
            totalSugarsDouble += sugarsDouble

            weightedHealthGradeSum += Double(food.healthGrade) * Double(grams)
            totalGramsForGrade += grams

            return MealItemResponseDTO(
                id: try pivot.requireID(),
                foodID: try food.requireID(),
                foodName: food.name,
                quantityInUnits: units,
                quantityInGrams: grams,
                calories: Int(caloriesDouble.rounded()),
                proteins: Int(proteinsDouble.rounded()),
                fats: Int(fatsDouble.rounded()),
                sugars: Int(sugarsDouble.rounded())
            )
        }

        let calculatedHealthGrade: Int? = totalGramsForGrade > 0
            ? min(5, max(1, Int((weightedHealthGradeSum / Double(totalGramsForGrade)).rounded())))
            : nil

        return MealResponseDTO(
            id: try requireID(),
            name: name,
            type: type,
            date: date,
            userID: $user.id,
            totalCalories: Int(totalCaloriesDouble.rounded()),
            totalProteins: Int(totalProteinsDouble.rounded()),
            totalFats: Int(totalFatsDouble.rounded()),
            totalSugars: Int(totalSugarsDouble.rounded()),
            totalHealthGrade: calculatedHealthGrade,
            items: items
        )
    }
}
