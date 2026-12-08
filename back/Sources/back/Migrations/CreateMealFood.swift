//
//  CreateMealFood.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent

struct CreateMealFood: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(MealFood.schema)
            .id()
            .field("quantity_in_units", .int, .required)
            .field("quantity_in_grams", .int, .required)
            .field("meal_id", .uuid, .required, .references(Meal.schema, .id, onDelete: .cascade))
            .field("food_id", .uuid, .required, .references(Food.schema, .id, onDelete: .cascade))
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(MealFood.schema).delete()
    }
}
