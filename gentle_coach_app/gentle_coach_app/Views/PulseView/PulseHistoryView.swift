//
//  PulseHistoryView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import SwiftUI

enum PulseHistoryScope: String, CaseIterable, Identifiable {
    case all = "All"
    case meals = "Meals"
    case activities = "Activities"

    var id: String { rawValue }
}

private enum PulseHistoryEntry: Identifiable {
    case meal(MealResponseDTO)
    case activity(PhysicalActivityResponseDTO)

    var id: String {
        switch self {
        case .meal(let m): return "meal-\(m.id.uuidString)"
        case .activity(let a): return "activity-\(a.id.uuidString)"
        }
    }

    var date: Date {
        switch self {
        case .meal(let m): return m.date
        case .activity(let a): return a.date
        }
    }
}

struct PulseHistoryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(EatViewModel.self) private var eatViewModel
    @Environment(MoveViewModel.self) private var moveViewModel

    @State private var scope: PulseHistoryScope = .all
    @State private var timeframe: AnalyticsTimeframe = .thirtyDays

    private var entries: [PulseHistoryEntry] {
        let calendar = Calendar.current
        let now = Date()

        func isWithinTimeframe(_ date: Date) -> Bool {
            switch timeframe {
            case .sevenDays:
                guard let start = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now)) else {
                    return true
                }
                return date >= start
            case .thirtyDays:
                guard let start = calendar.date(byAdding: .day, value: -29, to: calendar.startOfDay(for: now)) else {
                    return true
                }
                return date >= start
            case .allTime:
                return true
            }
        }

        var combined: [PulseHistoryEntry] = []

        if scope == .all || scope == .meals {
            combined += eatViewModel.meals
                .filter { isWithinTimeframe($0.date) }
                .map { .meal($0) }
        }

        if scope == .all || scope == .activities {
            combined += moveViewModel.activities
                .filter { isWithinTimeframe($0.date) }
                .map { .activity($0) }
        }

        return combined.sorted { $0.date > $1.date }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                headerBar

                Picker("Scope", selection: $scope) {
                    ForEach(PulseHistoryScope.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.segmented)

                Picker("Timeframe", selection: $timeframe) {
                    ForEach(AnalyticsTimeframe.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.segmented)

                if entries.isEmpty {
                    emptyStateCard
                } else {
                    VStack(spacing: 12) {
                        ForEach(entries) { entry in
                            switch entry {
                            case .meal(let meal):
                                HistoryMealCard(meal: meal)
                            case .activity(let activity):
                                let subcategory = moveViewModel.subcategoryByID[activity.subcategoryID]
                                let category = subcategory.flatMap { moveViewModel.categoryByID[$0.categoryID] }
                                HistoryActivityCard(
                                    activity: activity,
                                    category: category,
                                    subcategory: subcategory
                                )
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .coachTopBanner()
        .bhutaneseOcherBackground()
        .toolbar(.hidden, for: .navigationBar)
    }

    private var headerBar: some View {
        HStack(spacing: 12) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.accentSaffron)
                    .padding(10)
                    .glassEffect(.regular, in: .circle)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text("History")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.primaryText)

                Text("\(entries.count) recorded \(entries.count == 1 ? "entry" : "entries")")
                    .font(.caption)
                    .foregroundStyle(Color.primaryText.opacity(0.65))
            }

            Spacer()
        }
    }

    private var emptyStateCard: some View {
        VStack(spacing: 10) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.title)
                .foregroundStyle(Color.accentSaffron)

            Text("No entries in this period")
                .font(.headline)
                .foregroundStyle(Color.primaryText)

            Text("Log a meal or physical activity to see your timeline build up here.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.primaryText.opacity(0.65))
        }
        .frame(maxWidth: .infinity)
        .padding(28)
        .glassEffect(.regular, in: .rect(cornerRadius: 24))
    }
}

// MARK: - Meal Timeline Card

private struct HistoryMealCard: View {
    let meal: MealResponseDTO
    @State private var isExpanded = false

    private var itemsSummary: String {
        if meal.items.isEmpty { return "No ingredients listed" }
        return meal.items.map(\.foodName).joined(separator: ", ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "fork.knife")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.accentBrightJuniper)
                    .frame(width: 26, height: 26)
                    .background(Color.accentBrightJuniper.opacity(0.18), in: Circle())

                Text(meal.name)
                    .font(.headline)
                    .foregroundStyle(Color.primaryText)

                Spacer()

                Text(meal.type)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.primaryText.opacity(0.85))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.10), in: Capsule())

                if let grade = meal.totalHealthGrade {
                    Text("\(grade)/5 ★")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.accentSaffron)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(Color.accentSaffron.opacity(0.16), in: Capsule())
                }
            }

            Text("\(itemsSummary) • \(meal.date.formatted(date: .abbreviated, time: .shortened))")
                .font(.caption)
                .foregroundStyle(Color.primaryText.opacity(0.65))
                .lineLimit(isExpanded ? nil : 1)

            HStack(spacing: 14) {
                Label("\(meal.totalCalories) kcal", systemImage: "flame")
                Text("P \(meal.totalProteins)g")
                Text("F \(meal.totalFats)g")
                Text("S \(meal.totalSugars)g")

                Spacer()

                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.accentBrightJuniper)
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(Color.primaryText.opacity(0.88))

            if isExpanded && !meal.items.isEmpty {
                Divider()
                    .background(Color.white.opacity(0.12))

                VStack(alignment: .leading, spacing: 6) {
                    ForEach(meal.items) { item in
                        HStack {
                            Text(item.foodName)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(Color.primaryText)
                            Text("(\(item.quantityInGrams)g)")
                                .font(.caption2)
                                .foregroundStyle(Color.primaryText.opacity(0.6))
                            Spacer()
                            Text("\(item.calories) kcal • \(item.proteins)g P")
                                .font(.caption2)
                                .foregroundStyle(Color.accentSaffron)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .glassEffect(.regular, in: .rect(cornerRadius: 20))
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.2)) {
                isExpanded.toggle()
            }
        }
    }
}

// MARK: - Activity Timeline Card

private struct HistoryActivityCard: View {
    let activity: PhysicalActivityResponseDTO
    let category: PhysicalActivityCategoryResponseDTO?
    let subcategory: PhysicalActivitySubcategoryResponseDTO?
    @State private var isExpanded = false

    private var subtitle: String {
        var parts: [String] = []
        if let category { parts.append(category.name) }
        if let subcategory { parts.append(subcategory.name) }
        parts.append(activity.date.formatted(date: .abbreviated, time: .shortened))
        return parts.joined(separator: " • ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "figure.walk")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.accentSaffron)
                    .frame(width: 26, height: 26)
                    .background(Color.accentSaffron.opacity(0.18), in: Circle())

                Text(activity.name)
                    .font(.headline)
                    .foregroundStyle(Color.primaryText)

                Spacer()

                if let zenGrade = subcategory?.zenGrade {
                    Text("Zen \(zenGrade)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.accentSaffron)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(Color.accentSaffron.opacity(0.16), in: Capsule())
                }
            }

            if !isExpanded {
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(Color.primaryText.opacity(0.65))
                    .lineLimit(1)
            }

            HStack(spacing: 16) {
                Label("\(activity.durationSeconds / 60) min", systemImage: "clock")
                Label("\(activity.caloriesBurned) kcal", systemImage: "flame")

                Spacer()

                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.accentBrightJuniper)
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(Color.primaryText.opacity(0.88))

            if isExpanded {
                Divider()
                    .background(Color.white.opacity(0.12))

                VStack(alignment: .leading, spacing: 4) {
                    if let category {
                        Text(category.name)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(Color.primaryText)
                    }
                    if let subcategory {
                        Text(subcategory.name)
                            .font(.caption)
                            .foregroundStyle(Color.primaryText.opacity(0.85))
                    }
                    Text(activity.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption)
                        .foregroundStyle(Color.primaryText.opacity(0.65))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .glassEffect(.regular, in: .rect(cornerRadius: 20))
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.2)) {
                isExpanded.toggle()
            }
        }
    }
}

#Preview {
    NavigationStack {
        PulseHistoryView()
    }
    .environment(EatViewModel())
    .environment(MoveViewModel())
    .preferredColorScheme(.dark)
}
