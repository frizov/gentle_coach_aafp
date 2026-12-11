//
//  PulseOnboardingCard.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import SwiftUI

struct PulseOnboardingCard: View {
    let hasLoggedMeal: Bool
    let hasLoggedActivity: Bool
    let onAddGoal: () -> Void
    let onLogMeal: () -> Void
    let onLogActivity: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            // 1. Welcome Message on Top
            HStack(spacing: 14) {
                BrandIconView(size: 38)

                VStack(alignment: .leading, spacing: 3) {
                    Text("Welcome to Gentle Coach")
                        .font(.headline)
                        .foregroundStyle(Color.primaryText)

                    Text("Start with one small step to bring your Pulse feed to life.")
                        .font(.caption)
                        .foregroundStyle(Color.primaryText.opacity(0.72))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            // 2. Onboarding Action Steps (Goal always shown until created; Meal & Activity hide once logged)
            VStack(spacing: 10) {
                OnboardingStepRow(
                    icon: "target",
                    accent: .accentSaffron,
                    title: "Set a Goal",
                    subtitle: "Choose a daily movement, calorie, or weight target",
                    actionLabel: "Add",
                    action: onAddGoal
                )
                .transition(.opacity.combined(with: .scale(scale: 0.96)))

                if !hasLoggedMeal {
                    OnboardingStepRow(
                        icon: "fork.knife",
                        accent: .accentBrightJuniper,
                        title: "Log a Meal",
                        subtitle: "Track nourishing meals and daily energy balance",
                        actionLabel: "Log",
                        action: onLogMeal
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                }

                if !hasLoggedActivity {
                    OnboardingStepRow(
                        icon: "figure.walk",
                        accent: .accentLavender,
                        title: "Record an Activity",
                        subtitle: "Log a gentle walk, stretch, or training session",
                        actionLabel: "Log",
                        action: onLogActivity
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                }
            }
            .animation(.easeInOut(duration: 0.25), value: hasLoggedMeal)
            .animation(.easeInOut(duration: 0.25), value: hasLoggedActivity)

            Divider()
                .background(Color.white.opacity(0.12))

            // 3. Short Summary of What the App Is For at the Bottom
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "leaf.fill")
                    .font(.caption)
                    .foregroundStyle(Color.accentSaffron)
                    .padding(.top, 2)

                Text("Gentle Coach helps you build calm, sustainable habits around movement, nourishment, and weight—offering kind, real-time progress nudges without guilt or pressure.")
                    .font(.caption)
                    .foregroundStyle(Color.primaryText.opacity(0.68))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(20)
        .glassEffect(.regular, in: .rect(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.accentSaffron.opacity(0.65), lineWidth: 1.1)
        }
    }
}

private struct OnboardingStepRow: View {
    let icon: String
    let accent: Color
    let title: String
    let subtitle: String
    let actionLabel: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(accent)
                    .frame(width: 34, height: 34)
                    .background(accent.opacity(0.16), in: Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.primaryText)

                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(Color.primaryText.opacity(0.65))
                        .lineLimit(2)
                }

                Spacer(minLength: 6)

                HStack(spacing: 4) {
                    Image(systemName: "plus")
                    Text(actionLabel)
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.primaryText)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .glassEffect(.regular.tint(accent), in: .capsule)
            }
            .padding(12)
            .background(Color.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(accent.opacity(0.28), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    PulseOnboardingCard(
        hasLoggedMeal: false,
        hasLoggedActivity: false,
        onAddGoal: {},
        onLogMeal: {},
        onLogActivity: {}
    )
    .padding(24)
    .bhutaneseOcherBackground()
    .preferredColorScheme(.dark)
}
