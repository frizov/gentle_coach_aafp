//
//  PhysicalActivityGoalController.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent
import Vapor
import JWT

struct PhysicalActivityGoalController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let goals = routes.grouped("physical-activity-goals")
        let privateRoutes = goals.grouped(JWTMiddleware())
        privateRoutes.get(use: index)
        privateRoutes.post(use: create)
        privateRoutes.group(":goalID") { goal in
            goal.get(use: show)
            goal.put(use: update)
            goal.delete(use: delete)
        }
    }

    @Sendable
    func index(req: Request) async throws -> [PhysicalActivityGoalResponseDTO] {
        let payload = try req.auth.require(UserPayload.self)
        let goals = try await PhysicalActivityGoal.query(on: req.db)
            .filter(\.$user.$id == payload.id)
            .all()
        return try goals.map { try $0.toResponseDTO() }
    }

    @Sendable
    func show(req: Request) async throws -> PhysicalActivityGoalResponseDTO {
        let payload = try req.auth.require(UserPayload.self)
        guard let goalID = req.parameters.get("goalID", as: UUID.self),
              let goal = try await PhysicalActivityGoal.find(goalID, on: req.db),
              goal.$user.id == payload.id else {
            throw Abort(.notFound, reason: "Physical activity goal not found")
        }
        return try goal.toResponseDTO()
    }

    @Sendable
    func create(req: Request) async throws -> PhysicalActivityGoalResponseDTO {
        let payload = try req.auth.require(UserPayload.self)
        try CreatePhysicalActivityGoalDTO.validate(content: req)
        let dto = try req.content.decode(CreatePhysicalActivityGoalDTO.self)
        let goal = dto.toModel(userID: payload.id)
        try await goal.save(on: req.db)
        return try goal.toResponseDTO()
    }

    @Sendable
    func update(req: Request) async throws -> PhysicalActivityGoalResponseDTO {
        let payload = try req.auth.require(UserPayload.self)
        let dto = try req.content.decode(UpdatePhysicalActivityGoalDTO.self)
        guard let goalID = req.parameters.get("goalID", as: UUID.self),
              let goal = try await PhysicalActivityGoal.find(goalID, on: req.db),
              goal.$user.id == payload.id else {
            throw Abort(.notFound, reason: "Physical activity goal not found")
        }
        if let name = dto.name { goal.name = name }
        if let startDate = dto.startDate { goal.startDate = startDate }
        if let endDate = dto.endDate { goal.endDate = endDate }
        if let dailyTarget = dto.dailyTarget { goal.dailyTarget = dailyTarget }
        if let metric = dto.metric { goal.metric = metric }
        try await goal.save(on: req.db)
        return try goal.toResponseDTO()
    }

    @Sendable
    func delete(req: Request) async throws -> HTTPStatus {
        let payload = try req.auth.require(UserPayload.self)
        guard let goalID = req.parameters.get("goalID", as: UUID.self),
              let goal = try await PhysicalActivityGoal.find(goalID, on: req.db),
              goal.$user.id == payload.id else {
            throw Abort(.notFound, reason: "Physical activity goal not found")
        }
        try await goal.delete(on: req.db)
        return .noContent
    }
}
