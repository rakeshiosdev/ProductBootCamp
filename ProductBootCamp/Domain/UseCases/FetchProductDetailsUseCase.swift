//
//  FetchProductDetailsUseCase.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import Foundation

protocol FetchProductDetailsUseCaseProtocol: Sendable {
    func execute(productID: Int) async throws -> Product
}

struct FetchProductDetailsUseCase: FetchProductDetailsUseCaseProtocol {
    private let repository: ProductRepository

    init(repository: any ProductRepository) {
        self.repository = repository
    }

    func execute(productID: Int) async throws -> Product {
        try await repository.fetchProductDetails(productID: productID)
    }
}
