//
//  CreateDailyCalorieGoal.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent

struct CreateDailyCalorieGoal: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(DailyCalorieGoal.schema)
            .id()
            .field("name", .string, .required)
            .field("date", .datetime, .required)
            .field("calorie_target", .int, .required)
            .field("user_id", .uuid, .required, .references(User.schema, .id, onDelete: .cascade))
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(DailyCalorieGoal.schema).delete()
    }
}
