//
//  MealFood.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent
import Vapor

final class MealFood: Model, Content, @unchecked Sendable {
    static let schema: String = "contains_food"
    
    @ID(key: .id)
    var id: UUID?
    
    @Field(key: "quantity_in_units")
    var quantityInUnits: Int
    
    @Field(key: "quantity_in_grams")
    var quantityInGrams: Int
    
    @Parent(key: "meal_id")
    var meal: Meal
    
    @Parent(key: "food_id")
    var food: Food
    
    init() {}
    
    init(
        id: UUID? = nil,
        quantityInUnits: Int,
        quantityInGrams: Int,
        mealID: UUID,
        foodID: UUID
    ) {
        self.id = id
        self.quantityInUnits = quantityInUnits
        self.quantityInGrams = quantityInGrams
        self.$meal.id = mealID
        self.$food.id = foodID
    }
}
