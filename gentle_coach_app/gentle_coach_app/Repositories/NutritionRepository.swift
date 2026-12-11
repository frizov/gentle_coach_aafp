//
//  NutritionRepository.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 11/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class NutritionRepository {

    let webService = WebService()

    func fetchFoodGroups() async throws -> [FoodGroupResponseDTO] {
        try await webService.apiCall(
            url: "food-groups",
            method: "GET",
            responseType: [FoodGroupResponseDTO].self
        )
    }

    func fetchFoods(foodGroupID: UUID? = nil) async throws -> [FoodResponseDTO] {
        var queryParams: [String: String]? = nil
        if let foodGroupID {
            queryParams = ["foodGroupID": foodGroupID.uuidString]
        }

        return try await webService.apiCall(
            url: "foods",
            method: "GET",
            queryParams: queryParams,
            responseType: [FoodResponseDTO].self
        )
    }

    func fetchMeals(token: String) async throws -> [MealResponseDTO] {
        try await webService.apiCall(
            url: "meals",
            method: "GET",
            responseType: [MealResponseDTO].self,
            token: token
        )
    }

    func createMeal(dto: CreateMealDTO, token: String) async throws -> MealResponseDTO {
        try await webService.apiCall(
            url: "meals",
            method: "POST",
            responseType: MealResponseDTO.self,
            body: dto,
            token: token
        )
    }

    func deleteMeal(id: UUID, token: String) async throws {
        try await webService.apiCallStatus(
            url: "meals/\(id.uuidString)",
            method: "DELETE",
            token: token
        )
    }
}
