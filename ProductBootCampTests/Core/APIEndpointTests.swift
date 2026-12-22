//
//  APIEndpointTests.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 22/12/26.
//

import Foundation
@testable import ProductBootCamp
import Testing

@MainActor
@Suite("APIEndpoint")
struct APIEndpointTests {
    @Test("Products URL carries limit and skip", arguments: [(20, 0), (20, 40), (0, 0), (1, Int.max)])
    func productsURL(limit: Int, skip: Int) throws {
        let url = try #require(APIEndpoint.products(limit: limit, skip: skip).url)
        let components = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))
        
        #expect(components.scheme == "https")
        #expect(components.host == "dummyjson.com")
        #expect(components.path == "/products")
        #expect(components.queryItems == [
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "skip", value: String(skip))
        ])
    }
    
    @Test("Detail URL contains the product ID and no query", arguments: [1, 194, 0, -1])
    func detailURL(productID: Int) throws {
        let url = try #require(APIEndpoint.productDetail(productID: productID).url)
        
        #expect(url.absoluteString == "https://dummyjson.com/products/\(productID)")
        #expect(url.query == nil)
    }
}
