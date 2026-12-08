//
//  CreateMeal.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent

struct CreateMeal: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(Meal.schema)
            .id()
            .field("name", .string, .required)
            .field("type", .string, .required)
            .field("date", .datetime, .required)
            .field("user_id", .uuid, .required, .references(User.schema, .id, onDelete: .cascade))
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(Meal.schema).delete()
    }
}
