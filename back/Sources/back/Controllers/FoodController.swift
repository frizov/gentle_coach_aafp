//
//  FoodController.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent
import Vapor
import JWT

struct FoodController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let foods = routes.grouped("foods")
        foods.get(use: index)
        foods.group(":foodID") { food in
            food.get(use: show)
        }
        let privateRoutes = foods.grouped(JWTMiddleware())
        privateRoutes.post(use: create)
        privateRoutes.group(":foodID") { food in
            food.put(use: update)
            food.delete(use: delete)
        }
    }

    @Sendable
    func index(req: Request) async throws -> [FoodResponseDTO] {
        var query = Food.query(on: req.db)
        if let foodGroupID = req.query[UUID.self, at: "foodGroupID"] {
            query = query.filter(\.$foodGroup.$id == foodGroupID)
        }
        let foods = try await query.all()
        return try foods.map { try $0.toResponseDTO() }
    }

    @Sendable
    func show(req: Request) async throws -> FoodResponseDTO {
        guard let foodID = req.parameters.get("foodID", as: UUID.self),
              let food = try await Food.find(foodID, on: req.db) else {
            throw Abort(.notFound, reason: "Food not found")
        }
        return try food.toResponseDTO()
    }

    @Sendable
    func create(req: Request) async throws -> FoodResponseDTO {
        _ = try req.auth.require(UserPayload.self)
        try CreateFoodDTO.validate(content: req)
        let dto = try req.content.decode(CreateFoodDTO.self)
        guard try await FoodGroup.find(dto.foodGroupID, on: req.db) != nil else {
            throw Abort(.notFound, reason: "Food group not found")
        }
        let food = dto.toModel()
        try await food.save(on: req.db)
        return try food.toResponseDTO()
    }

    @Sendable
    func update(req: Request) async throws -> FoodResponseDTO {
        _ = try req.auth.require(UserPayload.self)
        let dto = try req.content.decode(UpdateFoodDTO.self)
        guard let foodID = req.parameters.get("foodID", as: UUID.self),
              let food = try await Food.find(foodID, on: req.db) else {
            throw Abort(.notFound, reason: "Food not found")
        }
        if let name = dto.name { food.name = name }
        if let healthGrade = dto.healthGrade { food.healthGrade = healthGrade }
        if let countingUnitName = dto.countingUnitName { food.countingUnitName = countingUnitName }
        if let countingUnitInG = dto.countingUnitInG { food.countingUnitInG = countingUnitInG }
        if let proteinsPer100g = dto.proteinsPer100g { food.proteinsPer100g = proteinsPer100g }
        if let sugarsPer100g = dto.sugarsPer100g { food.sugarsPer100g = sugarsPer100g }
        if let fatsPer100g = dto.fatsPer100g { food.fatsPer100g = fatsPer100g }
        if let caloriesPer100g = dto.caloriesPer100g { food.caloriesPer100g = caloriesPer100g }
        if let foodGroupID = dto.foodGroupID {
            guard try await FoodGroup.find(foodGroupID, on: req.db) != nil else {
                throw Abort(.notFound, reason: "Food group not found")
            }
            food.$foodGroup.id = foodGroupID
        }
        try await food.save(on: req.db)
        return try food.toResponseDTO()
    }

    @Sendable
    func delete(req: Request) async throws -> HTTPStatus {
        _ = try req.auth.require(UserPayload.self)
        guard let foodID = req.parameters.get("foodID", as: UUID.self),
              let food = try await Food.find(foodID, on: req.db) else {
            throw Abort(.notFound, reason: "Food not found")
        }
        try await food.delete(on: req.db)
        return .noContent
    }
}
