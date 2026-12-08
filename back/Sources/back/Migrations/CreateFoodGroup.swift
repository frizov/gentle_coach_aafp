//
//  CreateFoodGroup.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent

struct CreateFoodGroup: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(FoodGroup.schema)
            .id()
            .field("name", .string, .required)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(FoodGroup.schema).delete()
    }
}
