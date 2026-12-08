//
//  UserPayload.swift
//  back
//
//  Created by Filip Rizov on 07/12/2026.
//

import Foundation
import Vapor
import JWT

struct UserPayload: JWTPayload, Authenticatable {
    var id: UUID
    var expiration: Date
    
    init(id: UUID) {
        self.id = id
        expiration = Date().addingTimeInterval(3600 * 24)
    }
    
    func verify(using signer: JWTSigner) throws {
        if expiration < Date() {
            throw JWTError.invalidJWK
        }
    }
}
