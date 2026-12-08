//
//  CreateFood.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent

struct CreateFood: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(Food.schema)
            .id()
            .field("name", .string, .required)
            .field("health_grade", .int, .required)
            .field("counting_unit_name", .string, .required)
            .field("counting_unit_in_g", .int, .required)
            .field("proteins_per_100g", .int, .required)
            .field("sugars_per_100g", .int, .required)
            .field("fats_per_100g", .int, .required)
            .field("calories_per_100g", .int, .required)
            .field("food_group_id", .uuid, .required, .references(FoodGroup.schema, .id, onDelete: .cascade))
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(Food.schema).delete()
    }
}
