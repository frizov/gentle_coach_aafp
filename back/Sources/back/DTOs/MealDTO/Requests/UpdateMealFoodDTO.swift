//
//  UpdateMealFoodDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct UpdateMealFoodDTO: Content {
    let quantityInUnits: Int?
    let quantityInGrams: Int?
}
