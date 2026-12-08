//
//  JWTMiddleware.swift
//  back
//
//  Created by Filip Rizov on 07/12/2026.
//

import Vapor
import JWT

final class JWTMiddleware: Middleware {
    func respond(to request: Request, chainingTo next: any Responder) -> EventLoopFuture<Response> {
        
        //get token from https headers Authorization
        guard let token = request.headers.bearerAuthorization?.token else {
            return request.eventLoop.future(error: Abort(.unauthorized, reason: "Missing token."))
        }
        
        // creates a hash
        let signer = JWTSigner.hs256(key: "SECRETKEY")
        
        //object to get user
        let payload: UserPayload
        
        do {
            // get user from token
            payload = try signer.verify(token, as: UserPayload.self) //cast String(token)
        } catch {
            return request.eventLoop.future(error: Abort(.unauthorized, reason: "Invalid token."))
        }
        
        //save user from payload
        request.auth.login(payload)
        
        //continue to controller/next
        return next.respond(to: request)
    }
}

