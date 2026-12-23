//
//  APIEndpoint.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import Foundation

nonisolated enum APIEndpoint: Sendable {
    private static let baseURL = "https://dummyjson.com"

    case products(limit: Int, skip: Int)
    case productDetail(productID: Int)

    var url: URL? {
        switch self {
        case .products(let limit, let skip):
            URL(string: "\(Self.baseURL)/products?limit=\(limit)&skip=\(skip)")
        case .productDetail(let productID):
            URL(string: "\(Self.baseURL)/products/\(productID)")
        }
    }
}
