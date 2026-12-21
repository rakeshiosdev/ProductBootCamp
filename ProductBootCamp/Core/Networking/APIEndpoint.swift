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

    var url: URL? {
        switch self {
        case .products:
            URL(string: "\(Self.baseURL)/products?limit=20&skip=0")
        }
    }
}
