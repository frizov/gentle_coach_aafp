//
//  PulseChartView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import SwiftUI

enum PulseChartScope: String, CaseIterable, Identifiable {
    case all = "All"
    case move = "Move"
    case eat = "Eat"

    var id: String { rawValue }
}

struct PulseChartsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(MoveViewModel.self) private var moveViewModel
    @Environment(EatViewModel.self) private var eatViewModel

    @State private var timeframe: AnalyticsTimeframe = .thirtyDays
    @State private var scope: PulseChartScope = .all

    // Move chart states
    @State private var barMetric: BarChartMetric = .calories
    @State private var barGrouping: BarChartGrouping = .daily
    @State private var trendMetric: PerformanceTrendMetric = .zenGrade
    @State private var pieMode: PieBreakdownMode = .category

    private var scopedMeals: [MealResponseDTO] {
        let calendar = Calendar.current
        let now = Date()

        switch timeframe {
        case .sevenDays:
            guard let start = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now)) else {
                return eatViewModel.meals
            }
            return eatViewModel.meals.filter { $0.date >= start }
        case .thirtyDays:
            guard let start = calendar.date(byAdding: .day, value: -29, to: calendar.startOfDay(for: now)) else {
                return eatViewModel.meals
            }
            return eatViewModel.meals.filter { $0.date >= start }
        case .allTime:
            return eatViewModel.meals
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                headerBar

                // Shared Timeframe Picker
                Picker("Timeframe", selection: $timeframe) {
                    ForEach(AnalyticsTimeframe.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.segmented)

                // Scope Filter Pills (All / Move / Eat)
                HStack(spacing: 10) {
                    ForEach(PulseChartScope.allCases) { option in
                        let isSelected = scope == option
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                scope = option
                            }
                        } label: {
                            Text(option.rawValue)
                                .font(.subheadline.weight(isSelected ? .semibold : .medium))
                                .foregroundStyle(isSelected ? Color.accentSaffron : Color.primaryText.opacity(0.85))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .glassEffect(.regular, in: .capsule)
                                .overlay {
                                    if isSelected {
                                        Capsule()
                                            .stroke(Color.accentSaffron.opacity(0.85), lineWidth: 1.1)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                    }
                }

                // Movement Charts Section
                if scope == .all || scope == .move {
                    sectionHeader(
                        icon: "figure.walk",
                        title: "Movement Insights",
                        accent: .accentSaffron
                    )

                    MoveChartsSection(
                        timeframe: timeframe,
                        barMetric: $barMetric,
                        barGrouping: $barGrouping,
                        trendMetric: $trendMetric,
                        pieMode: $pieMode
                    )
                }

                // Nutrition Charts Section
                if scope == .all || scope == .eat {
                    sectionHeader(
                        icon: "fork.knife",
                        title: "Nutrition Insights",
                        accent: .accentBrightJuniper
                    )

                    EatChartsSection(meals: scopedMeals)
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
                Text("Charts & Insights")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.primaryText)

                Text("Movement and nourishment trends together")
                    .font(.caption)
                    .foregroundStyle(Color.primaryText.opacity(0.65))
            }

            Spacer()
        }
    }

    private func sectionHeader(icon: String, title: String, accent: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(accent)

            Text(title)
                .font(.headline)
                .foregroundStyle(Color.primaryText)
        }
        .padding(.top, 4)
    }
}

#Preview {
    NavigationStack {
        PulseChartsView()
    }
    .environment(MoveViewModel())
    .environment(EatViewModel())
    .preferredColorScheme(.dark)
}
