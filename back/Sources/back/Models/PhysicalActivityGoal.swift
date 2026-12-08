//
//  PhysicalActivityGoal.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent
import Vapor

final class PhysicalActivityGoal: Model, Content, @unchecked Sendable {
    static let schema: String = "physical_activity_goals"
    
    @ID(key: .id)
    var id: UUID?
    
    @Field(key: "name")
    var name: String
    
    @Field(key: "start_date")
    var startDate: Date
    
    @Field(key: "end_date")
    var endDate: Date
    
    @Field(key: "daily_target")
    var dailyTarget: Int
    
    @Field(key: "metric")
    var metric: String
    
    @Parent(key: "user_id")
    var user: User
    
    init() {}
    
    init(
        id: UUID? = nil,
        name: String,
        startDate: Date,
        endDate: Date,
        dailyTarget: Int,
        metric: String,
        userID: UUID
    ) {
        self.id = id
        self.name = name
        self.startDate = startDate
        self.endDate = endDate
        self.dailyTarget = dailyTarget
        self.metric = metric
        self.$user.id = userID
    }
}
