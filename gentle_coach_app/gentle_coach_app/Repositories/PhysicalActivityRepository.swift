//
//  PhysicalActivityRepository.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import Foundation

@MainActor
@Observable
final class PhysicalActivityRepository {
    private let webService = WebService()

    func getCategories() async throws -> [PhysicalActivityCategoryResponseDTO] {
        try await webService.apiCall(
            url: "physical-activity-categories",
            method: "GET",
            responseType: [PhysicalActivityCategoryResponseDTO].self
        )
    }

    func getSubcategories(categoryID: UUID? = nil) async throws -> [PhysicalActivitySubcategoryResponseDTO] {
        var queryParams: [String: String]? = nil
        if let categoryID {
            queryParams = ["categoryID": categoryID.uuidString]
        }

        return try await webService.apiCall(
            url: "physical-activity-subcategories",
            method: "GET",
            queryParams: queryParams,
            responseType: [PhysicalActivitySubcategoryResponseDTO].self
        )
    }

    func getActivities(token: String) async throws -> [PhysicalActivityResponseDTO] {
        try await webService.apiCall(
            url: "physical-activities",
            method: "GET",
            responseType: [PhysicalActivityResponseDTO].self,
            token: token
        )
    }

    func createActivity(_ dto: CreatePhysicalActivityDTO, token: String) async throws -> PhysicalActivityResponseDTO {
        try await webService.apiCall(
            url: "physical-activities",
            method: "POST",
            responseType: PhysicalActivityResponseDTO.self,
            body: dto,
            token: token
        )
    }

    func updateActivity(
        id: UUID,
        dto: UpdatePhysicalActivityDTO,
        token: String
    ) async throws -> PhysicalActivityResponseDTO {
        try await webService.apiCall(
            url: "physical-activities/\(id.uuidString)",
            method: "PUT",
            responseType: PhysicalActivityResponseDTO.self,
            body: dto,
            token: token
        )
    }

    func deleteActivity(id: UUID, token: String) async throws {
        try await webService.apiCallStatus(
            url: "physical-activities/\(id.uuidString)",
            method: "DELETE",
            token: token
        )
    }
}
