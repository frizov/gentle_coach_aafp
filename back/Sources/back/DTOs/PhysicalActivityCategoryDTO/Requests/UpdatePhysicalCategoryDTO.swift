//
//  UpdatePhysicalActivityCategoryDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Vapor
import Fluent

struct UpdatePhysicalActivityCategoryDTO: Content {
    let name: String?
}
