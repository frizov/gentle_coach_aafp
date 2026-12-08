//
//  WeightGoal.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent
import Vapor

final class WeightGoal: Model, Content, @unchecked Sendable {
    static let schema: String = "weight_goals"
    
    @ID(key: .id)
    var id: UUID?
    
    @Field(key: "name")
    var name: String
    
    @Field(key: "start_date")
    var startDate: Date
    
    @Field(key: "end_date")
    var endDate: Date
    
    @Field(key: "weight_kg")
    var weightKg: Int
    
    @Parent(key: "user_id")
    var user: User
    
    init() {}
    
    init(
        id: UUID? = nil,
        name: String,
        startDate: Date,
        endDate: Date,
        weightKg: Int,
        userID: UUID
    ) {
        self.id = id
        self.name = name
        self.startDate = startDate
        self.endDate = endDate
        self.weightKg = weightKg
        self.$user.id = userID
    }
}
