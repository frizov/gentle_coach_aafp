//
//  PlanView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import SwiftUI

struct PlanView: View {
    @Environment(UserStore.self) private var userStore
    @Environment(UserRepository.self) private var userRepository
    @Environment(PlanRepository.self) private var planRepository
    @Environment(PlanViewModel.self) private var viewModel
    @Environment(MoveViewModel.self) private var moveViewModel
    @Environment(PhysicalActivityRepository.self) private var activityRepository
    @Environment(EatViewModel.self) private var eatViewModel
    @Environment(NutritionRepository.self) private var nutritionRepository

    @State private var isShowingAddSheet = false
    @State private var editingGoal: PlanGoalItem? = nil

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                TabHeaderView(title: "Plan")

                PlanSummaryCard(
                    activeCount: viewModel.activeGoalsCount(
                        activities: moveViewModel.activities,
                        meals: eatViewModel.meals
                    ),
                    movementSummary: viewModel.activeMovementSummary(activities: moveViewModel.activities),
                    calorieSummary: viewModel.activeCalorieSummary(meals: eatViewModel.meals),
                    weightSummary: viewModel.activeWeightSummary(),
                    onNewGoalTap: { isShowingAddSheet = true }
                )

                if let errorMessage = viewModel.errorMessage {
                    PlanErrorBannerView(message: errorMessage)
                }

                GoalsSectionHeader(viewModel: viewModel)

                GoalsListSection(
                    viewModel: viewModel,
                    activities: moveViewModel.activities,
                    meals: eatViewModel.meals,
                    onEdit: { goal in
                        editingGoal = goal
                    }
                )
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .coachTopBanner()
        .bhutaneseOcherBackground()
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await loadEverything()
        }
        .onAppear {
            Task {
                await viewModel.refreshProfileWeight(
                    token: userStore.token,
                    userRepository: userRepository
                )
            }
        }
        .refreshable {
            await loadEverything()
        }
        .sheet(isPresented: $isShowingAddSheet) {
            AddGoalSheet(currentWeightKg: viewModel.currentUserWeightKg)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingGoal) { goal in
            AddGoalSheet(editingGoal: goal, currentWeightKg: viewModel.currentUserWeightKg)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }

    private func loadEverything() async {
        await viewModel.loadAll(
            token: userStore.token,
            planRepository: planRepository,
            userRepository: userRepository
        )
        if moveViewModel.activities.isEmpty {
            await moveViewModel.loadAll(token: userStore.token, repository: activityRepository)
        }
        if eatViewModel.meals.isEmpty {
            await eatViewModel.loadAll(token: userStore.token, repository: nutritionRepository)
        }
    }
}

// MARK: - My Goals Header + Three Filter Chips

private struct GoalsSectionHeader: View {
    @Bindable var viewModel: PlanViewModel
    @State private var isExpanded = false

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "target")
                    .font(.headline)
                    .foregroundStyle(Color.accentSaffron)

                Text("My goals (\(viewModel.allGoals.count))")
                    .font(.headline)
                    .foregroundStyle(Color.primaryText)

                Spacer()

                if viewModel.hasActiveFilters {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            viewModel.resetFilters()
                        }
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.accentSaffron)
                            .padding(8)
                            .glassEffect(.regular, in: .circle)
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        isExpanded.toggle()
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                        Text("Filters")
                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(.caption2)
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(
                        (isExpanded || viewModel.hasActiveFilters)
                        ? Color.accentSaffron
                        : Color.primaryText.opacity(0.9)
                    )
                    .padding(.horizontal, 13)
                    .padding(.vertical, 8)
                    .glassEffect(.regular, in: .capsule)
                    .overlay {
                        if isExpanded || viewModel.hasActiveFilters {
                            Capsule()
                                .stroke(Color.accentSaffron.opacity(0.75), lineWidth: 1)
                        }
                    }
                }
                .buttonStyle(.plain)
            }

            if isExpanded {
                LazyVGrid(columns: columns, spacing: 10) {
                    // Chip 1: Goal Type
                    Menu {
                        Button("All Types") {
                            viewModel.selectedCategory = nil
                        }
                        ForEach(PlanGoalCategory.allCases) { category in
                            Button(category.rawValue) {
                                viewModel.selectedCategory = category
                            }
                        }
                    } label: {
                        PlanFilterChipLabel(
                            title: viewModel.selectedCategory?.rawValue ?? "Goal Type",
                            isActive: viewModel.selectedCategory != nil
                        )
                    }

                    // Chip 2: Status
                    Menu {
                        Picker("Status", selection: $viewModel.statusFilter) {
                            ForEach(PlanGoalStatusFilter.allCases) { status in
                                Text(status.rawValue).tag(status)
                            }
                        }
                    } label: {
                        PlanFilterChipLabel(
                            title: viewModel.statusFilter == .all ? "Status" : viewModel.statusFilter.rawValue,
                            isActive: viewModel.statusFilter != .all
                        )
                    }

                    // Chip 3: Sort
                    Menu {
                        Picker("Sort By", selection: $viewModel.sortOption) {
                            ForEach(PlanGoalSortOption.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                    } label: {
                        PlanFilterChipLabel(
                            title: viewModel.sortOption.rawValue,
                            leadingIcon: "arrow.up.arrow.down",
                            isActive: false
                        )
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

private struct PlanFilterChipLabel: View {
    let title: String
    var leadingIcon: String? = nil
    let isActive: Bool

    var body: some View {
        HStack(spacing: 6) {
            if let leadingIcon {
                Image(systemName: leadingIcon)
                    .font(.caption)
            }

            Text(title)
                .lineLimit(1)

            Spacer(minLength: 4)

            Image(systemName: "chevron.down")
                .font(.caption2)
        }
        .font(.subheadline.weight(isActive ? .semibold : .medium))
        .foregroundStyle(isActive ? Color.accentSaffron : Color.primaryText.opacity(0.9))
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .glassEffect(.regular, in: .capsule)
        .overlay {
            if isActive {
                Capsule()
                    .stroke(Color.accentSaffron.opacity(0.75), lineWidth: 1)
            }
        }
    }
}

// MARK: - Goals List

private struct GoalsListSection: View {
    @Environment(UserStore.self) private var userStore
    @Environment(PlanRepository.self) private var planRepository
    let viewModel: PlanViewModel
    let activities: [PhysicalActivityResponseDTO]
    let meals: [MealResponseDTO]
    let onEdit: (PlanGoalItem) -> Void

    var body: some View {
        let items = viewModel.filteredGoals(activities: activities, meals: meals)

        if viewModel.isLoading && viewModel.allGoals.isEmpty {
            HStack {
                Spacer()
                ProgressView()
                    .tint(Color.accentSaffron)
                Spacer()
            }
            .padding(.vertical, 32)
        } else if items.isEmpty {
            VStack(spacing: 10) {
                Text(viewModel.allGoals.isEmpty ? "No goals yet" : "No matching goals")
                    .font(.headline)
                    .foregroundStyle(Color.primaryText)

                Text(
                    viewModel.allGoals.isEmpty
                    ? "Tap + New Goal above to set a gentle movement, calorie, or weight target."
                    : "Try adjusting or resetting your filters above."
                )
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.primaryText.opacity(0.65))
            }
            .frame(maxWidth: .infinity)
            .padding(24)
            .glassEffect(.regular, in: .rect(cornerRadius: 22))
        } else {
            VStack(spacing: 12) {
                ForEach(items) { item in
                    let progress = viewModel.progress(for: item, activities: activities, meals: meals)
                    let status = viewModel.status(for: item, activities: activities, meals: meals)
                    GoalRowCard(
                        item: item,
                        status: status,
                        progress: progress,
                        viewModel: viewModel,
                        onEdit: { onEdit(item) },
                        onDelete: {
                            await viewModel.deleteGoal(
                                item,
                                token: userStore.token,
                                repository: planRepository
                            )
                        }
                    )
                }
            }
        }
    }
}

private struct GoalRowCard: View {
    let item: PlanGoalItem
    let status: PlanGoalStatusFilter
    let progress: PlanViewModel.GoalProgress
    let viewModel: PlanViewModel
    let onEdit: () -> Void
    let onDelete: () async -> Void

    @State private var isExpanded = false
    @State private var isDeleting = false

    private var badgeColor: Color {
        status == .completed ? Color.accentBrightJuniper : Color.accentSaffron
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: item.category.iconName)
                    .font(.subheadline)
                    .foregroundStyle(Color.accentSaffron)

                Text(item.name)
                    .font(.headline)
                    .foregroundStyle(Color.primaryText)

                Spacer()

                Text(item.category.rawValue)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.primaryText.opacity(0.85))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.10), in: Capsule())

                Text(status.rawValue)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(badgeColor)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(badgeColor.opacity(0.16), in: Capsule())
            }

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.10))
                        .frame(height: 6)

                    Capsule()
                        .fill(badgeColor)
                        .frame(width: max(6, geo.size.width * progress.fraction), height: 6)
                }
            }
            .frame(height: 6)

            HStack(spacing: 12) {
                Text(progress.primaryText)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color.primaryText.opacity(0.88))

                Spacer()

                Text(progress.secondaryText)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(badgeColor)

                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.accentBrightJuniper)
            }

            if isExpanded {
                Divider()
                    .background(Color.white.opacity(0.12))

                VStack(alignment: .leading, spacing: 6) {
                    detailLines
                }

                HStack(spacing: 10) {
                    Spacer()

                    Button(action: onEdit) {
                        HStack(spacing: 5) {
                            Image(systemName: "pencil")
                            Text("Edit")
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.primaryText)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .glassEffect(.regular.tint(.accentSaffron), in: .capsule)
                    }
                    .buttonStyle(.plain)

                    Button {
                        guard !isDeleting else { return }
                        isDeleting = true
                        Task {
                            await onDelete()
                            isDeleting = false
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "trash")
                            Text(isDeleting ? "Deleting..." : "Delete Goal")
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.primaryText)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .glassEffect(.regular.tint(.accentLavender), in: .capsule)
                    }
                    .buttonStyle(.plain)
                    .disabled(isDeleting)
                }
                .padding(.top, 2)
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

    @ViewBuilder
    private var detailLines: some View {
        switch item {
        case .movement(let goal):
            let metric = ActivityGoalMetric.from(rawMetric: goal.metric)
            Text("Target: \(goal.dailyTarget) \(metric.shortUnit) per day")
                .font(.caption.weight(.medium))
                .foregroundStyle(Color.primaryText)
            Text("Starts: \(goal.startDate.formatted(date: .abbreviated, time: .omitted))")
                .font(.caption)
                .foregroundStyle(Color.primaryText.opacity(0.75))
            Text("Ends: \(goal.endDate.formatted(date: .abbreviated, time: .omitted))")
                .font(.caption)
                .foregroundStyle(Color.primaryText.opacity(0.75))

        case .calories(let goal):
            Text("Target: \(goal.calorieTarget) kcal")
                .font(.caption.weight(.medium))
                .foregroundStyle(Color.primaryText)
            Text("Date: \(goal.date.formatted(date: .abbreviated, time: .omitted))")
                .font(.caption)
                .foregroundStyle(Color.primaryText.opacity(0.75))

        case .weight(let goal):
            if let startWeight = viewModel.startingWeight(for: goal) {
                Text("Starting Weight: \(startWeight) kg")
                    .font(.caption)
                    .foregroundStyle(Color.primaryText.opacity(0.75))
            }
            if let currentWeight = viewModel.currentUserWeightKg {
                Text("Current Weight: \(currentWeight) kg • Target: \(goal.weightKg) kg")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color.primaryText)
            } else {
                Text("Target Weight: \(goal.weightKg) kg")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color.primaryText)
            }
            Text("Timeline: \(viewModel.timelineSummary(for: goal))")
                .font(.caption)
                .foregroundStyle(Color.primaryText.opacity(0.75))
            Text("Window: \(goal.startDate.formatted(date: .abbreviated, time: .omitted)) – \(goal.endDate.formatted(date: .abbreviated, time: .omitted))")
                .font(.caption)
                .foregroundStyle(Color.primaryText.opacity(0.75))
        }
    }
}

private struct PlanErrorBannerView: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.footnote)
            .foregroundStyle(Color.primaryText)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .glassEffect(.regular.tint(.accentTerracotta), in: .rect(cornerRadius: 14))
    }
}

#Preview {
    NavigationStack {
        PlanView()
    }
    .environment(UserStore())
    .environment(UserRepository())
    .environment(PlanRepository())
    .environment(PlanViewModel())
    .environment(MoveViewModel())
    .environment(PhysicalActivityRepository())
    .environment(EatViewModel())
    .environment(NutritionRepository())
    .preferredColorScheme(.dark)
}
