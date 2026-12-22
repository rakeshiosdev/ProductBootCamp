//
//  ProductMapperTests.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 22/12/26.
//

import Foundation
@testable import ProductBootCamp
import Testing

@MainActor
@Suite("Mappers")
struct ProductMapperTests {
    @Test("Maps every field of the mock product")
    func allFields() {
        let product = ProductMapper.toDomain(Fixtures.page.products[0])
        let base = "https://cdn.dummyjson.com/product-images/beauty/essence-mascara-lash-princess"

        #expect(product.id == 1)
        #expect(product.title == "Essence Mascara Lash Princess")
        #expect(product.description.hasPrefix("The Essence Mascara Lash Princess is a popular mascara"))
        #expect(product.category == "beauty")
        #expect(product.price == 9.99)
        #expect(product.discountPercentage == 10.48)
        #expect(product.rating == 2.56)
        #expect(product.stock == 99)
        #expect(product.brand == "Essence")
        #expect(product.thumbnail?.absoluteString == "\(base)/thumbnail.webp")
        #expect(product.images.map(\.absoluteString) == ["\(base)/1.webp"])
        #expect(product.reviews.map(\.rating) == [3, 4, 5])
        #expect(product.reviews.first == Review(
            rating: 3, comment: "Would not recommend!", reviewerName: "Eleanor Collins"
        ))
    }

    @Test("Maps the mock page to domain products")
    func mockPage() {
        let products = ProductMapper.toDomain(Fixtures.page)

        #expect(products.map(\.title) == ["Essence Mascara Lash Princess", "Eyeshadow Palette with Mirror"])
        #expect(products.map(\.price) == [9.99, 19.99])
    }

    @Test("Keeps a nil brand and empty collections")
    func emptyValues() {
        let product = ProductMapper.toDomain(Fixtures.productDTO(brand: .some(nil), images: [], reviews: []))

        #expect(product.brand == nil)
        #expect(product.images.isEmpty)
        #expect(product.reviews.isEmpty)
    }

    @Test("An empty thumbnail maps to nil and empty image strings are dropped")
    func emptyURLs() {
        let dto = Fixtures.productDTO(
            thumbnail: "",
            images: ["", "https://example.com/a.png", "", "https://example.com/b.png"]
        )

        let product = ProductMapper.toDomain(dto)

        #expect(product.thumbnail == nil)
        #expect(product.images.map(\.lastPathComponent) == ["a.png", "b.png"])
    }

    @Test("A malformed URL string is dropped")
    func invalidURL() {
        let product = ProductMapper.toDomain(Fixtures.productDTO(thumbnail: "http://[", images: ["http://["]))

        #expect(product.thumbnail == nil)
        #expect(product.images.isEmpty)
    }

    @Test("Numeric boundaries pass through unchanged", arguments: [(0.0, 0), (-1.0, -1), (1e12, Int.max)])
    func boundaries(price: Double, stock: Int) {
        let product = ProductMapper.toDomain(Fixtures.productDTO(price: price, stock: stock))

        #expect(product.price == price)
        #expect(product.stock == stock)
    }

    @Test("Review order and duplicates are preserved")
    func reviews() {
        let reviews = [Fixtures.reviewDTO(rating: 1), Fixtures.reviewDTO(rating: 5), Fixtures.reviewDTO(rating: 1)]

        let product = ProductMapper.toDomain(Fixtures.productDTO(reviews: reviews))

        #expect(product.reviews.map(\.rating) == [1, 5, 1])
    }

    @Test("Maps a page in order", arguments: [[], [3], [3, 1, 2]])
    func page(ids: [Int]) {
        let response = ProductResponseDTO(
            products: ids.map { Fixtures.productDTO(id: $0) }, total: ids.count, skip: 0, limit: 20
        )

        #expect(ProductMapper.toDomain(response).map(\.id) == ids)
    }

    @Test("Detail mapper matches the product mapper")
    func detail() {
        let dto = Fixtures.productDTO(reviews: [Fixtures.reviewDTO()])

        #expect(ProductDetailMapper.map(from: dto) == ProductMapper.toDomain(dto))
    }
}
