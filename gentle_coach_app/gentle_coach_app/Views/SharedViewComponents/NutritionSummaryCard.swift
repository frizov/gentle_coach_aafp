//
//  NutritionSummaryCard.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import SwiftUI

struct NutritionSummaryCard: View {
    let title: String
    let mealCount: Int
    let calories: Int
    let proteins: Int
    let fats: Int
    let sugars: Int
    let healthGrade: Int?
    let onLogTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(Color.primaryText)

                    Text("\(mealCount) meal\(mealCount == 1 ? "" : "s") logged")
                        .font(.caption)
                        .foregroundStyle(Color.primaryText.opacity(0.65))
                }

                Spacer(minLength: 4)

                NavigationLink {
                    EatAnalyticsView()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "chart.bar.fill")
                        Text("Charts")
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color.primaryText.opacity(0.9))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .glassEffect(.regular, in: .capsule)
                }
                .buttonStyle(.plain)

                Button(action: onLogTap) {
                    HStack(spacing: 5) {
                        Image(systemName: "plus")
                        Text("Log")
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.primaryText)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .glassEffect(.regular.tint(.accentSaffron), in: .capsule)
                }
                .buttonStyle(.plain)
            }

            // Primary Row: Calories + Health Grade
            HStack(spacing: 12) {
                NutritionStatPill(
                    value: "\(calories)",
                    unit: "kcal",
                    label: "Nourishment",
                    icon: "flame.fill"
                )

                NutritionStatPill(
                    value: healthGrade.map { "\($0)" } ?? "—",
                    unit: "/5",
                    label: "Health Grade",
                    icon: "leaf.fill"
                )
            }

            // Macro Row: Protein, Fats, Sugars
            HStack(spacing: 10) {
                MacroMiniPill(label: "Protein", grams: proteins)
                MacroMiniPill(label: "Fats", grams: fats)
                MacroMiniPill(label: "Sugars", grams: sugars)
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

private struct NutritionStatPill: View {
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

private struct MacroMiniPill: View {
    let label: String
    let grams: Int

    var body: some View {
        HStack {
            Text(label)
                .font(.caption2.weight(.medium))
                .foregroundStyle(Color.primaryText.opacity(0.65))
            Spacer(minLength: 2)
            Text("\(grams)g")
                .font(.caption.weight(.bold))
                .foregroundStyle(Color.primaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.black.opacity(0.16), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

#Preview {
    NavigationStack {
        NutritionSummaryCard(
            title: "Today's Nourishment",
            mealCount: 3,
            calories: 1640,
            proteins: 112,
            fats: 54,
            sugars: 38,
            healthGrade: 4,
            onLogTap: {}
        )
        .padding(24)
        .bhutaneseOcherBackground()
    }
    .environment(EatViewModel())
    .preferredColorScheme(.dark)
}
