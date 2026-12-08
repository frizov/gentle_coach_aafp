//
//  CreateUserFoodPreference.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent

struct CreateUserFoodPreference: AsyncMigration {
    
    func prepare(on database: any Database) async throws {
        
        try await database.schema(UserFoodPreference.schema)
            .id()
            .field("user_id", .uuid, .required, .references(User.schema, .id, onDelete: .cascade))
            .field("food_preference_id", .uuid, .required, .references(FoodPreference.schema, .id, onDelete: .cascade))
            .unique(on: "user_id", "food_preference_id")
            .create()
    }
    
    func revert(on database: any Database) async throws {
        
        try await database.schema(UserFoodPreference.schema).delete()
    }
}
