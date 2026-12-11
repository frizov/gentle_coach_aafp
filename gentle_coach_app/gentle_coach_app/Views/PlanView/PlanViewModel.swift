//
//  PlanViewModel.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class PlanViewModel {
    var weightGoals: [WeightGoalResponseDTO] = []
    var calorieGoals: [DailyCalorieGoalResponseDTO] = []
    var activityGoals: [PhysicalActivityGoalResponseDTO] = []
    var currentUserWeightKg: Int? = nil

    // Local baseline weight per WeightGoal ID (no backend schema change required)
    private var baselineWeightByGoalID: [UUID: Int] = [:]
    private let baselineStorageKey = "gentle_coach.weight_goal_baselines"

    // Three Filter Chips (matching Eat & Move)
    var selectedCategory: PlanGoalCategory? = nil
    var statusFilter: PlanGoalStatusFilter = .all
    var sortOption: PlanGoalSortOption = .newestFirst

    var isLoading = false
    var isSaving = false
    var errorMessage: String?

    init() {
        loadSavedBaselines()
    }

    func clearSessionData() {
        weightGoals = []
        calorieGoals = []
        activityGoals = []
        currentUserWeightKg = nil
        selectedCategory = nil
        statusFilter = .all
        sortOption = .newestFirst
        errorMessage = nil
    }

    // MARK: - Baseline Weight Persistence

    private func loadSavedBaselines() {
        guard let raw = UserDefaults.standard.dictionary(forKey: baselineStorageKey) as? [String: Int] else {
            return
        }
        var parsed: [UUID: Int] = [:]
        for (key, value) in raw {
            if let uuid = UUID(uuidString: key) {
                parsed[uuid] = value
            }
        }
        baselineWeightByGoalID = parsed
    }

    private func saveBaselineWeight(_ weightKg: Int, for goalID: UUID) {
        baselineWeightByGoalID[goalID] = weightKg
        var serialized: [String: Int] = [:]
        for (uuid, value) in baselineWeightByGoalID {
            serialized[uuid.uuidString] = value
        }
        UserDefaults.standard.set(serialized, forKey: baselineStorageKey)
    }

    private func removeBaselineWeight(for goalID: UUID) {
        baselineWeightByGoalID.removeValue(forKey: goalID)
        var serialized: [String: Int] = [:]
        for (uuid, value) in baselineWeightByGoalID {
            serialized[uuid.uuidString] = value
        }
        UserDefaults.standard.set(serialized, forKey: baselineStorageKey)
    }

    private func ensureBaselinesForLoadedGoals() {
        guard let currentWeight = currentUserWeightKg else { return }
        for goal in weightGoals where baselineWeightByGoalID[goal.id] == nil {
            saveBaselineWeight(currentWeight, for: goal.id)
        }
    }

    // MARK: - Safe Weight Picker Bounds (±10 kg around profile weight)

    var safeWeightRange: ClosedRange<Int> {
        guard let base = currentUserWeightKg, base > 0 else {
            return 40...180
        }
        let lower = max(35, base - 10)
        let upper = min(250, base + 10)
        return lower...upper
    }

    // MARK: - Unified List & Filter State

    var allGoals: [PlanGoalItem] {
        activityGoals.map { .movement($0) }
        + calorieGoals.map { .calories($0) }
        + weightGoals.map { .weight($0) }
    }

    var hasActiveFilters: Bool {
        selectedCategory != nil || statusFilter != .all
    }

    func resetFilters() {
        selectedCategory = nil
        statusFilter = .all
    }

    func filteredGoals(
        activities: [PhysicalActivityResponseDTO],
        meals: [MealResponseDTO]
    ) -> [PlanGoalItem] {
        let now = Date()
        let filtered = allGoals.filter { item in
            if let selectedCategory, item.category != selectedCategory {
                return false
            }
            if statusFilter != .all, status(for: item, activities: activities, meals: meals, now: now) != statusFilter {
                return false
            }
            return true
        }

        switch sortOption {
        case .newestFirst:
            return filtered.sorted { $0.startDate > $1.startDate }
        case .endingSoon:
            return filtered.sorted { $0.endDate < $1.endDate }
        case .highestProgress:
            return filtered.sorted {
                progress(for: $0, activities: activities, meals: meals).fraction >
                progress(for: $1, activities: activities, meals: meals).fraction
            }
        }
    }

    // MARK: - Live Progress & Status Evaluation

    struct GoalProgress {
        let fraction: Double          // 0.0 ... 1.0
        let primaryText: String       // e.g. "25 / 30 min today" or "77 kg → 75 kg"
        let secondaryText: String     // e.g. "83%" or "50% • 22d left"
    }

    func timelineSummary(for goal: WeightGoalResponseDTO, now: Date = .now) -> String {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: goal.startDate)
        let end = calendar.startOfDay(for: goal.endDate)
        let today = calendar.startOfDay(for: now)

        let totalDays = max(1, calendar.dateComponents([.day], from: start, to: end).day ?? 1)
        let elapsedRaw = calendar.dateComponents([.day], from: start, to: today).day ?? 0
        let elapsed = min(totalDays, max(0, elapsedRaw))
        let remaining = max(0, calendar.dateComponents([.day], from: today, to: end).day ?? 0)
        let remainingLabel = remaining == 0 ? "Target day" : "\(remaining)d left"
        return "Day \(elapsed)/\(totalDays) (\(remainingLabel))"
    }

    func startingWeight(for goal: WeightGoalResponseDTO) -> Int? {
        baselineWeightByGoalID[goal.id] ?? currentUserWeightKg
    }

    func progress(
        for item: PlanGoalItem,
        activities: [PhysicalActivityResponseDTO],
        meals: [MealResponseDTO],
        now: Date = .now
    ) -> GoalProgress {
        let calendar = Calendar.current

        switch item {
        case .movement(let goal):
            let metric = ActivityGoalMetric.from(rawMetric: goal.metric)
            let todayActivities = activities.filter { calendar.isDate($0.date, inSameDayAs: now) }

            let current: Int
            switch metric {
            case .minutes:
                current = todayActivities.reduce(0) { $0 + $1.durationSeconds } / 60
            case .calories:
                current = todayActivities.reduce(0) { $0 + $1.caloriesBurned }
            case .sessions:
                current = todayActivities.count
            }

            let target = max(1, goal.dailyTarget)
            let fraction = min(1.0, Double(current) / Double(target))
            let pct = Int((fraction * 100).rounded())
            return GoalProgress(
                fraction: fraction,
                primaryText: "\(current) / \(target) \(metric.shortUnit) today",
                secondaryText: "\(pct)%"
            )

        case .calories(let goal):
            let dayMeals = meals.filter { calendar.isDate($0.date, inSameDayAs: goal.date) }
            let current = dayMeals.reduce(0) { $0 + $1.totalCalories }
            let target = max(1, goal.calorieTarget)
            let fraction = min(1.0, Double(current) / Double(target))
            let pct = Int((fraction * 100).rounded())
            return GoalProgress(
                fraction: fraction,
                primaryText: "\(current) / \(target) kcal",
                secondaryText: "\(pct)%"
            )

        case .weight(let goal):
            let target = goal.weightKg
            let remaining = max(0, calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: goal.endDate)).day ?? 0)
            let remainingLabel = remaining == 0 ? "Target day" : "\(remaining)d left"

            guard let current = currentUserWeightKg else {
                return GoalProgress(
                    fraction: 0.0,
                    primaryText: "Target \(target) kg",
                    secondaryText: remainingLabel
                )
            }

            let start = baselineWeightByGoalID[goal.id] ?? current
            let fraction: Double

            if start == target {
                fraction = current == target ? 1.0 : 0.0
            } else if target < start {
                // Weight loss goal
                if current <= target {
                    fraction = 1.0
                } else {
                    let moved = Double(start - current)
                    let total = Double(start - target)
                    fraction = min(1.0, max(0.0, moved / total))
                }
            } else {
                // Weight gain goal
                if current >= target {
                    fraction = 1.0
                } else {
                    let moved = Double(current - start)
                    let total = Double(target - start)
                    fraction = min(1.0, max(0.0, moved / total))
                }
            }

            let pct = Int((fraction * 100).rounded())
            return GoalProgress(
                fraction: fraction,
                primaryText: "\(current) kg → \(target) kg",
                secondaryText: "\(pct)% • \(remainingLabel)"
            )
        }
    }

    func status(
        for item: PlanGoalItem,
        activities: [PhysicalActivityResponseDTO],
        meals: [MealResponseDTO],
        now: Date = .now
    ) -> PlanGoalStatusFilter {
        let baseStatus = item.status(relativeTo: now)
        if baseStatus == .active {
            let currentProgress = progress(for: item, activities: activities, meals: meals, now: now)
            if currentProgress.fraction >= 1.0 {
                return .completed
            }
        }
        return baseStatus
    }

    // MARK: - Top Summary Card Helpers

    func activeGoalsCount(
        activities: [PhysicalActivityResponseDTO],
        meals: [MealResponseDTO]
    ) -> Int {
        let now = Date()
        return allGoals.filter { status(for: $0, activities: activities, meals: meals, now: now) == .active }.count
    }

    func activeMovementSummary(activities: [PhysicalActivityResponseDTO]) -> String? {
        let now = Date()
        guard let goal = activityGoals.first(where: { status(for: .movement($0), activities: activities, meals: [], now: now) == .active }) else {
            return nil
        }
        return progress(for: .movement(goal), activities: activities, meals: []).primaryText
    }

    func activeCalorieSummary(meals: [MealResponseDTO]) -> String? {
        let now = Date()
        guard let goal = calorieGoals.first(where: { status(for: .calories($0), activities: [], meals: meals, now: now) == .active }) else {
            return nil
        }
        return progress(for: .calories(goal), activities: [], meals: meals).primaryText
    }

    func activeWeightSummary() -> String? {
        let now = Date()
        guard let goal = weightGoals.first(where: { status(for: .weight($0), activities: [], meals: [], now: now) == .active }) else {
            return nil
        }
        if let current = currentUserWeightKg {
            return "\(current) → \(goal.weightKg) kg"
        }
        return "\(goal.weightKg) kg"
    }

    // MARK: - Networking

    func loadAll(
        token: String?,
        planRepository: PlanRepository,
        userRepository: UserRepository
    ) async {
        guard let token, !token.isEmpty else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let fetchedWeight = planRepository.fetchWeightGoals(token: token)
            async let fetchedCalories = planRepository.fetchCalorieGoals(token: token)
            async let fetchedActivity = planRepository.fetchActivityGoals(token: token)
            async let fetchedProfile = userRepository.getProfile(token: token)

            let (wGoals, cGoals, aGoals, profile) = try await (
                fetchedWeight,
                fetchedCalories,
                fetchedActivity,
                fetchedProfile
            )
            self.weightGoals = wGoals
            self.calorieGoals = cGoals
            self.activityGoals = aGoals
            if let profile {
                self.currentUserWeightKg = profile.weight
            }
            ensureBaselinesForLoadedGoals()
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    func refreshProfileWeight(token: String?, userRepository: UserRepository) async {
        guard let token, !token.isEmpty else { return }
        if let profile = await userRepository.getProfile(token: token) {
            self.currentUserWeightKg = profile.weight
            ensureBaselinesForLoadedGoals()
        }
    }

    // MARK: - Create & Update

    func saveMovementGoal(
        editingID: UUID?,
        name: String,
        startDate: Date,
        endDate: Date,
        dailyTarget: Int,
        metric: ActivityGoalMetric,
        token: String?,
        repository: PlanRepository
    ) async -> Bool {
        guard let token, !token.isEmpty else { return false }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        do {
            if let editingID {
                let updated = try await repository.updateActivityGoal(
                    id: editingID,
                    dto: UpdatePhysicalActivityGoalDTO(
                        name: trimmed,
                        startDate: startDate,
                        endDate: endDate,
                        dailyTarget: dailyTarget,
                        metric: metric.rawValue
                    ),
                    token: token
                )
                if let idx = activityGoals.firstIndex(where: { $0.id == editingID }) {
                    activityGoals[idx] = updated
                }
            } else {
                let created = try await repository.createActivityGoal(
                    CreatePhysicalActivityGoalDTO(
                        name: trimmed,
                        startDate: startDate,
                        endDate: endDate,
                        dailyTarget: dailyTarget,
                        metric: metric.rawValue
                    ),
                    token: token
                )
                activityGoals.insert(created, at: 0)
            }
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func saveCalorieGoal(
        editingID: UUID?,
        name: String,
        date: Date,
        calorieTarget: Int,
        token: String?,
        repository: PlanRepository
    ) async -> Bool {
        guard let token, !token.isEmpty else { return false }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        do {
            if let editingID {
                let updated = try await repository.updateCalorieGoal(
                    id: editingID,
                    dto: UpdateDailyCalorieGoalDTO(
                        name: trimmed,
                        date: date,
                        calorieTarget: calorieTarget
                    ),
                    token: token
                )
                if let idx = calorieGoals.firstIndex(where: { $0.id == editingID }) {
                    calorieGoals[idx] = updated
                }
            } else {
                let created = try await repository.createCalorieGoal(
                    CreateDailyCalorieGoalDTO(
                        name: trimmed,
                        date: date,
                        calorieTarget: calorieTarget
                    ),
                    token: token
                )
                calorieGoals.insert(created, at: 0)
            }
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func saveWeightGoal(
        editingID: UUID?,
        name: String,
        startDate: Date,
        endDate: Date,
        weightKg: Int,
        token: String?,
        repository: PlanRepository
    ) async -> Bool {
        guard let token, !token.isEmpty else { return false }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        do {
            if let editingID {
                let updated = try await repository.updateWeightGoal(
                    id: editingID,
                    dto: UpdateWeightGoalDTO(
                        name: trimmed,
                        startDate: startDate,
                        endDate: endDate,
                        weightKg: weightKg
                    ),
                    token: token
                )
                if let idx = weightGoals.firstIndex(where: { $0.id == editingID }) {
                    weightGoals[idx] = updated
                }
                if baselineWeightByGoalID[updated.id] == nil, let current = currentUserWeightKg {
                    saveBaselineWeight(current, for: updated.id)
                }
            } else {
                let created = try await repository.createWeightGoal(
                    CreateWeightGoalDTO(
                        name: trimmed,
                        startDate: startDate,
                        endDate: endDate,
                        weightKg: weightKg
                    ),
                    token: token
                )
                weightGoals.insert(created, at: 0)
                if let current = currentUserWeightKg {
                    saveBaselineWeight(current, for: created.id)
                }
            }
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: - Delete

    func deleteGoal(_ item: PlanGoalItem, token: String?, repository: PlanRepository) async {
        guard let token, !token.isEmpty else { return }
        do {
            switch item {
            case .movement(let g):
                try await repository.deleteActivityGoal(id: g.id, token: token)
                activityGoals.removeAll { $0.id == g.id }
            case .calories(let g):
                try await repository.deleteCalorieGoal(id: g.id, token: token)
                calorieGoals.removeAll { $0.id == g.id }
            case .weight(let g):
                try await repository.deleteWeightGoal(id: g.id, token: token)
                weightGoals.removeAll { $0.id == g.id }
                removeBaselineWeight(for: g.id)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
