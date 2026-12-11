//
//  EatViewModelEnums.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation

enum MealTypeOption: String, CaseIterable, Identifiable {
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"
    case snack = "Snack"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.stars.fill"
        case .snack: return "leaf.fill"
        }
    }
}

enum MealDateFilter: String, CaseIterable, Identifiable {
    case today = "Today"
    case thisWeek = "This Week"
    case thisMonth = "This Month"
    case all = "All Time"

    var id: String { rawValue }

    var summaryTitle: String {
        switch self {
        case .today: return "Today's Nourishment"
        case .thisWeek: return "This Week's Nourishment"
        case .thisMonth: return "This Month's Nourishment"
        case .all: return "All-Time Nourishment"
        }
    }

    func includes(_ date: Date, now: Date = .now, calendar: Calendar = .current) -> Bool {
        switch self {
        case .today:
            return calendar.isDate(date, inSameDayAs: now)
        case .thisWeek:
            return calendar.isDate(date, equalTo: now, toGranularity: .weekOfYear)
        case .thisMonth:
            return calendar.isDate(date, equalTo: now, toGranularity: .month)
        case .all:
            return true
        }
    }
}

enum MealSortOption: String, CaseIterable, Identifiable {
    case newestFirst = "Newest First"
    case oldestFirst = "Oldest First"
    case highestCalories = "Highest Calories"
    case highestProtein = "Highest Protein"

    var id: String { rawValue }
}

enum MealCalorieFilter: String, CaseIterable, Identifiable {
    case all = "All Calories"
    case light = "Light (< 350 kcal)"
    case balanced = "Balanced (350–650)"
    case hearty = "Hearty (650+ kcal)"

    var id: String { rawValue }

    func matches(_ calories: Int) -> Bool {
        switch self {
        case .all: return true
        case .light: return calories < 350
        case .balanced: return (350...650).contains(calories)
        case .hearty: return calories > 650
        }
    }
}

enum MealHealthGradeFilter: String, CaseIterable, Identifiable {
    case all = "All Grades"
    case nourishing = "4–5 ★ Nourishing"
    case moderate = "3 ★ Balanced"
    case indulgent = "1–2 ★ Treat"

    var id: String { rawValue }

    func matches(_ grade: Int?) -> Bool {
        switch self {
        case .all: return true
        case .nourishing: return (grade ?? 0) >= 4
        case .moderate: return grade == 3
        case .indulgent: return (grade ?? 3) <= 2
        }
    }
}
