//
//  PlanEnumsFiltersWrapper.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation

enum PlanGoalCategory: String, CaseIterable, Identifiable {
    case movement = "Movement"
    case calories = "Calories"
    case weight = "Weight"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .movement: return "figure.walk"
        case .calories: return "flame"
        case .weight:   return "scalemass"
        }
    }
}

enum ActivityGoalMetric: String, CaseIterable, Identifiable {
    case minutes = "minutes"
    case calories = "kcal"
    case sessions = "sessions"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .minutes:  return "Minutes"
        case .calories: return "Calories (kcal)"
        case .sessions: return "Sessions"
        }
    }

    var shortUnit: String {
        switch self {
        case .minutes:  return "min"
        case .calories: return "kcal"
        case .sessions: return "sessions"
        }
    }

    var defaultTarget: Int {
        switch self {
        case .minutes:  return 30
        case .calories: return 300
        case .sessions: return 1
        }
    }

    var step: Int {
        switch self {
        case .minutes:  return 5
        case .calories: return 25
        case .sessions: return 1
        }
    }

    var range: ClosedRange<Int> {
        switch self {
        case .minutes:  return 5...300
        case .calories: return 50...3000
        case .sessions: return 1...10
        }
    }

    static func from(rawMetric: String) -> ActivityGoalMetric {
        let lower = rawMetric.lowercased()
        if lower.contains("cal") || lower.contains("kcal") {
            return .calories
        } else if lower.contains("session") {
            return .sessions
        } else {
            return .minutes
        }
    }
}

enum PlanGoalStatusFilter: String, CaseIterable, Identifiable {
    case all = "All Statuses"
    case active = "Active"
    case upcoming = "Upcoming"
    case completed = "Completed"

    var id: String { rawValue }
}

enum PlanGoalSortOption: String, CaseIterable, Identifiable {
    case newestFirst = "Newest First"
    case endingSoon = "Ending Soon"
    case highestProgress = "Highest Progress"

    var id: String { rawValue }
}

enum PlanGoalItem: Identifiable, Hashable {
    case movement(PhysicalActivityGoalResponseDTO)
    case calories(DailyCalorieGoalResponseDTO)
    case weight(WeightGoalResponseDTO)

    var id: String {
        switch self {
        case .movement(let g): return "movement-\(g.id.uuidString)"
        case .calories(let g): return "calories-\(g.id.uuidString)"
        case .weight(let g):   return "weight-\(g.id.uuidString)"
        }
    }

    var category: PlanGoalCategory {
        switch self {
        case .movement: return .movement
        case .calories: return .calories
        case .weight:   return .weight
        }
    }

    var name: String {
        switch self {
        case .movement(let g): return g.name
        case .calories(let g): return g.name
        case .weight(let g):   return g.name
        }
    }

    var startDate: Date {
        switch self {
        case .movement(let g): return g.startDate
        case .calories(let g): return g.date
        case .weight(let g):   return g.startDate
        }
    }

    var endDate: Date {
        switch self {
        case .movement(let g): return g.endDate
        case .calories(let g): return g.date
        case .weight(let g):   return g.endDate
        }
    }

    func status(relativeTo now: Date = .now) -> PlanGoalStatusFilter {
        let calendar = Calendar.current
        switch self {
        case .calories(let g):
            if calendar.isDate(g.date, inSameDayAs: now) { return .active }
            return g.date > now ? .upcoming : .completed
        case .movement(let g):
            let start = calendar.startOfDay(for: g.startDate)
            let end = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: g.endDate)) ?? g.endDate
            if now < start { return .upcoming }
            if now >= end { return .completed }
            return .active
        case .weight(let g):
            let start = calendar.startOfDay(for: g.startDate)
            let end = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: g.endDate)) ?? g.endDate
            if now < start { return .upcoming }
            if now >= end { return .completed }
            return .active
        }
    }
}
