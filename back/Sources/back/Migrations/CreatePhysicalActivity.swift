//
//  CreatePhysicalActivity.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent

struct CreatePhysicalActivity: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(PhysicalActivity.schema)
            .id()
            .field("name", .string, .required)
            .field("date", .datetime, .required)
            .field("duration_seconds", .int, .required)
            .field("calories_burned", .int, .required)
            .field("user_id", .uuid, .required, .references(User.schema, .id, onDelete: .cascade))
            .field("subcategory_id", .uuid, .required, .references(PhysicalActivitySubcategory.schema, .id, onDelete: .cascade))
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(PhysicalActivity.schema).delete()
    }
}
