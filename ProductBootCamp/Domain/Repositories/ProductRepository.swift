//
//  ProductRepository.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

protocol ProductRepository: Sendable {
    func fetchProducts(limit: Int, skip: Int) async throws -> [Product]
    func fetchProductDetails(productID: Int) async throws -> Product
}
