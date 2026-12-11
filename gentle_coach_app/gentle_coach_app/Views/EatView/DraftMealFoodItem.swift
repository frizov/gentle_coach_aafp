//
//  DraftMealFoodItem.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation

struct DraftMealFoodItem: Identifiable, Hashable {
    let id = UUID()
    let existingFood: FoodResponseDTO?
    let customFood: CreateFoodDTO?
    var useUnits: Bool
    var quantityInUnits: Int
    var quantityInGrams: Int

    var displayName: String {
        existingFood?.name ?? customFood?.name ?? "Food"
    }

    var countingUnitName: String {
        existingFood?.countingUnitName ?? customFood?.countingUnitName ?? "serving"
    }

    var countingUnitInG: Int {
        max(1, existingFood?.countingUnitInG ?? customFood?.countingUnitInG ?? 100)
    }

    var resolvedGrams: Int {
        if useUnits {
            return max(1, quantityInUnits) * countingUnitInG
        } else {
            return max(1, quantityInGrams)
        }
    }

    var resolvedUnits: Int {
        if useUnits {
            return max(1, quantityInUnits)
        } else {
            return max(1, Int((Double(resolvedGrams) / Double(countingUnitInG)).rounded()))
        }
    }

    var healthGrade: Int {
        existingFood?.healthGrade ?? customFood?.healthGrade ?? 3
    }

    var estimatedCalories: Int {
        let per100 = existingFood?.caloriesPer100g ?? customFood?.caloriesPer100g ?? 0
        return Int((Double(per100) * Double(resolvedGrams) / 100.0).rounded())
    }

    var estimatedProteins: Int {
        let per100 = existingFood?.proteinsPer100g ?? customFood?.proteinsPer100g ?? 0
        return Int((Double(per100) * Double(resolvedGrams) / 100.0).rounded())
    }

    var estimatedFats: Int {
        let per100 = existingFood?.fatsPer100g ?? customFood?.fatsPer100g ?? 0
        return Int((Double(per100) * Double(resolvedGrams) / 100.0).rounded())
    }

    var estimatedSugars: Int {
        let per100 = existingFood?.sugarsPer100g ?? customFood?.sugarsPer100g ?? 0
        return Int((Double(per100) * Double(resolvedGrams) / 100.0).rounded())
    }

    func toInputDTO() -> MealFoodInputDTO {
        MealFoodInputDTO(
            foodID: existingFood?.id,
            newFood: customFood,
            quantityInUnits: useUnits ? max(1, quantityInUnits) : nil,
            quantityInGrams: useUnits ? nil : max(1, quantityInGrams)
        )
    }
}
