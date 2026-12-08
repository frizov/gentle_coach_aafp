//
//  UserController.swift
//  back
//
//  Created by Filip Rizov on 07/12/2026.
//

import Fluent
import Vapor
import JWT

struct UserController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        routes.post("login", use: login)
        routes.post("register", use: create)

        let users = routes.grouped("users")

        let privateRoutes = users.grouped(JWTMiddleware())
        privateRoutes.get("profile", use: profile)
        privateRoutes.put("profile", use: updateProfile)
    }

    @Sendable
    func create(req: Request) async throws -> UserResponseDTO {
        try CreateUserDTO.validate(content: req)
        var newUser = try req.content.decode(CreateUserDTO.self)
        newUser.password = try Bcrypt.hash(newUser.password)

        let userToSave = newUser.toModel()
        try await userToSave.save(on: req.db)

        if let preferenceIDs = newUser.foodPreferenceIDs, let userID = userToSave.id {
            for preferenceID in Set(preferenceIDs) {
                let link = UserFoodPreference(userID: userID, foodPreferenceID: preferenceID)
                try await link.save(on: req.db)
            }
        }

        return userToSave.toDTO()
    }

    @Sendable
    func login(req: Request) async throws -> AuthDTO {
        let userRequest = try req.content.decode(LoginRequestDTO.self)

        guard let userDB = try await User
            .query(on: req.db)
            .filter(\.$email == userRequest.email)
            .first() else {
            throw Abort(.notFound, reason: "Authentification failed")
        }

        guard try Bcrypt.verify(userRequest.password, created: userDB.password) else {
            throw Abort(.notFound, reason: "Authentification failed")
        }

        let payload = UserPayload(id: userDB.id!)
        let signer = JWTSigner.hs256(key: "SECRETKEY")
        let jwToken = try signer.sign(payload)

        return AuthDTO(token: jwToken)
    }

    @Sendable
    func profile(req: Request) async throws -> UserResponseDTO {
        let payload = try req.auth.require(UserPayload.self)

        guard let userDB = try await User.find(payload.id, on: req.db) else {
            throw Abort(.notFound, reason: "User not found")
        }

        return userDB.toDTO()
    }
    
    @Sendable
    func updateProfile(req: Request) async throws -> UserResponseDTO {
        let payload = try req.auth.require(UserPayload.self)
        let updateData = try req.content.decode(UpdateUserDTO.self)

        guard let userDB = try await User.find(payload.id, on: req.db) else {
            throw Abort(.notFound, reason: "User not found")
        }

        if let firstName = updateData.firstName {
            userDB.firstName = firstName
        }
        if let lastName = updateData.lastName {
            userDB.lastName = lastName
        }
        if let email = updateData.email {
            userDB.email = email
        }
        if let password = updateData.password, !password.isEmpty {
            userDB.password = try Bcrypt.hash(password)
        }
        if let sex = updateData.sex {
            userDB.sex = sex
        }
        if let height = updateData.height {
            userDB.height = height
        }
        if let weight = updateData.weight {
            userDB.weight = weight
        }

        try await userDB.save(on: req.db)

        if let preferenceIDs = updateData.foodPreferenceIDs, let userID = userDB.id {
            try await UserFoodPreference.query(on: req.db)
                .filter(\.$user.$id == userID)
                .delete()

            for preferenceID in Set(preferenceIDs) {
                let link = UserFoodPreference(userID: userID, foodPreferenceID: preferenceID)
                try await link.save(on: req.db)
            }
        }

        return userDB.toDTO()
    }
    
    
}
