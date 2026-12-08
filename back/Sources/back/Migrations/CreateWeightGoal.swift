//
//  CreateWeightGoal.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent

struct CreateWeightGoal: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(WeightGoal.schema)
            .id()
            .field("name", .string, .required)
            .field("start_date", .datetime, .required)
            .field("end_date", .datetime, .required)
            .field("weight_kg", .int, .required)
            .field("user_id", .uuid, .required, .references(User.schema, .id, onDelete: .cascade))
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(WeightGoal.schema).delete()
    }
}
