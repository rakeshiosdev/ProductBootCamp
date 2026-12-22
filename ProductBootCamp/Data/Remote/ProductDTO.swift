//
//  ProductDTO.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import Foundation

nonisolated struct ProductResponseDTO: Decodable, Sendable {
    let products: [ProductDTO]
    let total: Int
    let skip: Int
    let limit: Int
}

nonisolated struct ProductDTO: Decodable, Sendable {
    let id: Int
    let title: String
    let description: String
    let category: String
    let price: Double
    let discountPercentage: Double
    let rating: Double
    let stock: Int
    let brand: String?
    let thumbnail: String
    let images: [String]
    let reviews: [ReviewDTO]
}

nonisolated struct ReviewDTO: Sendable, Decodable {
    let rating: Int
    let comment: String
    let reviewerName: String
}
