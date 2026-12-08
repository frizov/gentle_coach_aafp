//
//  PhysicalActivityCategoryController.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent
import Vapor
import JWT

struct PhysicalActivityCategoryController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let categories = routes.grouped("physical-activity-categories")
        categories.get(use: index)
        categories.group(":categoryID") { category in
            category.get(use: show)
        }
        let privateRoutes = categories.grouped(JWTMiddleware())
        privateRoutes.post(use: create)
        privateRoutes.group(":categoryID") { category in
            category.put(use: update)
            category.delete(use: delete)
        }
    }

    @Sendable
    func index(req: Request) async throws -> [PhysicalActivityCategoryResponseDTO] {
        let categories = try await PhysicalActivityCategory.query(on: req.db).all()
        return try categories.map { try $0.toResponseDTO() }
    }

    @Sendable
    func show(req: Request) async throws -> PhysicalActivityCategoryResponseDTO {
        guard let categoryID = req.parameters.get("categoryID", as: UUID.self),
              let category = try await PhysicalActivityCategory.find(categoryID, on: req.db) else {
            throw Abort(.notFound, reason: "Physical activity category not found")
        }
        return try category.toResponseDTO()
    }

    @Sendable
    func create(req: Request) async throws -> PhysicalActivityCategoryResponseDTO {
        _ = try req.auth.require(UserPayload.self)
        try CreatePhysicalActivityCategoryDTO.validate(content: req)
        let dto = try req.content.decode(CreatePhysicalActivityCategoryDTO.self)
        let category = dto.toModel()
        try await category.save(on: req.db)
        return try category.toResponseDTO()
    }

    @Sendable
    func update(req: Request) async throws -> PhysicalActivityCategoryResponseDTO {
        _ = try req.auth.require(UserPayload.self)
        let dto = try req.content.decode(UpdatePhysicalActivityCategoryDTO.self)
        guard let categoryID = req.parameters.get("categoryID", as: UUID.self),
              let category = try await PhysicalActivityCategory.find(categoryID, on: req.db) else {
            throw Abort(.notFound, reason: "Physical activity category not found")
        }
        if let name = dto.name { category.name = name }
        try await category.save(on: req.db)
        return try category.toResponseDTO()
    }

    @Sendable
    func delete(req: Request) async throws -> HTTPStatus {
        _ = try req.auth.require(UserPayload.self)
        guard let categoryID = req.parameters.get("categoryID", as: UUID.self),
              let category = try await PhysicalActivityCategory.find(categoryID, on: req.db) else {
            throw Abort(.notFound, reason: "Physical activity category not found")
        }
        try await category.delete(on: req.db)
        return .noContent
    }
}
