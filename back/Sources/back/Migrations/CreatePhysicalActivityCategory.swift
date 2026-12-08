//
//  CreatePhysicalActivityCategory.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent

struct CreatePhysicalActivityCategory: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(PhysicalActivityCategory.schema)
            .id()
            .field("name", .string, .required)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(PhysicalActivityCategory.schema).delete()
    }
}
