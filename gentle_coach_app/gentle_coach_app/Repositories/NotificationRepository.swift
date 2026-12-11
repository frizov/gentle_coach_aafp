//
//  NotificationRepository.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class NotificationRepository {
    private let webService = WebService()

    func fetchNotifications(token: String) async throws -> [InternalNotificationDTO] {
        try await webService.apiCall(
            url: "notifications",
            method: "GET",
            responseType: [InternalNotificationDTO].self,
            token: token
        )
    }
}
