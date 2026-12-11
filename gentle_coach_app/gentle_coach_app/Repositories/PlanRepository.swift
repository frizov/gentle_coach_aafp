//
//  PlanRepository.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation

@MainActor
@Observable
final class PlanRepository {
    private let webService = WebService()

    // MARK: - Weight Goals

    func fetchWeightGoals(token: String) async throws -> [WeightGoalResponseDTO] {
        try await webService.apiCall(
            url: "weight-goals",
            method: "GET",
            responseType: [WeightGoalResponseDTO].self,
            token: token
        )
    }

    func createWeightGoal(_ dto: CreateWeightGoalDTO, token: String) async throws -> WeightGoalResponseDTO {
        try await webService.apiCall(
            url: "weight-goals",
            method: "POST",
            responseType: WeightGoalResponseDTO.self,
            body: dto,
            token: token
        )
    }

    func updateWeightGoal(id: UUID, dto: UpdateWeightGoalDTO, token: String) async throws -> WeightGoalResponseDTO {
        try await webService.apiCall(
            url: "weight-goals/\(id.uuidString)",
            method: "PUT",
            responseType: WeightGoalResponseDTO.self,
            body: dto,
            token: token
        )
    }

    func deleteWeightGoal(id: UUID, token: String) async throws {
        try await webService.apiCallStatus(
            url: "weight-goals/\(id.uuidString)",
            method: "DELETE",
            token: token
        )
    }

    // MARK: - Daily Calorie Goals

    func fetchCalorieGoals(token: String) async throws -> [DailyCalorieGoalResponseDTO] {
        try await webService.apiCall(
            url: "daily-calorie-goals",
            method: "GET",
            responseType: [DailyCalorieGoalResponseDTO].self,
            token: token
        )
    }

    func createCalorieGoal(_ dto: CreateDailyCalorieGoalDTO, token: String) async throws -> DailyCalorieGoalResponseDTO {
        try await webService.apiCall(
            url: "daily-calorie-goals",
            method: "POST",
            responseType: DailyCalorieGoalResponseDTO.self,
            body: dto,
            token: token
        )
    }

    func updateCalorieGoal(id: UUID, dto: UpdateDailyCalorieGoalDTO, token: String) async throws -> DailyCalorieGoalResponseDTO {
        try await webService.apiCall(
            url: "daily-calorie-goals/\(id.uuidString)",
            method: "PUT",
            responseType: DailyCalorieGoalResponseDTO.self,
            body: dto,
            token: token
        )
    }

    func deleteCalorieGoal(id: UUID, token: String) async throws {
        try await webService.apiCallStatus(
            url: "daily-calorie-goals/\(id.uuidString)",
            method: "DELETE",
            token: token
        )
    }

    // MARK: - Physical Activity Goals

    func fetchActivityGoals(token: String) async throws -> [PhysicalActivityGoalResponseDTO] {
        try await webService.apiCall(
            url: "physical-activity-goals",
            method: "GET",
            responseType: [PhysicalActivityGoalResponseDTO].self,
            token: token
        )
    }

    func createActivityGoal(_ dto: CreatePhysicalActivityGoalDTO, token: String) async throws -> PhysicalActivityGoalResponseDTO {
        try await webService.apiCall(
            url: "physical-activity-goals",
            method: "POST",
            responseType: PhysicalActivityGoalResponseDTO.self,
            body: dto,
            token: token
        )
    }

    func updateActivityGoal(id: UUID, dto: UpdatePhysicalActivityGoalDTO, token: String) async throws -> PhysicalActivityGoalResponseDTO {
        try await webService.apiCall(
            url: "physical-activity-goals/\(id.uuidString)",
            method: "PUT",
            responseType: PhysicalActivityGoalResponseDTO.self,
            body: dto,
            token: token
        )
    }

    func deleteActivityGoal(id: UUID, token: String) async throws {
        try await webService.apiCallStatus(
            url: "physical-activity-goals/\(id.uuidString)",
            method: "DELETE",
            token: token
        )
    }
}
