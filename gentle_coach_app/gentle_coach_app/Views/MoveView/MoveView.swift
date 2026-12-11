//
//  MoveView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import SwiftUI

struct MoveView: View {
    @Environment(UserStore.self) private var userStore
    @Environment(PhysicalActivityRepository.self) private var activityRepository
    @Environment(MoveViewModel.self) private var viewModel

    @State private var isShowingAddSheet = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                TabHeaderView(title: "Move")

                MovementSummaryCard(
                    title: viewModel.dateFilter.summaryTitle,
                    sessionCount: viewModel.summaryActivities.count,
                    minutes: viewModel.summaryMinutes,
                    calories: viewModel.summaryCalories,
                    zenGrade: viewModel.summaryAverageZenGrade,
                    onLogTap: { isShowingAddSheet = true }
                )

                if let errorMessage = viewModel.errorMessage {
                    ErrorBannerView(message: errorMessage)
                }

                ActivitiesSectionHeader(viewModel: viewModel)

                HistoryListSection(viewModel: viewModel)
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .coachTopBanner()
        .bhutaneseOcherBackground()
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await viewModel.loadAll(token: userStore.token, repository: activityRepository)
        }
        .refreshable {
            await viewModel.loadAll(token: userStore.token, repository: activityRepository)
        }
        .sheet(isPresented: $isShowingAddSheet) {
            AddActivitySheet()
                .presentationDetents([.fraction(0.85), .large])
                .presentationDragIndicator(.visible)
        }
    }
}

// MARK: - My Activities Header + Collapsible Filters

private struct ActivitiesSectionHeader: View {
    @Bindable var viewModel: MoveViewModel
    @State private var isExpanded = false

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "figure.walk")
                    .font(.headline)
                    .foregroundStyle(Color.accentSaffron)

                Text("My activities (\(viewModel.filteredActivities.count))")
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
                            ForEach(ActivityDateFilter.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                    } label: {
                        FilterGridButtonLabel(
                            title: viewModel.dateFilter == .all ? "Date" : viewModel.dateFilter.rawValue,
                            isActive: viewModel.dateFilter != .all
                        )
                    }

                    // Row 1, Col 2: Sort
                    Menu {
                        Picker("Sort By", selection: $viewModel.sortOption) {
                            ForEach(ActivitySortOption.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                    } label: {
                        FilterGridButtonLabel(
                            title: viewModel.sortOption.rawValue,
                            leadingIcon: "arrow.up.arrow.down",
                            isActive: false
                        )
                    }

                    // Row 2, Col 1: Category
                    Menu {
                        Button("All Categories") {
                            viewModel.selectedCategoryID = nil
                            viewModel.selectedSubcategoryID = nil
                        }
                        ForEach(viewModel.categories) { category in
                            Button(category.name) {
                                viewModel.selectedCategoryID = category.id
                                if let subID = viewModel.selectedSubcategoryID,
                                   viewModel.subcategoryByID[subID]?.categoryID != category.id {
                                    viewModel.selectedSubcategoryID = nil
                                }
                            }
                        }
                    } label: {
                        FilterGridButtonLabel(
                            title: viewModel.selectedCategoryID.flatMap { viewModel.categoryByID[$0]?.name } ?? "Category",
                            isActive: viewModel.selectedCategoryID != nil
                        )
                    }

                    // Row 2, Col 2: Type
                    Menu {
                        Button("All Types") {
                            viewModel.selectedSubcategoryID = nil
                        }
                        ForEach(viewModel.subcategories(for: viewModel.selectedCategoryID)) { sub in
                            Button(sub.name) {
                                viewModel.selectedSubcategoryID = sub.id
                            }
                        }
                    } label: {
                        FilterGridButtonLabel(
                            title: viewModel.selectedSubcategoryID.flatMap { viewModel.subcategoryByID[$0]?.name } ?? "Type",
                            isActive: viewModel.selectedSubcategoryID != nil
                        )
                    }

                    // Row 3, Col 1: Duration
                    Menu {
                        Picker("Duration", selection: $viewModel.durationFilter) {
                            ForEach(ActivityDurationFilter.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                    } label: {
                        FilterGridButtonLabel(
                            title: viewModel.durationFilter == .all ? "Duration" : viewModel.durationFilter.rawValue,
                            isActive: viewModel.durationFilter != .all
                        )
                    }

                    // Row 3, Col 2: Calories
                    Menu {
                        Picker("Calories", selection: $viewModel.calorieFilter) {
                            ForEach(ActivityCalorieFilter.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                    } label: {
                        FilterGridButtonLabel(
                            title: viewModel.calorieFilter == .all ? "Calories" : viewModel.calorieFilter.rawValue,
                            isActive: viewModel.calorieFilter != .all
                        )
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

private struct FilterGridButtonLabel: View {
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

// MARK: - Activities List

private struct HistoryListSection: View {
    @Environment(UserStore.self) private var userStore
    @Environment(PhysicalActivityRepository.self) private var activityRepository
    let viewModel: MoveViewModel

    var body: some View {
        if viewModel.isLoading && viewModel.activities.isEmpty {
            HStack {
                Spacer()
                ProgressView()
                    .tint(Color.accentSaffron)
                Spacer()
            }
            .padding(.vertical, 32)
        } else if viewModel.filteredActivities.isEmpty {
            VStack(spacing: 10) {
                Text(viewModel.activities.isEmpty ? "No activities yet" : "No matching activities")
                    .font(.headline)
                    .foregroundStyle(Color.primaryText)

                Text(
                    viewModel.activities.isEmpty
                    ? "Tap + Log above to record a gentle walk, stretch, or workout."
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
                ForEach(viewModel.filteredActivities) { activity in
                    let subcategory = viewModel.subcategoryByID[activity.subcategoryID]
                    let category = subcategory.flatMap { viewModel.categoryByID[$0.categoryID] }
                    ActivityRowCard(
                        activity: activity,
                        category: category,
                        subcategory: subcategory
                    ) {
                        await viewModel.deleteActivity(
                            activity,
                            token: userStore.token,
                            repository: activityRepository
                        )
                    }
                }
            }
        }
    }
}

private struct ActivityRowCard: View {
    let activity: PhysicalActivityResponseDTO
    let category: PhysicalActivityCategoryResponseDTO?
    let subcategory: PhysicalActivitySubcategoryResponseDTO?
    let onDelete: () async -> Void

    @State private var isExpanded = false
    @State private var isDeleting = false

    private var collapsedSubtitle: String {
        var parts: [String] = []
        if let category { parts.append(category.name) }
        if let subcategory { parts.append(subcategory.name) }
        parts.append(activity.date.formatted(date: .abbreviated, time: .shortened))
        return parts.joined(separator: " • ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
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
                Text(collapsedSubtitle)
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

                VStack(alignment: .leading, spacing: 6) {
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
                            Text(isDeleting ? "Deleting..." : "Delete Activity")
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

private struct ErrorBannerView: View {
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
        MoveView()
    }
    .environment(UserStore())
    .environment(PhysicalActivityRepository())
    .environment(MoveViewModel())
    .preferredColorScheme(.dark)
}
