//
//  APIEndpoint.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import Foundation

enum APIEndpoint: Sendable {
    private static let baseURL = "https://dummyjson.com"

    case products
    case productDetail(productID: Int)

    var url: URL? {
        switch self {
        case .products:
            URL(string: "\(Self.baseURL)/products?limit=20&skip=0")
        case .productDetail(let productID):
            URL(string: "\(Self.baseURL)/products/\(productID)")
        }
    }
}
