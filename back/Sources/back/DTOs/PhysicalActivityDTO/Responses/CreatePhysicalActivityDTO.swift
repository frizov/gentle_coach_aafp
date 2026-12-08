//
//  PhysicalActivityDTO.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

//
//  PhysicalActivityDTOs.swift
//  back
//

import Vapor
import Fluent

struct CreatePhysicalActivityDTO: Content, Validatable {
    let name: String
    let date: Date
    let durationSeconds: Int
    let caloriesBurned: Int
    let subcategoryID: UUID
    static func validations(_ validations: inout Validations) {
        validations.add("name", as: String.self, is: !.empty && .count(2...255))
        validations.add("durationSeconds", as: Int.self, is: .range(1...86400))
        validations.add("caloriesBurned", as: Int.self, is: .range(0...100000))
    }
}

extension CreatePhysicalActivityDTO {
    func toModel(userID: UUID) -> PhysicalActivity {
        return PhysicalActivity(
            name: name,
            date: date,
            durationSeconds: durationSeconds,
            caloriesBurned: caloriesBurned,
            userID: userID,
            subcategoryID: subcategoryID
        )
    }
}
