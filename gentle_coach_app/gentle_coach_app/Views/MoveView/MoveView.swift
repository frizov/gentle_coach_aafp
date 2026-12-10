//
//  MoveView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import SwiftUI

struct MoveView: View {
    @Environment(UserStore.self) private var userStore
    @State private var viewModel = MoveViewModel()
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
                
                HistoryFilterBar(viewModel: viewModel)
                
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
            await viewModel.loadAll(token: userStore.token)
        }
        .refreshable {
            await viewModel.loadAll(token: userStore.token)
        }
        .sheet(isPresented: $isShowingAddSheet) {
            AddActivitySheet(viewModel: viewModel)
                .presentationDetents([.fraction(0.85), .large])
                .presentationDragIndicator(.visible)
        }
    }
}

// MARK: - Dynamic Summary Card

private struct MovementSummaryCard: View {
    let title: String
    let sessionCount: Int
    let minutes: Int
    let calories: Int
    let zenGrade: Int?
    let onLogTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(Color.primaryText)

                    Text("\(sessionCount) session\(sessionCount == 1 ? "" : "s") logged")
                        .font(.caption)
                        .foregroundStyle(Color.primaryText.opacity(0.65))
                }

                Spacer()

                Button(action: onLogTap) {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                        Text("Log")
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.accentSaffron)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .glassEffect(.regular, in: .capsule)
                    .overlay {
                        Capsule()
                            .stroke(Color.accentSaffron.opacity(0.75), lineWidth: 1)
                    }
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 12) {
                MovementStatPill(value: "\(minutes)", unit: "min", label: "Active", icon: "clock.fill")
                MovementStatPill(value: "\(calories)", unit: "kcal", label: "Burned", icon: "flame.fill")
                MovementStatPill(value: zenGrade.map { "\($0)" } ?? "—", unit: "/10", label: "Zen Grade", icon: "sparkles")
            }
        }
        .padding(20)
        .glassEffect(.regular, in: .rect(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.accentSaffron.opacity(0.35), lineWidth: 1)
        }
    }
}

private struct MovementStatPill: View {
    let value: String
    let unit: String
    let label: String
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                    .foregroundStyle(Color.accentSaffron)
                Text(label)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(Color.primaryText.opacity(0.65))
            }

            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.primaryText)
                Text(unit)
                    .font(.caption2)
                    .foregroundStyle(Color.primaryText.opacity(0.6))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

// MARK: - History Filter & Sort Bar

private struct HistoryFilterBar: View {
    @Bindable var viewModel: MoveViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Top Row: Title (+ small reset icon if secondary filters active) + Date + Sort
            HStack(spacing: 6) {
                Text("History (\(viewModel.filteredActivities.count))")
                    .font(.headline)
                    .foregroundStyle(Color.primaryText)
                    .fixedSize()

                if viewModel.hasActiveSecondaryFilters {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            viewModel.resetSecondaryFilters()
                        }
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.accentSaffron)
                            .padding(6)
                            .glassEffect(.regular, in: .circle)
                    }
                    .buttonStyle(.plain)
                }

                Spacer(minLength: 4)

                Menu {
                    Picker("Date", selection: $viewModel.dateFilter) {
                        ForEach(ActivityDateFilter.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                } label: {
                    FilterChipLabel(
                        title: viewModel.dateFilter == .all ? "Date" : viewModel.dateFilter.rawValue,
                        isActive: viewModel.dateFilter != .all
                    )
                }
                .fixedSize()

                Menu {
                    Picker("Sort By", selection: $viewModel.sortOption) {
                        ForEach(ActivitySortOption.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.arrow.down")
                        Text(viewModel.sortOption.rawValue)
                    }
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color.primaryText.opacity(0.85))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .glassEffect(.regular, in: .capsule)
                }
                .fixedSize()
            }

            // Bottom Row: Always exactly 4 filters (Category, Type, Duration, Calories)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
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
                        FilterChipLabel(
                            title: viewModel.selectedCategoryID.flatMap { viewModel.categoryByID[$0]?.name } ?? "Category",
                            isActive: viewModel.selectedCategoryID != nil
                        )
                    }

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
                        FilterChipLabel(
                            title: viewModel.selectedSubcategoryID.flatMap { viewModel.subcategoryByID[$0]?.name } ?? "Type",
                            isActive: viewModel.selectedSubcategoryID != nil
                        )
                    }

                    Menu {
                        Picker("Duration", selection: $viewModel.durationFilter) {
                            ForEach(ActivityDurationFilter.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                    } label: {
                        FilterChipLabel(
                            title: viewModel.durationFilter == .all ? "Duration" : viewModel.durationFilter.rawValue,
                            isActive: viewModel.durationFilter != .all
                        )
                    }

                    Menu {
                        Picker("Calories", selection: $viewModel.calorieFilter) {
                            ForEach(ActivityCalorieFilter.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                    } label: {
                        FilterChipLabel(
                            title: viewModel.calorieFilter == .all ? "Calories" : viewModel.calorieFilter.rawValue,
                            isActive: viewModel.calorieFilter != .all
                        )
                    }
                }
                .padding(.horizontal, 24)
            }
            .padding(.horizontal, -24)
        }
    }
}

private struct FilterChipLabel: View {
    let title: String
    let isActive: Bool

    var body: some View {
        HStack(spacing: 4) {
            Text(title)
            Image(systemName: "chevron.down")
                .font(.caption2)
        }
        .font(.caption.weight(isActive ? .semibold : .regular))
        .foregroundStyle(isActive ? Color.accentSaffron : Color.primaryText.opacity(0.85))
        .padding(.horizontal, 11)
        .padding(.vertical, 7)
        .glassEffect(.regular, in: .capsule)
        .overlay {
            if isActive {
                Capsule()
                    .stroke(Color.accentSaffron.opacity(0.85), lineWidth: 1)
            }
        }
    }
}

// MARK: - Activities List

private struct HistoryListSection: View {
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
                    ActivityRowCard(activity: activity, category: category, subcategory: subcategory)
                }
            }
        }
    }
}

private struct ActivityRowCard: View {
    let activity: PhysicalActivityResponseDTO
    let category: PhysicalActivityCategoryResponseDTO?
    let subcategory: PhysicalActivitySubcategoryResponseDTO?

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

            HStack(spacing: 6) {
                if let category {
                    Text(category.name)
                }
                if let subcategory {
                    Text("• \(subcategory.name)")
                }
                Text("• \(activity.date.formatted(date: .abbreviated, time: .shortened))")
            }
            .font(.caption)
            .foregroundStyle(Color.primaryText.opacity(0.65))
            .lineLimit(1)

            HStack(spacing: 16) {
                Label("\(activity.durationSeconds / 60) min", systemImage: "clock")
                Label("\(activity.caloriesBurned) kcal", systemImage: "flame")
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(Color.primaryText.opacity(0.88))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .glassEffect(.regular, in: .rect(cornerRadius: 20))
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

// MARK: - Add Activity Sheet

private struct AddActivitySheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(UserStore.self) private var userStore

    let viewModel: MoveViewModel

    @State private var name: String = ""
    @State private var selectedCategoryID: UUID?
    @State private var selectedSubcategoryID: UUID?
    @State private var date: Date = .now
    @State private var durationMinutes: Int = 30

    private var availableSubcategories: [PhysicalActivitySubcategoryResponseDTO] {
        viewModel.subcategories(for: selectedCategoryID)
    }

    private var selectedSubcategory: PhysicalActivitySubcategoryResponseDTO? {
        guard let selectedSubcategoryID else { return nil }
        return viewModel.subcategoryByID[selectedSubcategoryID]
    }

    private var estimatedCalories: Int {
        viewModel.calculateCalories(for: selectedSubcategoryID, durationMinutes: durationMinutes)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if !viewModel.categories.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Category")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.primaryText.opacity(0.7))

                            Picker("Category", selection: $selectedCategoryID) {
                                ForEach(viewModel.categories) { category in
                                    Text(category.name).tag(Optional(category.id))
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Activity Type")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.primaryText.opacity(0.7))

                        Picker("Activity Type", selection: $selectedSubcategoryID) {
                            ForEach(availableSubcategories) { sub in
                                Text("\(sub.name) (Zen \(sub.zenGrade))").tag(Optional(sub.id))
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(Color.accentSaffron)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .glassEffect(.regular, in: .rect(cornerRadius: 14))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Session Name")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.primaryText.opacity(0.7))

                        TextField("e.g. Evening Walk", text: $name)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .glassEffect(.regular, in: .rect(cornerRadius: 14))
                    }

                    DatePicker("When", selection: $date)
                        .tint(Color.accentSaffron)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .glassEffect(.regular, in: .rect(cornerRadius: 14))

                    Stepper(value: $durationMinutes, in: 1...600, step: 5) {
                        HStack {
                            Text("Duration")
                            Spacer()
                            Text("\(durationMinutes) min")
                                .foregroundStyle(Color.accentSaffron)
                                .fontWeight(.semibold)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .glassEffect(.regular, in: .rect(cornerRadius: 14))

                    HStack {
                        Label("Estimated Burn", systemImage: "flame.fill")
                            .foregroundStyle(Color.primaryText.opacity(0.85))
                        Spacer()
                        Text("\(estimatedCalories) kcal")
                            .font(.headline)
                            .foregroundStyle(Color.accentSaffron)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .glassEffect(.regular, in: .rect(cornerRadius: 14))
                }
                .padding(24)
            }
            .bhutaneseOcherBackground()
            .navigationTitle("Log Activity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.primaryText.opacity(0.8))
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button(viewModel.isSaving ? "Saving..." : "Add") {
                        Task { await save() }
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.accentSaffron)
                    .disabled(
                        viewModel.isSaving ||
                        selectedSubcategoryID == nil ||
                        name.trimmingCharacters(in: .whitespaces).count < 2
                    )
                }
            }
            .onAppear {
                let firstCategory = viewModel.categories.first
                selectedCategoryID = firstCategory?.id
                let firstSub = viewModel.subcategories(for: firstCategory?.id).first
                selectedSubcategoryID = firstSub?.id
                if let firstSub {
                    name = firstSub.name
                }
            }
            .onChange(of: selectedCategoryID) { _, newCatID in
                let subs = viewModel.subcategories(for: newCatID)
                if !subs.contains(where: { $0.id == selectedSubcategoryID }) {
                    selectedSubcategoryID = subs.first?.id
                }
            }
            .onChange(of: selectedSubcategoryID) { _, _ in
                if let sub = selectedSubcategory,
                   name.isEmpty || viewModel.subcategories.contains(where: { $0.name == name }) {
                    name = sub.name
                }
            }
        }
    }

    private func save() async {
        guard let subID = selectedSubcategoryID else { return }
        let success = await viewModel.logActivity(
            name: name,
            date: date,
            durationMinutes: durationMinutes,
            subcategoryID: subID,
            token: userStore.token
        )
        if success {
            dismiss()
        }
    }
}

#Preview {
    NavigationStack {
        MoveView()
    }
    .environment(UserStore())
    .preferredColorScheme(.dark)
}
