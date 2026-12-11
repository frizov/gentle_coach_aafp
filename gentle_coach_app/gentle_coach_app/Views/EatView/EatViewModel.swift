//
//  EatViewModel.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation
import Observation

@Observable
final class EatViewModel {
    var foodGroups: [FoodGroupResponseDTO] = []
    var foods: [FoodResponseDTO] = []
    var meals: [MealResponseDTO] = []

    var isLoading = false
    var isSaving = false
    var errorMessage: String?
    
    @MainActor
    func clearSessionData() {
        meals = []
        errorMessage = nil
        isLoading = false
        isSaving = false
        dateFilter = .today
        sortOption = .newestFirst
        resetSecondaryFilters()
    }

    // Filters & Sort
    var dateFilter: MealDateFilter = .today
    var sortOption: MealSortOption = .newestFirst
    var selectedMealType: MealTypeOption? = nil
    var selectedFoodGroupID: UUID? = nil
    var calorieFilter: MealCalorieFilter = .all
    var healthGradeFilter: MealHealthGradeFilter = .all

    // Lookup Dictionaries
    var foodGroupByID: [UUID: FoodGroupResponseDTO] {
        Dictionary(uniqueKeysWithValues: foodGroups.map { ($0.id, $0) })
    }

    var foodByID: [UUID: FoodResponseDTO] {
        Dictionary(uniqueKeysWithValues: foods.map { ($0.id, $0) })
    }

    func foods(in groupID: UUID?) -> [FoodResponseDTO] {
        let sorted = foods.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        guard let groupID else { return sorted }
        return sorted.filter { $0.foodGroupID == groupID }
    }

    // MARK: - Summary Metrics (Driven by Date Filter)

    var summaryMeals: [MealResponseDTO] {
        meals.filter { dateFilter.includes($0.date) }
    }

    var summaryCalories: Int {
        summaryMeals.reduce(0) { $0 + $1.totalCalories }
    }

    var summaryProteins: Int {
        summaryMeals.reduce(0) { $0 + $1.totalProteins }
    }

    var summaryFats: Int {
        summaryMeals.reduce(0) { $0 + $1.totalFats }
    }

    var summarySugars: Int {
        summaryMeals.reduce(0) { $0 + $1.totalSugars }
    }

    var summaryAverageHealthGrade: Int? {
        let grades = summaryMeals.compactMap(\.totalHealthGrade)
        guard !grades.isEmpty else { return nil }
        let avg = Double(grades.reduce(0, +)) / Double(grades.count)
        return min(5, max(1, Int(avg.rounded())))
    }

    // MARK: - Filtered & Sorted Meals

    var hasActiveSecondaryFilters: Bool {
        selectedMealType != nil ||
        selectedFoodGroupID != nil ||
        calorieFilter != .all ||
        healthGradeFilter != .all
    }

    func resetSecondaryFilters() {
        selectedMealType = nil
        selectedFoodGroupID = nil
        calorieFilter = .all
        healthGradeFilter = .all
    }

    var filteredMeals: [MealResponseDTO] {
        let foodLookup = foodByID

        let filtered = meals.filter { meal in
            guard dateFilter.includes(meal.date) else { return false }

            if let selectedMealType,
               meal.type.caseInsensitiveCompare(selectedMealType.rawValue) != .orderedSame {
                return false
            }

            if let selectedFoodGroupID {
                let hasGroupItem = meal.items.contains { item in
                    foodLookup[item.foodID]?.foodGroupID == selectedFoodGroupID
                }
                if !hasGroupItem { return false }
            }

            guard calorieFilter.matches(meal.totalCalories) else { return false }
            guard healthGradeFilter.matches(meal.totalHealthGrade) else { return false }

            return true
        }

        switch sortOption {
        case .newestFirst:
            return filtered.sorted { $0.date > $1.date }
        case .oldestFirst:
            return filtered.sorted { $0.date < $1.date }
        case .highestCalories:
            return filtered.sorted { $0.totalCalories > $1.totalCalories }
        case .highestProtein:
            return filtered.sorted { $0.totalProteins > $1.totalProteins }
        }
    }

    // MARK: - Draft Meal Calculation Helpers (Matches Backend Formula)

    func draftTotals(for items: [DraftMealFoodItem]) -> (calories: Int, proteins: Int, fats: Int, sugars: Int, healthGrade: Int?) {
        let calories = items.reduce(0) { $0 + $1.estimatedCalories }
        let proteins = items.reduce(0) { $0 + $1.estimatedProteins }
        let fats = items.reduce(0) { $0 + $1.estimatedFats }
        let sugars = items.reduce(0) { $0 + $1.estimatedSugars }

        let totalGrams = items.reduce(0) { $0 + $1.resolvedGrams }
        let grade: Int?
        if totalGrams > 0 {
            let weightedSum = items.reduce(0.0) { $0 + Double($1.healthGrade) * Double($1.resolvedGrams) }
            grade = min(5, max(1, Int((weightedSum / Double(totalGrams)).rounded())))
        } else {
            grade = nil
        }

        return (calories, proteins, fats, sugars, grade)
    }

    // MARK: - Networking

    @MainActor
    func loadAll(token: String?, repository: NutritionRepository) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let fetchedGroups = repository.fetchFoodGroups()
            async let fetchedFoods = repository.fetchFoods()

            let (groups, allFoods) = try await (fetchedGroups, fetchedFoods)
            self.foodGroups = groups.sorted { $0.name < $1.name }
            self.foods = allFoods

            if let token, !token.isEmpty {
                self.meals = try await repository.fetchMeals(token: token)
            }
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    @MainActor
    func logMeal(
        name: String,
        type: MealTypeOption,
        date: Date,
        draftItems: [DraftMealFoodItem],
        token: String?,
        repository: NutritionRepository
    ) async -> Bool {
        guard let token, !token.isEmpty else {
            errorMessage = "You must be signed in to log a meal."
            return false
        }

        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let dto = CreateMealDTO(
            name: trimmedName.isEmpty ? type.rawValue : trimmedName,
            type: type.rawValue,
            date: date,
            foods: draftItems.map { $0.toInputDTO() }
        )

        do {
            let created = try await repository.createMeal(dto: dto, token: token)
            meals.insert(created, at: 0)
            // Reload foods in case a custom food was created inline
            if draftItems.contains(where: { $0.customFood != nil }),
               let refreshedFoods = try? await repository.fetchFoods() {
                self.foods = refreshedFoods
            }
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    @MainActor
    func deleteMeal(_ meal: MealResponseDTO, token: String?, repository: NutritionRepository) async {
        guard let token, !token.isEmpty else { return }
        do {
            try await repository.deleteMeal(id: meal.id, token: token)
            meals.removeAll { $0.id == meal.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
