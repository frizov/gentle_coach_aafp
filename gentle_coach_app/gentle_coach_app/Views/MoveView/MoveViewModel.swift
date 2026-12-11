//
//  MoveViewModel.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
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

@MainActor
@Observable
final class MoveViewModel {
    var categories: [PhysicalActivityCategoryResponseDTO] = []
    var subcategories: [PhysicalActivitySubcategoryResponseDTO] = []
    var activities: [PhysicalActivityResponseDTO] = []

    // Filters & Sorting
    var selectedCategoryID: UUID? = nil
    var selectedSubcategoryID: UUID? = nil
    var dateFilter: ActivityDateFilter = .today
    var durationFilter: ActivityDurationFilter = .all
    var calorieFilter: ActivityCalorieFilter = .all
    var sortOption: ActivitySortOption = .dateNewest

    var isLoading = false
    var isSaving = false
    var errorMessage: String?

    // MARK: - Session Reset

    func clearSessionData() {
        activities = []
        selectedCategoryID = nil
        selectedSubcategoryID = nil
        dateFilter = .today
        durationFilter = .all
        calorieFilter = .all
        sortOption = .dateNewest
        errorMessage = nil
    }

    // MARK: - Lookups

    var subcategoryByID: [UUID: PhysicalActivitySubcategoryResponseDTO] {
        Dictionary(uniqueKeysWithValues: subcategories.map { ($0.id, $0) })
    }

    var categoryByID: [UUID: PhysicalActivityCategoryResponseDTO] {
        Dictionary(uniqueKeysWithValues: categories.map { ($0.id, $0) })
    }

    func subcategories(for categoryID: UUID?) -> [PhysicalActivitySubcategoryResponseDTO] {
        guard let categoryID else { return subcategories }
        return subcategories.filter { $0.categoryID == categoryID }
    }

    var hasActiveSecondaryFilters: Bool {
        selectedCategoryID != nil ||
        selectedSubcategoryID != nil ||
        durationFilter != .all ||
        calorieFilter != .all
    }

    func resetSecondaryFilters() {
        selectedCategoryID = nil
        selectedSubcategoryID = nil
        durationFilter = .all
        calorieFilter = .all
    }

    // MARK: - Date-Scoped Summary (Top Card)

    private func matchesDateFilter(_ activity: PhysicalActivityResponseDTO) -> Bool {
        let calendar = Calendar.current
        let now = Date()

        switch dateFilter {
        case .all:
            return true
        case .today:
            return calendar.isDateInToday(activity.date)
        case .thisWeek:
            return calendar.isDate(activity.date, equalTo: now, toGranularity: .weekOfYear)
        case .thisMonth:
            return calendar.isDate(activity.date, equalTo: now, toGranularity: .month)
        }
    }

    var summaryActivities: [PhysicalActivityResponseDTO] {
        activities.filter { matchesDateFilter($0) }
    }

    var summaryMinutes: Int {
        summaryActivities.reduce(0) { $0 + $1.durationSeconds } / 60
    }

    var summaryCalories: Int {
        summaryActivities.reduce(0) { $0 + $1.caloriesBurned }
    }

    var summaryAverageZenGrade: Int? {
        let grades = summaryActivities.compactMap { subcategoryByID[$0.subcategoryID]?.zenGrade }
        guard !grades.isEmpty else { return nil }
        return grades.reduce(0, +) / grades.count
    }

    // MARK: - Filtered & Sorted Activities (History List)

    var filteredActivities: [PhysicalActivityResponseDTO] {
        let filtered = activities.filter { activity in
            guard matchesDateFilter(activity) else { return false }

            if let selectedCategoryID {
                guard subcategoryByID[activity.subcategoryID]?.categoryID == selectedCategoryID else {
                    return false
                }
            }

            if let selectedSubcategoryID {
                guard activity.subcategoryID == selectedSubcategoryID else {
                    return false
                }
            }

            let minutes = activity.durationSeconds / 60
            switch durationFilter {
            case .all:
                break
            case .under30:
                guard minutes < 30 else { return false }
            case .thirtyToSixty:
                guard (30...60).contains(minutes) else { return false }
            case .over60:
                guard minutes > 60 else { return false }
            }

            switch calorieFilter {
            case .all:
                break
            case .under150:
                guard activity.caloriesBurned < 150 else { return false }
            case .medium:
                guard (150...400).contains(activity.caloriesBurned) else { return false }
            case .over400:
                guard activity.caloriesBurned > 400 else { return false }
            }

            return true
        }

        switch sortOption {
        case .dateNewest:
            return filtered.sorted { $0.date > $1.date }
        case .dateOldest:
            return filtered.sorted { $0.date < $1.date }
        case .durationLongest:
            return filtered.sorted { $0.durationSeconds > $1.durationSeconds }
        case .caloriesHighest:
            return filtered.sorted { $0.caloriesBurned > $1.caloriesBurned }
        }
    }

    // MARK: - Calorie Calculation

    func calculateCalories(for subcategoryID: UUID?, durationMinutes: Int) -> Int {
        guard let subcategoryID, let sub = subcategoryByID[subcategoryID] else { return 0 }
        return max(0, (sub.calorieBurn * max(1, durationMinutes)) / 60)
    }

    // MARK: - Networking

    func loadAll(token: String?, repository: PhysicalActivityRepository) async {
        guard let token else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let fetchedCategories = repository.getCategories()
            async let fetchedSubcategories = repository.getSubcategories()
            async let fetchedActivities = repository.getActivities(token: token)

            let (cats, subs, acts) = try await (fetchedCategories, fetchedSubcategories, fetchedActivities)
            categories = cats
            subcategories = subs
            activities = acts
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func logActivity(
        name: String,
        date: Date,
        durationMinutes: Int,
        subcategoryID: UUID,
        token: String?,
        repository: PhysicalActivityRepository
    ) async -> Bool {
        guard let token else { return false }
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmedName.count >= 2 else {
            errorMessage = "Activity name must be at least 2 characters."
            return false
        }

        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let safeMinutes = max(1, durationMinutes)
        let calculatedCalories = calculateCalories(for: subcategoryID, durationMinutes: safeMinutes)

        let dto = CreatePhysicalActivityDTO(
            name: trimmedName,
            date: date,
            durationSeconds: safeMinutes * 60,
            caloriesBurned: calculatedCalories,
            subcategoryID: subcategoryID
        )

        do {
            let created = try await repository.createActivity(dto, token: token)
            activities.insert(created, at: 0)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
