//
//  ProductRemoteDataSource.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import Foundation

protocol ProductRemoteDataSourceProtocol: Sendable {
    func fetchProducts() async throws -> ProductResponseDTO
}

struct ProductRemoteDataSource: ProductRemoteDataSourceProtocol {
    private let networkClient: any NetworkClientProtocol
    init(networkClient: any NetworkClientProtocol) {
        self.networkClient = networkClient
    }
    func fetchProducts() async throws -> ProductResponseDTO {
        try await networkClient.request(
            ProductResponseDTO.self,
            from: .products
        )
    }
}

