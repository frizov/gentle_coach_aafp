//
//  MealController.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent
import Vapor
import JWT

struct MealController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let meals = routes.grouped("meals")
        let privateRoutes = meals.grouped(JWTMiddleware())
        privateRoutes.get(use: index)
        privateRoutes.post(use: create)
        privateRoutes.group(":mealID") { meal in
            meal.get(use: show)
            meal.put(use: update)
            meal.delete(use: delete)
            meal.group("foods") { mealFoods in
                mealFoods.post(use: addFood)
                mealFoods.group(":mealFoodID") { mealFood in
                    mealFood.put(use: updateFood)
                    mealFood.delete(use: removeFood)
                }
            }
        }
    }

    @Sendable
    func index(req: Request) async throws -> [MealResponseDTO] {
        let payload = try req.auth.require(UserPayload.self)
        let meals = try await Meal.query(on: req.db)
            .filter(\.$user.$id == payload.id)
            .all()
        return try await meals.asyncMap { meal in
            let pivots = try await loadMealPivots(for: meal, on: req.db)
            return try meal.toResponseDTO(pivots: pivots)
        }
    }

    @Sendable
    func show(req: Request) async throws -> MealResponseDTO {
        let payload = try req.auth.require(UserPayload.self)
        let meal = try await findOwnedMeal(req: req, userID: payload.id)
        let pivots = try await loadMealPivots(for: meal, on: req.db)
        return try meal.toResponseDTO(pivots: pivots)
    }

    @Sendable
    func create(req: Request) async throws -> MealResponseDTO {
        let payload = try req.auth.require(UserPayload.self)
        try CreateMealDTO.validate(content: req)
        let dto = try req.content.decode(CreateMealDTO.self)

        let meal = dto.toModel(userID: payload.id)
        try await meal.save(on: req.db)
        let mealID = try meal.requireID()

        if let foodInputs = dto.foods {
            for item in foodInputs {
                let food = try await resolveFood(from: item, on: req)
                let foodID = try food.requireID()
                let resolved = resolveQuantities(
                    units: item.quantityInUnits,
                    grams: item.quantityInGrams,
                    countingUnitInG: food.countingUnitInG
                )
                let pivot = MealFood(
                    quantityInUnits: resolved.units,
                    quantityInGrams: resolved.grams,
                    mealID: mealID,
                    foodID: foodID
                )
                try await pivot.save(on: req.db)
            }
        }

        let pivots = try await loadMealPivots(for: meal, on: req.db)
        return try meal.toResponseDTO(pivots: pivots)
    }

    @Sendable
    func update(req: Request) async throws -> MealResponseDTO {
        let payload = try req.auth.require(UserPayload.self)
        let dto = try req.content.decode(UpdateMealDTO.self)
        let meal = try await findOwnedMeal(req: req, userID: payload.id)
        if let name = dto.name { meal.name = name }
        if let type = dto.type { meal.type = type }
        if let date = dto.date { meal.date = date }
        try await meal.save(on: req.db)
        let pivots = try await loadMealPivots(for: meal, on: req.db)
        return try meal.toResponseDTO(pivots: pivots)
    }

    @Sendable
    func delete(req: Request) async throws -> HTTPStatus {
        let payload = try req.auth.require(UserPayload.self)
        let meal = try await findOwnedMeal(req: req, userID: payload.id)
        try await meal.delete(on: req.db)
        return .noContent
    }

    @Sendable
    func addFood(req: Request) async throws -> MealResponseDTO {
        let payload = try req.auth.require(UserPayload.self)
        try AddMealFoodDTO.validate(content: req)
        let dto = try req.content.decode(AddMealFoodDTO.self)
        let meal = try await findOwnedMeal(req: req, userID: payload.id)
        let mealID = try meal.requireID()
        guard let food = try await Food.find(dto.foodID, on: req.db) else {
            throw Abort(.notFound, reason: "Food not found")
        }
        let resolved = resolveQuantities(
            units: dto.quantityInUnits,
            grams: dto.quantityInGrams,
            countingUnitInG: food.countingUnitInG
        )
        let pivot = MealFood(
            quantityInUnits: resolved.units,
            quantityInGrams: resolved.grams,
            mealID: mealID,
            foodID: dto.foodID
        )
        try await pivot.save(on: req.db)
        let pivots = try await loadMealPivots(for: meal, on: req.db)
        return try meal.toResponseDTO(pivots: pivots)
    }

    @Sendable
    func updateFood(req: Request) async throws -> MealResponseDTO {
        let payload = try req.auth.require(UserPayload.self)
        let dto = try req.content.decode(UpdateMealFoodDTO.self)
        let meal = try await findOwnedMeal(req: req, userID: payload.id)
        let mealID = try meal.requireID()
        guard let mealFoodID = req.parameters.get("mealFoodID", as: UUID.self),
              let pivot = try await MealFood.query(on: req.db)
                .filter(\.$id == mealFoodID)
                .filter(\.$meal.$id == mealID)
                .with(\.$food)
                .first() else {
            throw Abort(.notFound, reason: "Meal food item not found")
        }
        let targetUnits: Int? = dto.quantityInGrams != nil && dto.quantityInUnits == nil
                    ? nil
                    : (dto.quantityInUnits ?? pivot.quantityInUnits)
                let targetGrams: Int? = dto.quantityInGrams ?? (dto.quantityInUnits != nil ? nil : pivot.quantityInGrams)
                let resolved = resolveQuantities(
                    units: targetUnits,
                    grams: targetGrams,
                    countingUnitInG: pivot.food.countingUnitInG
        )
        pivot.quantityInUnits = resolved.units
        pivot.quantityInGrams = resolved.grams
        try await pivot.save(on: req.db)
        let pivots = try await loadMealPivots(for: meal, on: req.db)
        return try meal.toResponseDTO(pivots: pivots)
    }

    @Sendable
    func removeFood(req: Request) async throws -> HTTPStatus {
        let payload = try req.auth.require(UserPayload.self)
        let meal = try await findOwnedMeal(req: req, userID: payload.id)
        let mealID = try meal.requireID()
        guard let mealFoodID = req.parameters.get("mealFoodID", as: UUID.self),
              let pivot = try await MealFood.query(on: req.db)
                .filter(\.$id == mealFoodID)
                .filter(\.$meal.$id == mealID)
                .first() else {
            throw Abort(.notFound, reason: "Meal food item not found")
        }
        try await pivot.delete(on: req.db)
        return .noContent
    }

    private func findOwnedMeal(req: Request, userID: UUID) async throws -> Meal {
        guard let mealID = req.parameters.get("mealID", as: UUID.self),
              let meal = try await Meal.find(mealID, on: req.db),
              meal.$user.id == userID else {
            throw Abort(.notFound, reason: "Meal not found")
        }
        return meal
    }

    private func loadMealPivots(for meal: Meal, on db: any Database) async throws -> [MealFood] {
        let mealID = try meal.requireID()
        return try await MealFood.query(on: db)
            .filter(\.$meal.$id == mealID)
            .with(\.$food)
            .all()
    }

    private func resolveQuantities(
        units: Int?,
        grams: Int?,
        countingUnitInG: Int
    ) -> (units: Int, grams: Int) {
        let unitGrams = max(1, countingUnitInG)
        if let providedUnits = units, providedUnits > 0 {
            let computedGrams = grams ?? (providedUnits * unitGrams)
            return (units: providedUnits, grams: max(1, computedGrams))
        }
        let providedGrams = max(1, grams ?? unitGrams)
        let computedUnits = max(1, Int((Double(providedGrams) / Double(unitGrams)).rounded()))
        return (units: computedUnits, grams: providedGrams)
    }
    
    private func resolveFood(from item: MealFoodInputDTO, on req: Request) async throws -> Food {
        if let existingID = item.foodID {
            guard let food = try await Food.find(existingID, on: req.db) else {
                throw Abort(.notFound, reason: "Food not found")
            }
            return food
        }

        if let newFoodDTO = item.newFood {
            guard try await FoodGroup.find(newFoodDTO.foodGroupID, on: req.db) != nil else {
                throw Abort(.notFound, reason: "Food group not found")
            }
            let food = newFoodDTO.toModel()
            try await food.save(on: req.db)
            return food
        }

        throw Abort(.badRequest, reason: "Provide either foodID or newFood")
    }
}

private extension Sequence {
    func asyncMap<T>(_ transform: (Element) async throws -> T) async rethrows -> [T] {
        var results: [T] = []
        results.reserveCapacity(underestimatedCount)
        for element in self {
            try await results.append(transform(element))
        }
        return results
    }
}


