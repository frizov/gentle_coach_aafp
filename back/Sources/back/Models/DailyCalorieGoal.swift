//
//  DailyCalorieGoal.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent
import Vapor

final class DailyCalorieGoal: Model, Content, @unchecked Sendable {
    static let schema: String = "daily_calorie_goals"
    
    @ID(key: .id)
    var id: UUID?
    
    @Field(key: "name")
    var name: String
    
    @Field(key: "date")
    var date: Date
    
    @Field(key: "calorie_target")
    var calorieTarget: Int
    
    @Parent(key: "user_id")
    var user: User
    
    init() {}
    
    init(
        id: UUID? = nil,
        name: String,
        date: Date,
        calorieTarget: Int,
        userID: UUID
    ) {
        self.id = id
        self.name = name
        self.date = date
        self.calorieTarget = calorieTarget
        self.$user.id = userID
    }
}
