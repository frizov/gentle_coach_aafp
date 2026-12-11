//
//  NotificationManager.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation
import Observation
import UserNotifications

@MainActor
@Observable
final class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    var notifications: [InternalNotificationDTO] = []
    var isLoading = false
    var errorMessage: String?

    var isDailyReminderEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isDailyReminderEnabled, forKey: Keys.reminderEnabled)
            Task { await syncDailyReminderSchedule() }
        }
    }

    var reminderTime: Date {
        didSet {
            let comps = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
            UserDefaults.standard.set(comps.hour ?? 18, forKey: Keys.reminderHour)
            UserDefaults.standard.set(comps.minute ?? 0, forKey: Keys.reminderMinute)
            if isDailyReminderEnabled {
                Task { await syncDailyReminderSchedule() }
            }
        }
    }

    private enum Keys {
        static let reminderEnabled = "gentle_coach.daily_reminder_enabled"
        static let reminderHour = "gentle_coach.daily_reminder_hour"
        static let reminderMinute = "gentle_coach.daily_reminder_minute"
        static let firedMilestones = "gentle_coach.fired_milestones_prefix"
        static let dailyScheduleIdentifier = "gentle_coach.daily_checkin"
    }

    override init() {
        let enabled = UserDefaults.standard.bool(forKey: Keys.reminderEnabled)
        let savedHour = UserDefaults.standard.object(forKey: Keys.reminderHour) as? Int ?? 18
        let savedMinute = UserDefaults.standard.object(forKey: Keys.reminderMinute) as? Int ?? 0

        self.isDailyReminderEnabled = enabled
        self.reminderTime = Calendar.current.date(
            bySettingHour: savedHour,
            minute: savedMinute,
            second: 0,
            of: Date()
        ) ?? Date()

        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    func clearSessionData() {
        notifications = []
        errorMessage = nil
    }

    // MARK: - Fetch API Notifications

    func loadNotifications(token: String?, repository: NotificationRepository) async {
        guard let token, !token.isEmpty else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let fetched = try await repository.fetchNotifications(token: token)
            self.notifications = fetched
            await evaluateAndFireMilestones(from: fetched)
            if isDailyReminderEnabled {
                await syncDailyReminderSchedule()
            }
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    // MARK: - System Permission & Daily Scheduled Reminder

    func requestPermissionIfNeeded() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .notDetermined:
            return (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        case .denied:
            return false
        @unknown default:
            return false
        }
    }

    func syncDailyReminderSchedule() async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [Keys.dailyScheduleIdentifier])

        guard isDailyReminderEnabled else { return }
        let granted = await requestPermissionIfNeeded()
        guard granted else {
            isDailyReminderEnabled = false
            return
        }

        let content = UNMutableNotificationContent()
        if let topItem = notifications.first {
            content.title = topItem.title
            content.body = topItem.message
        } else {
            content.title = "Daily Gentle Check-In"
            content.body = "Take a moment to review your movement, meals, and goals today."
        }
        content.sound = .default

        let components = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(
            identifier: Keys.dailyScheduleIdentifier,
            content: content,
            trigger: trigger
        )

        try? await center.add(request)
    }

    // MARK: - Immediate Milestone Alerts (80% / 90% / 100%)

    private func evaluateAndFireMilestones(from items: [InternalNotificationDTO]) async {
        let granted = await requestPermissionIfNeeded()
        guard granted else { return }

        let dayStamp = ISO8601DateFormatter.string(
            from: Date(),
            timeZone: .current,
            formatOptions: [.withFullDate]
        )
        let storageKey = "\(Keys.firedMilestones).\(dayStamp)"
        var alreadyFired = Set(UserDefaults.standard.stringArray(forKey: storageKey) ?? [])

        for item in items {
            let pct = item.progressPercentage ?? 0
            let isMilestoneWorthy = item.type == "milestone" || pct >= 80
            guard isMilestoneWorthy, !alreadyFired.contains(item.id) else { continue }

            let content = UNMutableNotificationContent()
            content.title = item.title
            content.body = item.message
            content.sound = .default

            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
            let request = UNNotificationRequest(
                identifier: "\(item.id)-\(dayStamp)",
                content: content,
                trigger: trigger
            )

            try? await UNUserNotificationCenter.current().add(request)
            alreadyFired.insert(item.id)
        }

        UserDefaults.standard.set(Array(alreadyFired), forKey: storageKey)
    }

    // Show banners even while the app is open in the foreground
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
