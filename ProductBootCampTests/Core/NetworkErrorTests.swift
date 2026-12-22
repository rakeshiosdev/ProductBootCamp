//
//  NetworkErrorTests.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 22/12/26.
//

import Foundation
@testable import ProductBootCamp
import Testing

@MainActor
@Suite("NetworkError")
struct NetworkErrorTests {
    @Test("Each case has a user-facing description", arguments: [
        (NetworkError.invalidURL, "The API URL is invalid."),
        (.invalidResponse, "The server returned an invalid response."),
        (.requestFailed(statusCode: 404), "Request failed with status code 404."),
        (.decodingFailed, "Unable to process the server response."),
        (.underlyingError("Offline"), "Offline")
    ])
    func description(error: NetworkError, expected: String) {
        #expect(error.errorDescription == expected)
        #expect((error as any Error).localizedDescription == expected)
    }
}
