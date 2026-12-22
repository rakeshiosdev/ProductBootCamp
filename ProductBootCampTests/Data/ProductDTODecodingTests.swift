//
//  ProductDTODecodingTests.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 22/12/26.
//

import Foundation
@testable import ProductBootCamp
import Testing

@MainActor
@Suite("DTO decoding")
struct ProductDTODecodingTests {
    private func decodeProduct(_ object: [String: Any]) throws -> ProductDTO {
        try JSONDecoder().decode(ProductDTO.self, from: Fixtures.json(object))
    }
    
    @Test("Decodes page metadata and nested products")
    func page() throws {
        let response = try JSONDecoder().decode(ProductResponseDTO.self, from: Fixtures.pageData)
        
        #expect(response.total == 194)
        #expect(response.skip == 0)
        #expect(response.limit == 2)
        #expect(response.products.map(\.id) == [1, 2])
        #expect(response.products.map(\.brand) == ["Essence", "Glamour Beauty"])
        #expect(response.products.map(\.reviews.count) == [3, 3])
    }
    
    @Test("A missing or null brand decodes as nil", arguments: [true, false])
    func optionalBrand(useNull: Bool) throws {
        var object = try Fixtures.productObject()
        object["brand"] = useNull ? NSNull() : nil
        
        #expect(try decodeProduct(object).brand == nil)
    }
    
    @Test("Every non-optional field is required", arguments: [
        "id", "title", "description", "category", "price", "discountPercentage",
        "rating", "stock", "thumbnail", "images", "reviews"
    ])
    func requiredField(key: String) throws {
        var object = try Fixtures.productObject()
        object[key] = nil
        
        #expect(throws: DecodingError.self) { try decodeProduct(object) }
    }
    
    @Test("Unknown fields are ignored")
    func extraFields() throws {
        var object = try Fixtures.productObject()
        object["sku"] = "ABC"
        
        #expect(try decodeProduct(object).id == 1)
    }
}
