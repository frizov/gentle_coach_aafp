//
//  Meal.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent
import Vapor

final class Meal: Model, Content, @unchecked Sendable {
    static let schema: String = "meals"
    
    @ID(key: .id)
    var id: UUID?
    
    @Field(key: "name")
    var name: String
    
    @Field(key: "type")
    var type: String
    
    @Field(key: "date")
    var date: Date
    
    @Parent(key: "user_id")
    var user: User
    
    @Siblings(through: MealFood.self, from: \.$meal, to: \.$food)
    var foods: [Food]
    
    init() {}
    
    init(
        id: UUID? = nil,
        name: String,
        type: String,
        date: Date,
        userID: UUID
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.date = date
        self.$user.id = userID
    }
}
