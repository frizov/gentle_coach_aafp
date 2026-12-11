//
//  NotificationController.swift
//  back
//
//  Created by Filip Rizov on 11/12/2026.
//

import Fluent
import SQLKit
import Vapor
import JWT

struct NotificationController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let notifications = routes.grouped("notifications")
        let privateRoutes = notifications.grouped(JWTMiddleware())
        privateRoutes.get(use: index)
    }

    @Sendable
    func index(req: Request) async throws -> [InternalNotificationDTO] {
        let payload = try req.auth.require(UserPayload.self)
        let userID = payload.id

        let calendar = Calendar.current
        let now = Date()
        let startOfDay = calendar.startOfDay(for: now)
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else {
            throw Abort(.internalServerError, reason: "Could not compute day boundaries.")
        }

        // 1. Fluent queries for the user's active goals
        async let activityGoalsQuery = PhysicalActivityGoal.query(on: req.db)
            .filter(\.$user.$id == userID)
            .filter(\.$startDate <= endOfDay)
            .filter(\.$endDate >= startOfDay)
            .all()

        async let calorieGoalsQuery = DailyCalorieGoal.query(on: req.db)
            .filter(\.$user.$id == userID)
            .filter(\.$date >= startOfDay)
            .filter(\.$date < endOfDay)
            .all()

        async let weightGoalsQuery = WeightGoal.query(on: req.db)
            .filter(\.$user.$id == userID)
            .filter(\.$startDate <= endOfDay)
            .filter(\.$endDate >= startOfDay)
            .all()

        let (activityGoals, calorieGoals, weightGoals) = try await (
            activityGoalsQuery,
            calorieGoalsQuery,
            weightGoalsQuery
        )

        // 2. Raw SQL queries via SQLDatabase for daily nutrition & movement aggregates
        guard let sql = req.db as? (any SQLDatabase) else {
            throw Abort(.internalServerError, reason: "SQL database driver unavailable.")
        }

        struct CalorieAggregateRow: Decodable {
            let totalCalories: Double
        }

        struct ActivityAggregateRow: Decodable {
            let totalSeconds: Double
            let totalBurned: Double
            let sessionCount: Int
        }

        let calorieRow = try await sql.raw("""
            SELECT COALESCE(SUM((cf.quantity_in_grams * f.calories_per_100g) / 100.0), 0) AS totalCalories
            FROM meals m
            INNER JOIN contains_food cf ON cf.meal_id = m.id
            INNER JOIN foods f ON f.id = cf.food_id
            WHERE m.user_id = \(bind: userID)
              AND m.date >= \(bind: startOfDay)
              AND m.date < \(bind: endOfDay)
            """)
            .first(decoding: CalorieAggregateRow.self)

        let activityRow = try await sql.raw("""
            SELECT
                COALESCE(SUM(duration_seconds), 0) AS totalSeconds,
                COALESCE(SUM(calories_burned), 0) AS totalBurned,
                COUNT(*) AS sessionCount
            FROM physical_activities
            WHERE user_id = \(bind: userID)
              AND date >= \(bind: startOfDay)
              AND date < \(bind: endOfDay)
            """)
            .first(decoding: ActivityAggregateRow.self)

        let consumedCalories = Int((calorieRow?.totalCalories ?? 0).rounded())
        let totalMinutes = Int(activityRow?.totalSeconds ?? 0) / 60
        let totalBurned = Int((activityRow?.totalBurned ?? 0).rounded())
        let sessionCount = activityRow?.sessionCount ?? 0

        // 3. Build internal notifications from progress rules
        var results: [InternalNotificationDTO] = []

        // Movement Reminders & Milestones
        for goal in activityGoals {
            let metricLower = goal.metric.lowercased()
            let currentValue: Int
            let unitLabel: String

            if metricLower.contains("cal") || metricLower.contains("kcal") {
                currentValue = totalBurned
                unitLabel = "kcal"
            } else if metricLower.contains("session") {
                currentValue = sessionCount
                unitLabel = "sessions"
            } else {
                currentValue = totalMinutes
                unitLabel = "min"
            }

            let target = max(1, goal.dailyTarget)
            let pct = Int((Double(currentValue) / Double(target) * 100.0).rounded())

            if pct >= 100 {
                results.append(InternalNotificationDTO(
                    id: "movement-milestone-\(goal.id?.uuidString ?? UUID().uuidString)",
                    type: "milestone",
                    category: "movement",
                    title: "Movement Goal Reached!",
                    message: "Congratulations! You reached \(pct)% of your \(goal.name) target (\(currentValue)/\(target) \(unitLabel)).",
                    progressPercentage: min(100, pct)
                ))
            } else if pct >= 70 {
                results.append(InternalNotificationDTO(
                    id: "movement-reminder-\(goal.id?.uuidString ?? UUID().uuidString)",
                    type: "reminder",
                    category: "movement",
                    title: "Almost There!",
                    message: "Don't forget your session today! You're already at \(pct)% of your \(goal.name) goal.",
                    progressPercentage: pct
                ))
            } else {
                let remaining = max(1, target - currentValue)
                results.append(InternalNotificationDTO(
                    id: "movement-nudge-\(goal.id?.uuidString ?? UUID().uuidString)",
                    type: "reminder",
                    category: "movement",
                    title: "Daily Movement Reminder",
                    message: "You have \(remaining) \(unitLabel) left to complete \(goal.name) today.",
                    progressPercentage: pct
                ))
            }
        }

        // Calorie Encouragement & Proximity Nudges
        for goal in calorieGoals {
            let target = max(1, goal.calorieTarget)
            let pct = Int((Double(consumedCalories) / Double(target) * 100.0).rounded())
            let diff = target - consumedCalories

            if consumedCalories > target + 150 {
                results.append(InternalNotificationDTO(
                    id: "calorie-support-\(goal.id?.uuidString ?? UUID().uuidString)",
                    type: "encouragement",
                    category: "calories",
                    title: "Stay Gentle With Yourself",
                    message: "A small detour isn't a setback. Pick back up tomorrow with fresh energy!",
                    progressPercentage: 100
                ))
            } else if pct >= 90 {
                results.append(InternalNotificationDTO(
                    id: "calorie-milestone-\(goal.id?.uuidString ?? UUID().uuidString)",
                    type: "milestone",
                    category: "calories",
                    title: "Calorie Target On Point!",
                    message: "Great job! You've reached \(pct)% of your daily calorie goal (\(consumedCalories)/\(target) kcal).",
                    progressPercentage: min(100, pct)
                ))
            } else if diff > 0 && diff <= 250 {
                results.append(InternalNotificationDTO(
                    id: "calorie-close-\(goal.id?.uuidString ?? UUID().uuidString)",
                    type: "encouragement",
                    category: "calories",
                    title: "So Close to Your Target",
                    message: "Don't get discouraged! You're only \(diff) calories away from your daily goal.",
                    progressPercentage: pct
                ))
            } else {
                results.append(InternalNotificationDTO(
                    id: "calorie-reminder-\(goal.id?.uuidString ?? UUID().uuidString)",
                    type: "reminder",
                    category: "calories",
                    title: "Nourishment Check-In",
                    message: "You've logged \(consumedCalories) of \(target) kcal so far today.",
                    progressPercentage: pct
                ))
            }
        }

        // Weight Check-In Reminders
        for goal in weightGoals {
            let daysLeft = max(0, calendar.dateComponents([.day], from: startOfDay, to: calendar.startOfDay(for: goal.endDate)).day ?? 0)
            let daysNote = daysLeft == 0 ? "Today is your target date!" : "\(daysLeft) days remaining."
            results.append(InternalNotificationDTO(
                id: "weight-reminder-\(goal.id?.uuidString ?? UUID().uuidString)",
                type: "reminder",
                category: "weight",
                title: "Weight Check-In",
                message: "Have you weighed yourself today? You're on track toward your \(goal.weightKg) kg goal (\(daysNote))",
                progressPercentage: nil
            ))
        }

        return results
    }
}
