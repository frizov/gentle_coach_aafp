//
//  MoveViewModelEnums.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation

enum ActivityDateFilter: String, CaseIterable, Identifiable {
    case all = "All Dates"
    case today = "Today"
    case thisWeek = "This Week"
    case thisMonth = "This Month"

    var id: String { rawValue }

    var summaryTitle: String {
        switch self {
        case .all: return "All Movement"
        case .today: return "Today's Movement"
        case .thisWeek: return "This Week's Movement"
        case .thisMonth: return "This Month's Movement"
        }
    }
}

enum ActivityDurationFilter: String, CaseIterable, Identifiable {
    case all = "Any Duration"
    case under30 = "< 30 min"
    case thirtyToSixty = "30–60 min"
    case over60 = "60+ min"

    var id: String { rawValue }
}

enum ActivityCalorieFilter: String, CaseIterable, Identifiable {
    case all = "Any Calories"
    case under150 = "< 150 kcal"
    case medium = "150–400 kcal"
    case over400 = "400+ kcal"

    var id: String { rawValue }
}

enum ActivitySortOption: String, CaseIterable, Identifiable {
    case dateNewest = "Newest First"
    case dateOldest = "Oldest First"
    case durationLongest = "Longest Duration"
    case caloriesHighest = "Highest Calories"

    var id: String { rawValue }
}

