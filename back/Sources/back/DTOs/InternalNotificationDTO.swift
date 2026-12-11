//
//  InternalNotificationDTO.swift
//  back
//
//  Created by Filip Rizov on 11/12/2026.
//

import Vapor

struct InternalNotificationDTO: Content {
    let id: String
    let type: String          // "reminder", "encouragement", "milestone"
    let category: String      // "movement", "calories", "weight"
    let title: String
    let message: String
    let progressPercentage: Int?
}
