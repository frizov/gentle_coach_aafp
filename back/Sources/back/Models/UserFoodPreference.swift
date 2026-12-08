//
//  UserFoodPreference.swift
//  back
//
//  Created by Filip Rizov on 07/12/2026.
//

import Fluent
import Vapor

final class UserFoodPreference: Model, Content, @unchecked Sendable {
    static let schema: String = "user_food_preference"
    
    @ID(key: .id)
    var id: UUID?
    
    @Parent(key: "user_id")
    var user: User
    
    @Parent(key: "food_preference_id")
    var foodPreference: FoodPreference
    
    init() {}
    
    init(
        id: UUID? = nil,
        userID: UUID,
        foodPreferenceID: UUID
    ) {
        self.id = id
        self.$user.id = userID
        self.$foodPreference.id = foodPreferenceID
    }
}
