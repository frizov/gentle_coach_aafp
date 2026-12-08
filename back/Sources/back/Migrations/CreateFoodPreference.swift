//
//  CreateFoodPreference.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent

struct CreateFoodPreference: AsyncMigration {
    
    func prepare(on database: any Database) async throws {
        
        try await database.schema(FoodPreference.schema)
            .id()
            .field("name", .string, .required)
            .unique(on: "name")
            .create()
    }
    
    func revert(on database: any Database) async throws {
        
        try await database.schema(FoodPreference.schema).delete()
    }
}
