//
//  Product.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import Foundation

nonisolated struct Product: Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    let description: String
    let category: String
    let price: Decimal
    let discountPercentage: Double
    let rating: Double
    let stock: Int
    let brand: String?
    let thumbnail: URL?
    let images: [URL]
    let reviews: [Review]
}

nonisolated struct Review: Hashable, Sendable, Decodable {
    let rating: Int
    let comment: String
    let reviewerName: String
}
