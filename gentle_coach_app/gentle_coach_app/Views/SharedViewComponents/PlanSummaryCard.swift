//
//  PlanSummaryCard.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import SwiftUI

struct PlanSummaryCard: View {
    let activeCount: Int
    let movementSummary: String?
    let calorieSummary: String?
    let weightSummary: String?
    let onNewGoalTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Active Focus")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Color.primaryText)

                    Text(activeCount == 1 ? "1 active goal" : "\(activeCount) active goals")
                        .font(.subheadline)
                        .foregroundStyle(Color.primaryText.opacity(0.65))
                }

                Spacer()

                Button(action: onNewGoalTap) {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                        Text("New Goal")
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.primaryText)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .glassEffect(.regular.tint(.accentSaffron), in: .capsule)
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 12) {
                PlanStatPill(
                    icon: "figure.walk",
                    title: "Move",
                    value: movementSummary ?? "No target"
                )

                PlanStatPill(
                    icon: "flame",
                    title: "Calories",
                    value: calorieSummary ?? "No target"
                )

                PlanStatPill(
                    icon: "scalemass",
                    title: "Weight",
                    value: weightSummary ?? "No target"
                )
            }
        }
        .padding(18)
        .glassEffect(.regular, in: .rect(cornerRadius: 24))
    }
}

private struct PlanStatPill: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundStyle(Color.accentSaffron)
                Text(title)
                    .font(.caption)
                    .foregroundStyle(Color.primaryText.opacity(0.68))
            }

            Text(value)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(11)
        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
