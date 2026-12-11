//
//  PulseNotificationsSection.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import SwiftUI

struct PulseNotificationsSection: View {
    @Bindable var notificationManager: NotificationManager
    var hasLoggedMeal: Bool = false
    var hasLoggedActivity: Bool = false
    var onAddGoal: () -> Void = {}
    var onLogMeal: () -> Void = {}
    var onLogActivity: () -> Void = {}

    @State private var isReminderExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Section Header + Schedule Pill
            HStack(spacing: 8) {
                Image(systemName: "bell.badge.fill")
                    .font(.headline)
                    .foregroundStyle(Color.accentSaffron)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Notifications")
                        .font(.headline)
                        .foregroundStyle(Color.primaryText)

                    if notificationManager.isDailyReminderEnabled {
                        Text("Daily check-in at \(notificationManager.reminderTime.formatted(date: .omitted, time: .shortened))")
                            .font(.caption)
                            .foregroundStyle(Color.primaryText.opacity(0.65))
                    }
                }

                Spacer()

                Button {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        isReminderExpanded.toggle()
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: notificationManager.isDailyReminderEnabled ? "clock.badge.checkmark.fill" : "clock")
                        Text("Schedule")
                        Image(systemName: isReminderExpanded ? "chevron.up" : "chevron.down")
                            .font(.caption2)
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(
                        (isReminderExpanded || notificationManager.isDailyReminderEnabled)
                        ? Color.accentSaffron
                        : Color.primaryText.opacity(0.9)
                    )
                    .padding(.horizontal, 13)
                    .padding(.vertical, 8)
                    .glassEffect(.regular, in: .capsule)
                    .overlay {
                        if isReminderExpanded || notificationManager.isDailyReminderEnabled {
                            Capsule()
                                .stroke(Color.accentSaffron.opacity(0.75), lineWidth: 1)
                        }
                    }
                }
                .buttonStyle(.plain)
            }

            // Collapsible Daily Reminder Configuration
            if isReminderExpanded {
                VStack(alignment: .leading, spacing: 12) {
                    Toggle(isOn: $notificationManager.isDailyReminderEnabled) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Daily Check-In Reminder")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color.primaryText)

                            Text("Receive a gentle progress reminder every day")
                                .font(.caption)
                                .foregroundStyle(Color.primaryText.opacity(0.65))
                        }
                    }
                    .tint(Color.accentSaffron)

                    if notificationManager.isDailyReminderEnabled {
                        DatePicker(
                            "Reminder Time",
                            selection: $notificationManager.reminderTime,
                            displayedComponents: .hourAndMinute
                        )
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Color.primaryText)
                        .tint(Color.accentSaffron)
                    }
                }
                .padding(16)
                .glassEffect(.regular, in: .rect(cornerRadius: 20))
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            // Notifications Feed or Onboarding Menu
            if let error = notificationManager.errorMessage {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(Color.primaryText)
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassEffect(.regular.tint(.accentTerracotta), in: .rect(cornerRadius: 16))
            } else if notificationManager.isLoading && notificationManager.notifications.isEmpty {
                HStack {
                    Spacer()
                    ProgressView()
                        .tint(Color.accentSaffron)
                    Spacer()
                }
                .padding(.vertical, 32)
            } else if notificationManager.notifications.isEmpty {
                PulseOnboardingCard(
                    hasLoggedMeal: hasLoggedMeal,
                    hasLoggedActivity: hasLoggedActivity,
                    onAddGoal: onAddGoal,
                    onLogMeal: onLogMeal,
                    onLogActivity: onLogActivity
                )
            } else {
                VStack(spacing: 12) {
                    ForEach(notificationManager.notifications) { item in
                        PulseNotificationRow(item: item)
                    }
                }
            }
        }
    }
}

private struct PulseNotificationRow: View {
    let item: InternalNotificationDTO

    private var accentColor: Color {
        switch item.type.lowercased() {
        case "milestone":
            return .accentBrightJuniper
        case "encouragement":
            return .accentLavender
        default:
            return .accentSaffron
        }
    }

    private var categoryIcon: String {
        switch item.category.lowercased() {
        case "movement":
            return "figure.walk"
        case "calories":
            return "flame.fill"
        case "weight":
            return "scalemass.fill"
        default:
            return "sparkles"
        }
    }

    private var typeLabel: String {
        switch item.type.lowercased() {
        case "milestone":
            return "Milestone"
        case "encouragement":
            return "Support"
        default:
            return "Reminder"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: categoryIcon)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(accentColor)
                    .frame(width: 28, height: 28)
                    .background(accentColor.opacity(0.18), in: Circle())

                Text(item.title)
                    .font(.headline)
                    .foregroundStyle(Color.primaryText)
                    .lineLimit(1)

                Spacer(minLength: 4)

                if let pct = item.progressPercentage {
                    Text("\(pct)%")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(accentColor)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(accentColor.opacity(0.16), in: Capsule())
                }

                Text(typeLabel)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.primaryText.opacity(0.85))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.10), in: Capsule())
            }

            Text(item.message)
                .font(.subheadline)
                .foregroundStyle(Color.primaryText.opacity(0.82))
                .fixedSize(horizontal: false, vertical: true)

            if let pct = item.progressPercentage {
                GeometryReader { geo in
                    let fraction = min(1.0, max(0.0, Double(pct) / 100.0))
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.10))
                            .frame(height: 5)

                        Capsule()
                            .fill(accentColor)
                            .frame(width: max(5, geo.size.width * fraction), height: 5)
                    }
                }
                .frame(height: 5)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .glassEffect(.regular, in: .rect(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(accentColor.opacity(0.32), lineWidth: 1)
        }
    }
}
