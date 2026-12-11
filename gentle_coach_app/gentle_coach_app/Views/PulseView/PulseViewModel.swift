//
//  PulseViewModel.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class PulseViewModel {
    var isRefreshing = false

    func clearSessionData() {
        isRefreshing = false
    }

    func refreshNotifications(
        token: String?,
        notificationManager: NotificationManager,
        notificationRepository: NotificationRepository
    ) async {
        guard let token, !token.isEmpty else { return }
        isRefreshing = true
        defer { isRefreshing = false }

        await notificationManager.loadNotifications(
            token: token,
            repository: notificationRepository
        )
    }
}
