//
//  EatView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import SwiftUI

struct EatView: View {
    @Environment(UserStore.self) private var userStore
    @Environment(NutritionRepository.self) private var nutritionRepository
    @Environment(EatViewModel.self) private var viewModel

    @State private var isShowingAddSheet = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                TabHeaderView(title: "Eat")

                NutritionSummaryCard(
                    title: viewModel.dateFilter.summaryTitle,
                    mealCount: viewModel.summaryMeals.count,
                    calories: viewModel.summaryCalories,
                    proteins: viewModel.summaryProteins,
                    fats: viewModel.summaryFats,
                    sugars: viewModel.summarySugars,
                    healthGrade: viewModel.summaryAverageHealthGrade,
                    onLogTap: { isShowingAddSheet = true }
                )

                if let errorMessage = viewModel.errorMessage {
                    EatErrorBannerView(message: errorMessage)
                }

                MealsSectionHeader(viewModel: viewModel)

                MealsListSection(viewModel: viewModel)
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .coachTopBanner()
        .bhutaneseOcherBackground()
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await viewModel.loadAll(token: userStore.token, repository: nutritionRepository)
        }
        .refreshable {
            await viewModel.loadAll(token: userStore.token, repository: nutritionRepository)
        }
        .sheet(isPresented: $isShowingAddSheet) {
            AddMealSheet()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }
}

// MARK: - My Meals Header + Collapsible 2x3 Filters

private struct MealsSectionHeader: View {
    @Bindable var viewModel: EatViewModel
    @State private var isExpanded = false

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "fork.knife")
                    .font(.headline)
                    .foregroundStyle(Color.accentSaffron)

                Text("My meals (\(viewModel.filteredMeals.count))")
                    .font(.headline)
                    .foregroundStyle(Color.primaryText)

                Spacer()

                if viewModel.hasActiveSecondaryFilters {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            viewModel.resetSecondaryFilters()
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
                        (isExpanded || viewModel.hasActiveSecondaryFilters)
                        ? Color.accentSaffron
                        : Color.primaryText.opacity(0.9)
                    )
                    .padding(.horizontal, 13)
                    .padding(.vertical, 8)
                    .glassEffect(.regular, in: .capsule)
                    .overlay {
                        if isExpanded || viewModel.hasActiveSecondaryFilters {
                            Capsule()
                                .stroke(Color.accentSaffron.opacity(0.75), lineWidth: 1)
                        }
                    }
                }
                .buttonStyle(.plain)
            }

            if isExpanded {
                LazyVGrid(columns: columns, spacing: 10) {
                    // Row 1, Col 1: Date
                    Menu {
                        Picker("Date", selection: $viewModel.dateFilter) {
                            ForEach(MealDateFilter.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                    } label: {
                        MealFilterChipLabel(
                            title: viewModel.dateFilter == .all ? "Date" : viewModel.dateFilter.rawValue,
                            isActive: viewModel.dateFilter != .all
                        )
                    }

                    // Row 1, Col 2: Sort
                    Menu {
                        Picker("Sort By", selection: $viewModel.sortOption) {
                            ForEach(MealSortOption.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                    } label: {
                        MealFilterChipLabel(
                            title: viewModel.sortOption.rawValue,
                            leadingIcon: "arrow.up.arrow.down",
                            isActive: false
                        )
                    }

                    // Row 2, Col 1: Meal Type
                    Menu {
                        Button("All Meal Types") {
                            viewModel.selectedMealType = nil
                        }
                        ForEach(MealTypeOption.allCases) { type in
                            Button(type.rawValue) {
                                viewModel.selectedMealType = type
                            }
                        }
                    } label: {
                        MealFilterChipLabel(
                            title: viewModel.selectedMealType?.rawValue ?? "Meal Type",
                            isActive: viewModel.selectedMealType != nil
                        )
                    }

                    // Row 2, Col 2: Food Group
                    Menu {
                        Button("All Food Groups") {
                            viewModel.selectedFoodGroupID = nil
                        }
                        ForEach(viewModel.foodGroups) { group in
                            Button(group.name) {
                                viewModel.selectedFoodGroupID = group.id
                            }
                        }
                    } label: {
                        MealFilterChipLabel(
                            title: viewModel.selectedFoodGroupID.flatMap { viewModel.foodGroupByID[$0]?.name } ?? "Food Group",
                            isActive: viewModel.selectedFoodGroupID != nil
                        )
                    }

                    // Row 3, Col 1: Calories
                    Menu {
                        Picker("Calories", selection: $viewModel.calorieFilter) {
                            ForEach(MealCalorieFilter.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                    } label: {
                        MealFilterChipLabel(
                            title: viewModel.calorieFilter == .all ? "Calories" : viewModel.calorieFilter.rawValue,
                            isActive: viewModel.calorieFilter != .all
                        )
                    }

                    // Row 3, Col 2: Health Grade
                    Menu {
                        Picker("Health Grade", selection: $viewModel.healthGradeFilter) {
                            ForEach(MealHealthGradeFilter.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                    } label: {
                        MealFilterChipLabel(
                            title: viewModel.healthGradeFilter == .all ? "Health Grade" : viewModel.healthGradeFilter.rawValue,
                            isActive: viewModel.healthGradeFilter != .all
                        )
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

private struct MealFilterChipLabel: View {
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

// MARK: - Meals List

private struct MealsListSection: View {
    @Environment(UserStore.self) private var userStore
    @Environment(NutritionRepository.self) private var nutritionRepository
    let viewModel: EatViewModel

    var body: some View {
        if viewModel.isLoading && viewModel.meals.isEmpty {
            HStack {
                Spacer()
                ProgressView()
                    .tint(Color.accentSaffron)
                Spacer()
            }
            .padding(.vertical, 32)
        } else if viewModel.filteredMeals.isEmpty {
            VStack(spacing: 10) {
                Text(viewModel.meals.isEmpty ? "No meals yet" : "No matching meals")
                    .font(.headline)
                    .foregroundStyle(Color.primaryText)

                Text(
                    viewModel.meals.isEmpty
                    ? "Tap + Log above to record a nourishing breakfast, lunch, dinner, or snack."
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
                ForEach(viewModel.filteredMeals) { meal in
                    MealRowCard(meal: meal) {
                        await viewModel.deleteMeal(
                            meal,
                            token: userStore.token,
                            repository: nutritionRepository
                        )
                    }
                }
            }
        }
    }
}

private struct MealRowCard: View {
    let meal: MealResponseDTO
    let onDelete: () async -> Void

    @State private var isExpanded = false
    @State private var isDeleting = false

    private var itemsSummary: String {
        if meal.items.isEmpty { return "No ingredients listed" }
        return meal.items.map(\.foodName).joined(separator: ", ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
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

            if isExpanded {
                Divider()
                    .background(Color.white.opacity(0.12))

                if !meal.items.isEmpty {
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

                HStack {
                    Spacer()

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
                            Text(isDeleting ? "Deleting..." : "Delete Meal")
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
}
private struct EatErrorBannerView: View {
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
        EatView()
    }
    .environment(UserStore())
    .environment(NutritionRepository())
    .environment(EatViewModel())
    .preferredColorScheme(.dark)
}
