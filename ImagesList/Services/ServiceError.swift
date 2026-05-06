//
//  ServiceError.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import Foundation

enum ServiceError: LocalizedError {
    case badURL
    case httpError(statusCode: Int)
    case decodingError(Error)

    var errorDescription: String? {
        switch self {
        case .badURL:
            return "Invalid URL"
        case .httpError(let statusCode):
            return "Server returned HTTP \(statusCode)"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        }
    }
}
