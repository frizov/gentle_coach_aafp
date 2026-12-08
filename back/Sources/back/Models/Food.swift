//
//  Food.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent
import Vapor

final class Food: Model, Content, @unchecked Sendable {
    static let schema: String = "foods"
    
    @ID(key: .id)
    var id: UUID?
    
    @Field(key: "name")
    var name: String
    
    @Field(key: "health_grade")
    var healthGrade: Int
    
    @Field(key: "counting_unit_name")
    var countingUnitName: String
    
    @Field(key: "counting_unit_in_g")
    var countingUnitInG: Int
    
    @Field(key: "proteins_per_100g")
    var proteinsPer100g: Int
    
    @Field(key: "sugars_per_100g")
    var sugarsPer100g: Int
    
    @Field(key: "fats_per_100g")
    var fatsPer100g: Int
    
    @Field(key: "calories_per_100g")
    var caloriesPer100g: Int
    
    @Parent(key: "food_group_id")
    var foodGroup: FoodGroup
    
    @Siblings(through: MealFood.self, from: \.$food, to: \.$meal)
    var meals: [Meal]
    
    init() {}
    
    init(
        id: UUID? = nil,
        name: String,
        healthGrade: Int,
        countingUnitName: String,
        countingUnitInG: Int,
        proteinsPer100g: Int,
        sugarsPer100g: Int,
        fatsPer100g: Int,
        caloriesPer100g: Int,
        foodGroupID: UUID
    ) {
        self.id = id
        self.name = name
        self.healthGrade = healthGrade
        self.countingUnitName = countingUnitName
        self.countingUnitInG = countingUnitInG
        self.proteinsPer100g = proteinsPer100g
        self.sugarsPer100g = sugarsPer100g
        self.fatsPer100g = fatsPer100g
        self.caloriesPer100g = caloriesPer100g
        self.$foodGroup.id = foodGroupID
    }
}
