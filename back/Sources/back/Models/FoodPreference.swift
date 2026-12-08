//
//  FoodPreference.swift
//  back
//
//  Created by Filip Rizov on 07/12/2026.
//

import Fluent
import Vapor

final class FoodPreference: Model, Content, @unchecked Sendable {
    static let schema: String = "food_preferences"
    
    @ID(key: .id)
    var id: UUID?
    
    @Field(key: "name")
    var name: String
    
    @Siblings(through: UserFoodPreference.self,
              from: \.$foodPreference,
              to: \.$user)
    var users: [User]
    
    init() {}
    
    init(id: UUID? = nil, name: String) {
        self.id = id
        self.name = name
    }
}
