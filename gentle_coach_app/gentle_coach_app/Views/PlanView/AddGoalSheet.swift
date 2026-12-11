//
//  AddGoalSheet.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import SwiftUI

struct AddGoalSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(UserStore.self) private var userStore
    @Environment(PlanRepository.self) private var planRepository
    @Environment(PlanViewModel.self) private var viewModel

    let editingGoal: PlanGoalItem?

    @State private var selectedCategory: PlanGoalCategory
    @State private var name: String

    // Movement fields
    @State private var activityMetric: ActivityGoalMetric
    @State private var activityTarget: Int
    @State private var startDate: Date
    @State private var endDate: Date

    // Calorie fields
    @State private var calorieDate: Date
    @State private var calorieTarget: Int

    // Weight fields
    @State private var targetWeightKg: Int

    init(editingGoal: PlanGoalItem? = nil, currentWeightKg: Int? = nil) {
        self.editingGoal = editingGoal

        switch editingGoal {
        case .movement(let goal):
            _selectedCategory = State(initialValue: .movement)
            _name = State(initialValue: goal.name)
            _activityMetric = State(initialValue: ActivityGoalMetric.from(rawMetric: goal.metric))
            _activityTarget = State(initialValue: goal.dailyTarget)
            _startDate = State(initialValue: goal.startDate)
            _endDate = State(initialValue: goal.endDate)
            _calorieDate = State(initialValue: .now)
            _calorieTarget = State(initialValue: 2000)
            _targetWeightKg = State(initialValue: currentWeightKg ?? 70)

        case .calories(let goal):
            _selectedCategory = State(initialValue: .calories)
            _name = State(initialValue: goal.name)
            _activityMetric = State(initialValue: .minutes)
            _activityTarget = State(initialValue: 30)
            _startDate = State(initialValue: .now)
            _endDate = State(initialValue: Calendar.current.date(byAdding: .day, value: 14, to: .now) ?? .now)
            _calorieDate = State(initialValue: goal.date)
            _calorieTarget = State(initialValue: goal.calorieTarget)
            _targetWeightKg = State(initialValue: currentWeightKg ?? 70)

        case .weight(let goal):
            _selectedCategory = State(initialValue: .weight)
            _name = State(initialValue: goal.name)
            _activityMetric = State(initialValue: .minutes)
            _activityTarget = State(initialValue: 30)
            _startDate = State(initialValue: goal.startDate)
            _endDate = State(initialValue: goal.endDate)
            _calorieDate = State(initialValue: .now)
            _calorieTarget = State(initialValue: 2000)
            _targetWeightKg = State(initialValue: goal.weightKg)

        case nil:
            _selectedCategory = State(initialValue: .movement)
            _name = State(initialValue: "")
            _activityMetric = State(initialValue: .minutes)
            _activityTarget = State(initialValue: 30)
            _startDate = State(initialValue: .now)
            _endDate = State(initialValue: Calendar.current.date(byAdding: .day, value: 14, to: .now) ?? .now)
            _calorieDate = State(initialValue: .now)
            _calorieTarget = State(initialValue: 2000)
            _targetWeightKg = State(initialValue: currentWeightKg ?? 70)
        }
    }

    private var isFormValid: Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 && trimmed.count <= 255 && !viewModel.isSaving else {
            return false
        }
        switch selectedCategory {
        case .movement:
            return activityTarget >= 1 && endDate >= startDate
        case .calories:
            return (500...15000).contains(calorieTarget)
        case .weight:
            return viewModel.safeWeightRange.contains(targetWeightKg) && endDate >= startDate
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    if editingGoal == nil {
                        Picker("Goal Type", selection: $selectedCategory) {
                            ForEach(PlanGoalCategory.allCases) { category in
                                Text(category.rawValue).tag(category)
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    // Goal Name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Goal Name")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.primaryText.opacity(0.85))

                        TextField(placeholderForCategory, text: $name)
                            .padding(14)
                            .foregroundStyle(Color.primaryText)
                            .glassEffect(.regular, in: .rect(cornerRadius: 16))
                    }

                    // Category-specific controls
                    switch selectedCategory {
                    case .movement:
                        movementSection
                    case .calories:
                        caloriesSection
                    case .weight:
                        weightSection
                    }

                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(Color.primaryText)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .glassEffect(.regular.tint(.accentTerracotta), in: .rect(cornerRadius: 14))
                    }
                }
                .padding(24)
            }
            .bhutaneseOcherBackground()
            .navigationTitle(editingGoal == nil ? "New Goal" : "Edit Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.primaryText.opacity(0.8))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(editingGoal == nil ? "Save" : "Update") {
                        Task { await save() }
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(isFormValid ? Color.accentSaffron : Color.primaryText.opacity(0.35))
                    .disabled(!isFormValid)
                }
            }
            .onAppear {
                if editingGoal == nil, let current = viewModel.currentUserWeightKg {
                    targetWeightKg = min(viewModel.safeWeightRange.upperBound, max(viewModel.safeWeightRange.lowerBound, current))
                }
            }
        }
        .interactiveDismissDisabled()
    }

    private var placeholderForCategory: String {
        switch selectedCategory {
        case .movement: return "e.g., Daily Mindful Walk"
        case .calories: return "e.g., Balanced Nourishment"
        case .weight:   return "e.g., Steady Spring Balance"
        }
    }

    // MARK: - Movement Inputs

    private var movementSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Metric")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.primaryText.opacity(0.85))

                Picker("Metric", selection: $activityMetric) {
                    ForEach(ActivityGoalMetric.allCases) { metric in
                        Text(metric.displayName).tag(metric)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: activityMetric) { _, newMetric in
                    if editingGoal == nil {
                        activityTarget = newMetric.defaultTarget
                    }
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Daily Target")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.primaryText.opacity(0.85))

                Stepper(value: $activityTarget, in: activityMetric.range, step: activityMetric.step) {
                    Text("\(activityTarget) \(activityMetric.shortUnit) / day")
                        .font(.headline)
                        .foregroundStyle(Color.accentSaffron)
                }
                .padding(14)
                .glassEffect(.regular, in: .rect(cornerRadius: 16))
            }

            dateRangeSection
        }
    }

    // MARK: - Calorie Inputs

    private var caloriesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Daily Calorie Target")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.primaryText.opacity(0.85))

                Stepper(value: $calorieTarget, in: 500...15000, step: 50) {
                    Text("\(calorieTarget) kcal")
                        .font(.headline)
                        .foregroundStyle(Color.accentSaffron)
                }
                .padding(14)
                .glassEffect(.regular, in: .rect(cornerRadius: 16))
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Target Date")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.primaryText.opacity(0.85))

                DatePicker("Date", selection: $calorieDate, displayedComponents: .date)
                    .datePickerStyle(.compact)
                    .tint(Color.accentSaffron)
                    .padding(14)
                    .glassEffect(.regular, in: .rect(cornerRadius: 16))
            }
        }
    }

    // MARK: - Weight Inputs

    private var weightSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Target Weight")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.primaryText.opacity(0.85))

                    Spacer()

                    if let current = viewModel.currentUserWeightKg {
                        Text("Current: \(current) kg")
                            .font(.caption)
                            .foregroundStyle(Color.primaryText.opacity(0.65))
                    }
                }

                Stepper(value: $targetWeightKg, in: viewModel.safeWeightRange, step: 1) {
                    Text("\(targetWeightKg) kg")
                        .font(.headline)
                        .foregroundStyle(Color.accentSaffron)
                }
                .padding(14)
                .glassEffect(.regular, in: .rect(cornerRadius: 16))

                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "info.circle")
                        .font(.caption)
                        .foregroundStyle(Color.accentBrightJuniper)
                        .padding(.top, 2)

                    Text("Targets are scoped within ±10 kg of your profile weight. Consult a medical professional for larger weight fluctuations.")
                        .font(.caption)
                        .foregroundStyle(Color.primaryText.opacity(0.72))
                }
                .padding(.top, 2)
            }

            dateRangeSection
        }
    }

    private var dateRangeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                .tint(Color.accentSaffron)
                .padding(14)
                .glassEffect(.regular, in: .rect(cornerRadius: 16))
                .onChange(of: startDate) { _, newStart in
                    if endDate < newStart {
                        endDate = newStart
                    }
                }

            DatePicker("End Date", selection: $endDate, in: startDate..., displayedComponents: .date)
                .tint(Color.accentSaffron)
                .padding(14)
                .glassEffect(.regular, in: .rect(cornerRadius: 16))
        }
    }

    // MARK: - Submit

    private func save() async {
        let success: Bool
        switch selectedCategory {
        case .movement:
            let editID: UUID? = {
                if case .movement(let g) = editingGoal { return g.id }
                return nil
            }()
            success = await viewModel.saveMovementGoal(
                editingID: editID,
                name: name,
                startDate: startDate,
                endDate: endDate,
                dailyTarget: activityTarget,
                metric: activityMetric,
                token: userStore.token,
                repository: planRepository
            )

        case .calories:
            let editID: UUID? = {
                if case .calories(let g) = editingGoal { return g.id }
                return nil
            }()
            success = await viewModel.saveCalorieGoal(
                editingID: editID,
                name: name,
                date: calorieDate,
                calorieTarget: calorieTarget,
                token: userStore.token,
                repository: planRepository
            )

        case .weight:
            let editID: UUID? = {
                if case .weight(let g) = editingGoal { return g.id }
                return nil
            }()
            success = await viewModel.saveWeightGoal(
                editingID: editID,
                name: name,
                startDate: startDate,
                endDate: endDate,
                weightKg: targetWeightKg,
                token: userStore.token,
                repository: planRepository
            )
        }

        if success {
            dismiss()
        }
    }
}
