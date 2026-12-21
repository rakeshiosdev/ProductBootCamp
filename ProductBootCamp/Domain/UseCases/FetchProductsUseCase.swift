//
//  FetchProductsUseCase.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import Foundation

protocol FetchProductsUseCaseProtocol: Sendable {
    func execute() async throws -> [Product]
}

struct FetchProductsUseCase: FetchProductsUseCaseProtocol {
    private let repository: ProductRepository

    init(repository: any ProductRepository) {
        self.repository = repository
    }

    func execute() async throws -> [Product] {
        try await repository.fetchProducts()
    }
}
