//
//  NetworkClient.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import Foundation

protocol NetworkClientProtocol: Sendable {
    func request<T: Decodable & Sendable>(
        _ type: T.Type,
        from endpoint: APIEndpoint
    ) async throws -> T
}

actor NetworkClient: NetworkClientProtocol {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func request<T: Decodable & Sendable>(
        _ type: T.Type,
        from endpoint: APIEndpoint
    ) async throws -> T {
        guard let url = endpoint.url else {
            throw NetworkError.invalidURL
        }

        do {
            let (data, response) = try await session.data(from: url)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.invalidResponse
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                throw NetworkError.requestFailed(
                    statusCode: httpResponse.statusCode
                )
            }

            do {
                return try JSONDecoder().decode(T.self, from: data)
            } catch {
                throw NetworkError.decodingFailed
            }
        } catch let error as NetworkError {
            throw error
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            throw NetworkError.underlyingError(error.localizedDescription)
        }
    }
}
