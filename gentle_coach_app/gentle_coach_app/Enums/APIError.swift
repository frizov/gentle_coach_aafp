//
//  APIError.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 09/12/2026.
//

import Foundation

enum APIError: LocalizedError {
    case invalidResponse
    case httpError(statusCode: Int, message: String)
    case emptyResponse

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid HTTP response."
        case .httpError(let statusCode, let message):
            return "HTTP error \(statusCode) : \(message)"
        case .emptyResponse:
            return "Empty reply from server."
        }
    }
}
