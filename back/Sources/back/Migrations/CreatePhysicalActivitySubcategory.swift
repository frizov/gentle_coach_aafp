//
//  CreatePhysicalActivitySubcategory.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent

struct CreatePhysicalActivitySubcategory: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(PhysicalActivitySubcategory.schema)
            .id()
            .field("name", .string, .required)
            .field("zen_grade", .int, .required)
            .field("calorie_burn", .int, .required)
            .field("category_id", .uuid, .required, .references(PhysicalActivityCategory.schema, .id, onDelete: .cascade))
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(PhysicalActivitySubcategory.schema).delete()
    }
}
