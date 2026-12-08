//
//  FoodGroupController.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent
import Vapor
import JWT

struct FoodGroupController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let groups = routes.grouped("food-groups")
        groups.get(use: index)
        groups.group(":groupID") { group in
            group.get(use: show)
        }
        let privateRoutes = groups.grouped(JWTMiddleware())
        privateRoutes.post(use: create)
        privateRoutes.group(":groupID") { group in
            group.put(use: update)
            group.delete(use: delete)
        }
    }

    @Sendable
    func index(req: Request) async throws -> [FoodGroupResponseDTO] {
        let groups = try await FoodGroup.query(on: req.db).all()
        return try groups.map { try $0.toResponseDTO() }
    }

    @Sendable
    func show(req: Request) async throws -> FoodGroupResponseDTO {
        guard let groupID = req.parameters.get("groupID", as: UUID.self),
              let group = try await FoodGroup.find(groupID, on: req.db) else {
            throw Abort(.notFound, reason: "Food group not found")
        }
        return try group.toResponseDTO()
    }

    @Sendable
    func create(req: Request) async throws -> FoodGroupResponseDTO {
        _ = try req.auth.require(UserPayload.self)
        try CreateFoodGroupDTO.validate(content: req)
        let dto = try req.content.decode(CreateFoodGroupDTO.self)
        let group = dto.toModel()
        try await group.save(on: req.db)
        return try group.toResponseDTO()
    }

    @Sendable
    func update(req: Request) async throws -> FoodGroupResponseDTO {
        _ = try req.auth.require(UserPayload.self)
        let dto = try req.content.decode(UpdateFoodGroupDTO.self)
        guard let groupID = req.parameters.get("groupID", as: UUID.self),
              let group = try await FoodGroup.find(groupID, on: req.db) else {
            throw Abort(.notFound, reason: "Food group not found")
        }
        if let name = dto.name { group.name = name }
        try await group.save(on: req.db)
        return try group.toResponseDTO()
    }

    @Sendable
    func delete(req: Request) async throws -> HTTPStatus {
        _ = try req.auth.require(UserPayload.self)
        guard let groupID = req.parameters.get("groupID", as: UUID.self),
              let group = try await FoodGroup.find(groupID, on: req.db) else {
            throw Abort(.notFound, reason: "Food group not found")
        }
        try await group.delete(on: req.db)
        return .noContent
    }
}
