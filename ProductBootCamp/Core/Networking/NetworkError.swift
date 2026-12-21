//
//  NetworkError.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import Foundation

enum NetworkError: LocalizedError, Sendable {
    case invalidURL
    case invalidResponse
    case requestFailed(statusCode: Int)
    case decodingFailed
    case underlyingError(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The API URL is invalid."

        case .invalidResponse:
            return "The server returned an invalid response."

        case .requestFailed(let statusCode):
            return "Request failed with status code \(statusCode)."

        case .decodingFailed:
            return "Unable to process the server response."

        case .underlyingError(let message):
            return message
        }
    }
}
