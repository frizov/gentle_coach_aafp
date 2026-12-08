//
//  PhysicalActivitySubcategory.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent
import Vapor

final class PhysicalActivitySubcategory: Model, Content, @unchecked Sendable {
    static let schema: String = "physical_activity_subcategories"
    
    @ID(key: .id)
    var id: UUID?
    
    @Field(key: "name")
    var name: String
    
    @Field(key: "zen_grade")
    var zenGrade: Int
    
    @Field(key: "calorie_burn")
    var calorieBurn: Int
    
    @Parent(key: "category_id")
    var category: PhysicalActivityCategory
    
    init() {}
    
    init(
        id: UUID? = nil,
        name: String,
        zenGrade: Int,
        calorieBurn: Int,
        categoryID: UUID
    ) {
        self.id = id
        self.name = name
        self.zenGrade = zenGrade
        self.calorieBurn = calorieBurn
        self.$category.id = categoryID
    }
}
