//
//  EatAnalyticsView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import SwiftUI
import Charts

struct EatAnalyticsView: View {
    @Environment(EatViewModel.self) private var viewModel

    private struct DailyCaloriePoint: Identifiable {
        let id = UUID()
        let day: Date
        let calories: Int
    }

    private struct MacroSlice: Identifiable {
        let id = UUID()
        let name: String
        let grams: Int
        let color: Color
    }

    private struct MealTypePoint: Identifiable {
        let id = UUID()
        let type: String
        let calories: Int
    }

    private var dailyCaloriePoints: [DailyCaloriePoint] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: viewModel.summaryMeals) { meal in
            calendar.startOfDay(for: meal.date)
        }
        return grouped
            .map { DailyCaloriePoint(day: $0.key, calories: $0.value.reduce(0) { $0 + $1.totalCalories }) }
            .sorted { $0.day < $1.day }
    }

    private var macroSlices: [MacroSlice] {
        [
            MacroSlice(name: "Protein", grams: viewModel.summaryProteins, color: .accentSaffron),
            MacroSlice(name: "Fats", grams: viewModel.summaryFats, color: .accentLavender),
            MacroSlice(name: "Sugars", grams: viewModel.summarySugars, color: .accentTerracotta)
        ].filter { $0.grams > 0 }
    }

    private var mealTypePoints: [MealTypePoint] {
        MealTypeOption.allCases.map { option in
            let total = viewModel.summaryMeals
                .filter { $0.type.caseInsensitiveCompare(option.rawValue) == .orderedSame }
                .reduce(0) { $0 + $1.totalCalories }
            return MealTypePoint(type: option.rawValue, calories: total)
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                Text(viewModel.dateFilter.summaryTitle)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.primaryText)

                // Chart 1: Daily Calories
                VStack(alignment: .leading, spacing: 12) {
                    Text("Calorie Rhythm")
                        .font(.headline)
                        .foregroundStyle(Color.primaryText)

                    if dailyCaloriePoints.isEmpty {
                        emptyChartText
                    } else {
                        Chart(dailyCaloriePoints) { point in
                            BarMark(
                                x: .value("Day", point.day, unit: .day),
                                y: .value("Calories", point.calories)
                            )
                            .foregroundStyle(Color.accentSaffron.gradient)
                            .cornerRadius(6)
                        }
                        .frame(height: 190)
                        .chartYAxis {
                            AxisMarks(position: .leading)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .glassEffect(.regular, in: .rect(cornerRadius: 22))

                // Chart 2: Macro Distribution
                VStack(alignment: .leading, spacing: 12) {
                    Text("Macro Balance (g)")
                        .font(.headline)
                        .foregroundStyle(Color.primaryText)

                    if macroSlices.isEmpty {
                        emptyChartText
                    } else {
                        Chart(macroSlices) { slice in
                            SectorMark(
                                angle: .value("Grams", slice.grams),
                                innerRadius: .ratio(0.58),
                                angularInset: 2
                            )
                            .foregroundStyle(slice.color)
                            .cornerRadius(5)
                        }
                        .frame(height: 180)

                        HStack(spacing: 16) {
                            ForEach(macroSlices) { slice in
                                HStack(spacing: 6) {
                                    Circle()
                                        .fill(slice.color)
                                        .frame(width: 9, height: 9)
                                    Text("\(slice.name): \(slice.grams)g")
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(Color.primaryText.opacity(0.85))
                                }
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .glassEffect(.regular, in: .rect(cornerRadius: 22))

                // Chart 3: Calories by Meal Type
                VStack(alignment: .leading, spacing: 12) {
                    Text("By Meal Type")
                        .font(.headline)
                        .foregroundStyle(Color.primaryText)

                    if viewModel.summaryMeals.isEmpty {
                        emptyChartText
                    } else {
                        Chart(mealTypePoints) { point in
                            BarMark(
                                x: .value("Calories", point.calories),
                                y: .value("Type", point.type)
                            )
                            .foregroundStyle(Color.accentLavender.gradient)
                            .cornerRadius(6)
                        }
                        .frame(height: 170)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .glassEffect(.regular, in: .rect(cornerRadius: 22))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .bhutaneseOcherBackground()
        .navigationTitle("Nutrition Charts")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var emptyChartText: some View {
        Text("Log meals in this timeframe to see visual insights.")
            .font(.subheadline)
            .foregroundStyle(Color.primaryText.opacity(0.6))
            .padding(.vertical, 24)
    }
}

#Preview {
    NavigationStack {
        EatAnalyticsView()
    }
    .environment(EatViewModel())
    .preferredColorScheme(.dark)
}
