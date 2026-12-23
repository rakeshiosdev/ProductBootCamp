//
//  ProductRepositoryImpl.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import Foundation

struct ProductRepositoryImpl: ProductRepository {
    private let networkClient: NetworkClientProtocol
    init(networkClient: NetworkClientProtocol) {
        self.networkClient = networkClient
    }
    func fetchProducts(limit: Int, skip: Int) async throws -> [Product] {
        let response = try await networkClient.request(ProductResponseDTO.self,
                                                       from: .products(limit: limit, skip: skip))
        return ProductMapper.toDomain(response)
    }
    func fetchProductDetails(productID: Int) async throws -> Product {
        let response = try await networkClient.request(ProductDTO.self, from: .productDetail(productID: productID))
        return ProductDetailMapper.map(from: response)
    }
}
