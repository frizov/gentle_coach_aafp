//
//  InternalNotificationDTO.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation

struct InternalNotificationDTO: Codable, Identifiable, Hashable {
    let id: String
    let type: String          // "reminder", "encouragement", "milestone"
    let category: String      // "movement", "calories", "weight"
    let title: String
    let message: String
    let progressPercentage: Int?
}
