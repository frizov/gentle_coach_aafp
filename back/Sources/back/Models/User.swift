//
//  User.swift
//  back
//
//  Created by Filip Rizov on 07/12/2026.
//

import Fluent
import Vapor

final class User: Model, Content, @unchecked Sendable {
    static let schema: String = "users"
    
    @ID(key: .id)
    var id: UUID?
    
    @Field(key: "first_name")
    var firstName: String
    
    @Field(key: "last_name")
    var lastName: String
    
    @Field(key: "password")
    var password: String
    
    @Field(key: "email")
    var email: String
    
    @Field(key: "birth_date")
    var birthDate: Date
    
    @Field(key: "sex")
    var sex: String
    
    @Field(key: "height_cm")
    var height: Int
    
    @Field(key: "weight_kg")
    var weight: Int
    
    @Field(key: "account_status")
    var accountStatus: Bool
    
    @Field(key: "created_at")
    var createdAt: Date
    /*
    @Children(for: \.$user)
    var meals: [Meal]
    
    @Children(for: \.$user)
    var physicalActivities: [PhysicalActivity]
    
    @Children(for: \.$user)
    var weightGoals: [WeightGoal]
    
    @Children(for: \.$user)
    var physicalActivityGoals: [PhysicalActivityGoal]
    
    @Children(for: \.$user)
    var dailyCalorieGoals: [DailyCalorieGoal]
    */
    @Siblings(through: UserFoodPreference.self,
              from: \.$user,
              to: \.$foodPreference)
    var foodPreferences: [FoodPreference]
    
    init() {}
    
    init(
        id: UUID? = nil,
        firstName: String,
        lastName: String,
        password: String,
        email: String,
        birthDate: Date,
        sex: String,
        height: Int,
        weight: Int,
        accountStatus: Bool = true,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.firstName = firstName
        self.lastName = lastName
        self.password = password
        self.email = email
        self.birthDate = birthDate
        self.sex = sex
        self.height = height
        self.weight = weight
        self.accountStatus = accountStatus
        self.createdAt = createdAt
    }
}
