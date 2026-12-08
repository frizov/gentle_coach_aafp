//
//  PhysicalActivityController.swift
//  back
//
//  Created by Filip Rizov on 08/12/2026.
//

import Fluent
import Vapor
import JWT

struct PhysicalActivityController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let activities = routes.grouped("physical-activities")
        let privateRoutes = activities.grouped(JWTMiddleware())
        privateRoutes.get(use: index)
        privateRoutes.post(use: create)
        privateRoutes.group(":activityID") { activity in
            activity.get(use: show)
            activity.put(use: update)
            activity.delete(use: delete)
        }
    }

    @Sendable
    func index(req: Request) async throws -> [PhysicalActivityResponseDTO] {
        let payload = try req.auth.require(UserPayload.self)
        let activities = try await PhysicalActivity.query(on: req.db)
            .filter(\.$user.$id == payload.id)
            .all()
        return try activities.map { try $0.toResponseDTO() }
    }

    @Sendable
    func show(req: Request) async throws -> PhysicalActivityResponseDTO {
        let payload = try req.auth.require(UserPayload.self)
        guard let activityID = req.parameters.get("activityID", as: UUID.self),
              let activity = try await PhysicalActivity.find(activityID, on: req.db),
              activity.$user.id == payload.id else {
            throw Abort(.notFound, reason: "Physical activity not found")
        }
        return try activity.toResponseDTO()
    }

    @Sendable
    func create(req: Request) async throws -> PhysicalActivityResponseDTO {
        let payload = try req.auth.require(UserPayload.self)
        try CreatePhysicalActivityDTO.validate(content: req)
        let dto = try req.content.decode(CreatePhysicalActivityDTO.self)
        guard try await PhysicalActivitySubcategory.find(dto.subcategoryID, on: req.db) != nil else {
            throw Abort(.notFound, reason: "Physical activity subcategory not found")
        }
        let activity = dto.toModel(userID: payload.id)
        try await activity.save(on: req.db)
        return try activity.toResponseDTO()
    }

    @Sendable
    func update(req: Request) async throws -> PhysicalActivityResponseDTO {
        let payload = try req.auth.require(UserPayload.self)
        let dto = try req.content.decode(UpdatePhysicalActivityDTO.self)
        guard let activityID = req.parameters.get("activityID", as: UUID.self),
              let activity = try await PhysicalActivity.find(activityID, on: req.db),
              activity.$user.id == payload.id else {
            throw Abort(.notFound, reason: "Physical activity not found")
        }
        if let name = dto.name { activity.name = name }
        if let date = dto.date { activity.date = date }
        if let durationSeconds = dto.durationSeconds { activity.durationSeconds = durationSeconds }
        if let caloriesBurned = dto.caloriesBurned { activity.caloriesBurned = caloriesBurned }
        if let subcategoryID = dto.subcategoryID {
            guard try await PhysicalActivitySubcategory.find(subcategoryID, on: req.db) != nil else {
                throw Abort(.notFound, reason: "Physical activity subcategory not found")
            }
            activity.$subcategory.id = subcategoryID
        }
        try await activity.save(on: req.db)
        return try activity.toResponseDTO()
    }

    @Sendable
    func delete(req: Request) async throws -> HTTPStatus {
        let payload = try req.auth.require(UserPayload.self)
        guard let activityID = req.parameters.get("activityID", as: UUID.self),
              let activity = try await PhysicalActivity.find(activityID, on: req.db),
              activity.$user.id == payload.id else {
            throw Abort(.notFound, reason: "Physical activity not found")
        }
        try await activity.delete(on: req.db)
        return .noContent
    }
}
