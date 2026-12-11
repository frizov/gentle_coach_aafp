//
//  MoveAnalyticsData.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import Foundation
import SwiftUI

enum AnalyticsTimeframe: String, CaseIterable, Identifiable {
    case sevenDays = "7 Days"
    case thirtyDays = "30 Days"
    case allTime = "All Time"

    var id: String { rawValue }
}

enum BarChartMetric: String, CaseIterable, Identifiable {
    case calories = "Calories"
    case minutes = "Minutes"

    var id: String { rawValue }

    var unit: String {
        switch self {
        case .calories: return "kcal"
        case .minutes: return "min"
        }
    }
}

enum BarChartGrouping: String, CaseIterable, Identifiable {
    case daily = "Per Day"
    case weekly = "Per Week"

    var id: String { rawValue }
}

enum PerformanceTrendMetric: String, CaseIterable, Identifiable {
    case zenGrade = "Zen Grade"
    case intensity = "Burn Rate"
    case duration = "Session Length"

    var id: String { rawValue }

    var unit: String {
        switch self {
        case .zenGrade: return "/10"
        case .intensity: return "kcal/min"
        case .duration: return "min"
        }
    }
}

enum PieBreakdownMode: String, CaseIterable, Identifiable {
    case category = "Category"
    case activityType = "Activity Type"

    var id: String { rawValue }
}

struct ActivityBarPoint: Identifiable {
    let id = UUID()
    let date: Date
    let label: String
    let value: Int
}

struct PerformanceTrendPoint: Identifiable {
    let id = UUID()
    let date: Date
    let label: String
    let value: Double
}

struct ActivityShareSlice: Identifiable {
    let id = UUID()
    let name: String
    let count: Int
    let color: Color
}

extension MoveViewModel {
    static let chartPalette: [Color] = [
        .accentSaffron,
        .accentTerracotta,
        Color(red: 0.93, green: 0.75, blue: 0.42),
        Color(red: 0.78, green: 0.56, blue: 0.36),
        Color(red: 0.86, green: 0.44, blue: 0.32),
        Color(red: 0.65, green: 0.58, blue: 0.44)
    ]

    func activities(in timeframe: AnalyticsTimeframe) -> [PhysicalActivityResponseDTO] {
        let calendar = Calendar.current
        let now = Date()

        switch timeframe {
        case .sevenDays:
            guard let start = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now)) else {
                return activities
            }
            return activities.filter { $0.date >= start }
        case .thirtyDays:
            guard let start = calendar.date(byAdding: .day, value: -29, to: calendar.startOfDay(for: now)) else {
                return activities
            }
            return activities.filter { $0.date >= start }
        case .allTime:
            return activities
        }
    }

    func barChartPoints(
        timeframe: AnalyticsTimeframe,
        grouping: BarChartGrouping,
        metric: BarChartMetric
    ) -> [ActivityBarPoint] {
        let calendar = Calendar.current
        let scoped = activities(in: timeframe)

        let grouped = Dictionary(grouping: scoped) { activity -> Date in
            switch grouping {
            case .daily:
                return calendar.startOfDay(for: activity.date)
            case .weekly:
                return calendar.dateInterval(of: .weekOfYear, for: activity.date)?.start
                    ?? calendar.startOfDay(for: activity.date)
            }
        }

        let formatter = DateFormatter()
        formatter.dateFormat = grouping == .daily ? "MMM d" : "'Wk' MMM d"

        return grouped.keys.sorted().map { bucketDate in
            let items = grouped[bucketDate] ?? []
            let total: Int
            switch metric {
            case .calories:
                total = items.reduce(0) { $0 + $1.caloriesBurned }
            case .minutes:
                total = items.reduce(0) { $0 + $1.durationSeconds } / 60
            }
            return ActivityBarPoint(
                date: bucketDate,
                label: formatter.string(from: bucketDate),
                value: total
            )
        }
    }

    func performanceTrendPoints(
        timeframe: AnalyticsTimeframe,
        metric: PerformanceTrendMetric
    ) -> [PerformanceTrendPoint] {
        let calendar = Calendar.current
        let scoped = activities(in: timeframe)
        let groupedByDay = Dictionary(grouping: scoped) { calendar.startOfDay(for: $0.date) }

        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"

        return groupedByDay.keys.sorted().compactMap { day -> PerformanceTrendPoint? in
            let items = groupedByDay[day] ?? []
            guard !items.isEmpty else { return nil }

            let value: Double
            switch metric {
            case .zenGrade:
                let grades = items.compactMap { subcategoryByID[$0.subcategoryID]?.zenGrade }
                guard !grades.isEmpty else { return nil }
                value = Double(grades.reduce(0, +)) / Double(grades.count)
            case .intensity:
                let totalMinutes = Double(items.reduce(0) { $0 + $1.durationSeconds }) / 60.0
                let totalCalories = Double(items.reduce(0) { $0 + $1.caloriesBurned })
                value = totalMinutes > 0 ? (totalCalories / totalMinutes) : 0
            case .duration:
                let totalMinutes = Double(items.reduce(0) { $0 + $1.durationSeconds }) / 60.0
                value = totalMinutes / Double(items.count)
            }

            return PerformanceTrendPoint(
                date: day,
                label: formatter.string(from: day),
                value: value
            )
        }
    }

    func activityDistribution(
        timeframe: AnalyticsTimeframe,
        mode: PieBreakdownMode
    ) -> [ActivityShareSlice] {
        let scoped = activities(in: timeframe)

        let grouped = Dictionary(grouping: scoped) { activity -> String in
            let sub = subcategoryByID[activity.subcategoryID]
            switch mode {
            case .category:
                if let catID = sub?.categoryID, let catName = categoryByID[catID]?.name {
                    return catName
                }
                return "Other"
            case .activityType:
                return sub?.name ?? "Other"
            }
        }

        let sorted = grouped
            .map { (name: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count }

        return sorted.enumerated().map { index, item in
            ActivityShareSlice(
                name: item.name,
                count: item.count,
                color: Self.chartPalette[index % Self.chartPalette.count]
            )
        }
    }
}
