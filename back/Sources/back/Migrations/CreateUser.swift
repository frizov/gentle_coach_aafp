//
//  CreateUser.swift
//  back
//
//  Created by Filip Rizov on 07/12/2026.
//

import Fluent

struct CreateUser: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database
            .schema(User.schema)
            .id()
            .field(
                "first_name",
                .string,
                .required
            )
            .field(
                "last_name",
                .string,
                .required
            )
            .field(
                "password",
                .string,
                .required
            )
            .field(
                "email",
                .string,
                .required
            )
            .field(
                "birth_date",
                .datetime,
                .required
            )
            .field(
                "sex",
                .string,
                .required
            )
            .field(
                "height_cm",
                .int,
                .required
            )
            .field(
                "weight_kg",
                .int,
                .required
            )
            .field(
                "account_status",
                .bool,
                .required
            )
            .field(
                "created_at",
                .datetime,
                .required
            )
            .unique(on: "email")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database
            .schema(User.schema)
            .delete()
    }
}
