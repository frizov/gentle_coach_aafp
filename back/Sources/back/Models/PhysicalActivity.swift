//
//  PhysicalActivity.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent
import Vapor

final class PhysicalActivity: Model, Content, @unchecked Sendable {
    static let schema: String = "physical_activities"
    
    @ID(key: .id)
    var id: UUID?
    
    @Field(key: "name")
    var name: String
    
    @Field(key: "date")
    var date: Date
    
    @Field(key: "duration_seconds")
    var durationSeconds: Int
    
    @Field(key: "calories_burned")
    var caloriesBurned: Int
    
    @Parent(key: "user_id")
    var user: User
    
    @Parent(key: "subcategory_id")
    var subcategory: PhysicalActivitySubcategory
    
    init() {}
    
    init(
        id: UUID? = nil,
        name: String,
        date: Date,
        durationSeconds: Int,
        caloriesBurned: Int,
        userID: UUID,
        subcategoryID: UUID
    ) {
        self.id = id
        self.name = name
        self.date = date
        self.durationSeconds = durationSeconds
        self.caloriesBurned = caloriesBurned
        self.$user.id = userID
        self.$subcategory.id = subcategoryID
    }
}
