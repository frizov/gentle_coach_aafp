//
//  MovementSummaryCard.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import SwiftUI

struct MovementSummaryCard: View {
    let title: String
    let sessionCount: Int
    let minutes: Int
    let calories: Int
    let zenGrade: Int?
    let onLogTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(Color.primaryText)

                    Text("\(sessionCount) session\(sessionCount == 1 ? "" : "s") logged")
                        .font(.caption)
                        .foregroundStyle(Color.primaryText.opacity(0.65))
                }

                Spacer(minLength: 4)

                NavigationLink {
                    MoveAnalyticsView()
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

#Preview {
    NavigationStack {
        MovementSummaryCard(
            title: "Today's Movement",
            sessionCount: 3,
            minutes: 95,
            calories: 423,
            zenGrade: 9,
            onLogTap: {}
        )
        .padding(24)
        .bhutaneseOcherBackground()
    }
    .environment(MoveViewModel())
    .preferredColorScheme(.dark)
}
