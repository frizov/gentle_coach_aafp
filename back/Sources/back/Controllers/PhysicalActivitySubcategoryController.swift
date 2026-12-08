//
//  PhysicalActivitySubcategoryController.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent
import Vapor
import JWT

struct PhysicalActivitySubcategoryController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let subcategories = routes.grouped("physical-activity-subcategories")
        subcategories.get(use: index)
        subcategories.group(":subcategoryID") { subcategory in
            subcategory.get(use: show)
        }
        let privateRoutes = subcategories.grouped(JWTMiddleware())
        privateRoutes.post(use: create)
        privateRoutes.group(":subcategoryID") { subcategory in
            subcategory.put(use: update)
            subcategory.delete(use: delete)
        }
    }

    @Sendable
    func index(req: Request) async throws -> [PhysicalActivitySubcategoryResponseDTO] {
        var query = PhysicalActivitySubcategory.query(on: req.db)
        if let categoryID = req.query[UUID.self, at: "categoryID"] {
            query = query.filter(\.$category.$id == categoryID)
        }
        let subcategories = try await query.all()
        return try subcategories.map { try $0.toResponseDTO() }
    }

    @Sendable
    func show(req: Request) async throws -> PhysicalActivitySubcategoryResponseDTO {
        guard let subcategoryID = req.parameters.get("subcategoryID", as: UUID.self),
              let subcategory = try await PhysicalActivitySubcategory.find(subcategoryID, on: req.db) else {
            throw Abort(.notFound, reason: "Physical activity subcategory not found")
        }
        return try subcategory.toResponseDTO()
    }

    @Sendable
    func create(req: Request) async throws -> PhysicalActivitySubcategoryResponseDTO {
        _ = try req.auth.require(UserPayload.self)
        try CreatePhysicalActivitySubcategoryDTO.validate(content: req)
        let dto = try req.content.decode(CreatePhysicalActivitySubcategoryDTO.self)
        guard try await PhysicalActivityCategory.find(dto.categoryID, on: req.db) != nil else {
            throw Abort(.notFound, reason: "Physical activity category not found")
        }
        let subcategory = dto.toModel()
        try await subcategory.save(on: req.db)
        return try subcategory.toResponseDTO()
    }

    @Sendable
    func update(req: Request) async throws -> PhysicalActivitySubcategoryResponseDTO {
        _ = try req.auth.require(UserPayload.self)
        let dto = try req.content.decode(UpdatePhysicalActivitySubcategoryDTO.self)
        guard let subcategoryID = req.parameters.get("subcategoryID", as: UUID.self),
              let subcategory = try await PhysicalActivitySubcategory.find(subcategoryID, on: req.db) else {
            throw Abort(.notFound, reason: "Physical activity subcategory not found")
        }
        if let name = dto.name { subcategory.name = name }
        if let zenGrade = dto.zenGrade { subcategory.zenGrade = zenGrade }
        if let calorieBurn = dto.calorieBurn { subcategory.calorieBurn = calorieBurn }
        if let categoryID = dto.categoryID {
            guard try await PhysicalActivityCategory.find(categoryID, on: req.db) != nil else {
                throw Abort(.notFound, reason: "Physical activity category not found")
            }
            subcategory.$category.id = categoryID
        }
        try await subcategory.save(on: req.db)
        return try subcategory.toResponseDTO()
    }

    @Sendable
    func delete(req: Request) async throws -> HTTPStatus {
        _ = try req.auth.require(UserPayload.self)
        guard let subcategoryID = req.parameters.get("subcategoryID", as: UUID.self),
              let subcategory = try await PhysicalActivitySubcategory.find(subcategoryID, on: req.db) else {
            throw Abort(.notFound, reason: "Physical activity subcategory not found")
        }
        try await subcategory.delete(on: req.db)
        return .noContent
    }
}
