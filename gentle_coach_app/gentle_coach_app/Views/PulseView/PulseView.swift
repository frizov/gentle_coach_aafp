//
//  PulseView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import SwiftUI

struct PulseView: View {
    @Environment(UserStore.self) private var userStore
    @Environment(UserRepository.self) private var userRepository
    @Environment(NotificationManager.self) private var notificationManager
    @Environment(NotificationRepository.self) private var notificationRepository
    @Environment(PlanViewModel.self) private var planViewModel
    @Environment(EatViewModel.self) private var eatViewModel
    @Environment(NutritionRepository.self) private var nutritionRepository
    @Environment(MoveViewModel.self) private var moveViewModel
    @Environment(PhysicalActivityRepository.self) private var activityRepository
    @Environment(PulseViewModel.self) private var viewModel

    @State private var isShowingAddGoal = false
    @State private var isShowingAddMeal = false
    @State private var isShowingAddActivity = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                TabHeaderView(title: "Pulse")

                quickNavigationRow

                PulseNotificationsSection(
                    notificationManager: notificationManager,
                    hasLoggedMeal: !eatViewModel.meals.isEmpty,
                    hasLoggedActivity: !moveViewModel.activities.isEmpty,
                    onAddGoal: { isShowingAddGoal = true },
                    onLogMeal: { isShowingAddMeal = true },
                    onLogActivity: { isShowingAddActivity = true }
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
            await refreshFeed()
            await preloadSheetCatalogs()
        }
        .refreshable {
            await refreshFeed()
            await preloadSheetCatalogs()
        }
        .sheet(isPresented: $isShowingAddGoal, onDismiss: {
            Task { await refreshFeed() }
        }) {
            AddGoalSheet(currentWeightKg: planViewModel.currentUserWeightKg)
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
        }
        .sheet(isPresented: $isShowingAddMeal, onDismiss: {
            Task { await refreshFeed() }
        }) {
            AddMealSheet()
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
        }
        .sheet(isPresented: $isShowingAddActivity, onDismiss: {
            Task { await refreshFeed() }
        }) {
            AddActivitySheet()
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
        }
    }

    private var quickNavigationRow: some View {
        HStack(spacing: 12) {
            NavigationLink {
                PulseHistoryView()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.accentSaffron)

                    Text("History")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.primaryText)

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.primaryText.opacity(0.6))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .glassEffect(.regular, in: .capsule)
                .overlay {
                    Capsule()
                        .stroke(Color.accentSaffron.opacity(0.65), lineWidth: 1)
                }
            }
            .buttonStyle(.plain)

            NavigationLink {
                PulseChartsView()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "chart.bar.xaxis")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.accentSaffron)

                    Text("Charts")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.primaryText)

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.primaryText.opacity(0.6))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .glassEffect(.regular, in: .capsule)
                .overlay {
                    Capsule()
                        .stroke(Color.accentSaffron.opacity(0.65), lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
        }
    }

    private func refreshFeed() async {
        await viewModel.refreshNotifications(
            token: userStore.token,
            notificationManager: notificationManager,
            notificationRepository: notificationRepository
        )
    }

    private func preloadSheetCatalogs() async {
        if planViewModel.currentUserWeightKg == nil {
            await planViewModel.refreshProfileWeight(
                token: userStore.token,
                userRepository: userRepository
            )
        }
        if eatViewModel.foods.isEmpty || eatViewModel.meals.isEmpty {
            await eatViewModel.loadAll(token: userStore.token, repository: nutritionRepository)
        }
        if moveViewModel.categories.isEmpty || moveViewModel.activities.isEmpty {
            await moveViewModel.loadAll(token: userStore.token, repository: activityRepository)
        }
    }
}

#Preview {
    NavigationStack {
        PulseView()
    }
    .environment(UserStore())
    .environment(UserRepository())
    .environment(NotificationManager())
    .environment(NotificationRepository())
    .environment(PlanViewModel())
    .environment(EatViewModel())
    .environment(NutritionRepository())
    .environment(MoveViewModel())
    .environment(PhysicalActivityRepository())
    .environment(PulseViewModel())
    .preferredColorScheme(.dark)
}
