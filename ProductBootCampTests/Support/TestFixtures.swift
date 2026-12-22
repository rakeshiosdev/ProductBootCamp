//
//  TestFixtures.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 22/12/26.
//

import Foundation
@testable import ProductBootCamp

private final class BundleToken {}

enum Fixtures {
    static var pageData: Data {
        let bundle = Bundle(for: BundleToken.self)

        print("Test bundle:", bundle.bundlePath)
        guard let url = Bundle(for: BundleToken.self).url(forResource: "products", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            fatalError("products.json is missing from the test bundle")
        }
        return data
    }

    static var page: ProductResponseDTO {
        do {
            return try JSONDecoder().decode(ProductResponseDTO.self, from: pageData)
        } catch {
            fatalError("products.json could not be decoded: \(error)")
        }
    }

    private static var template: ProductDTO { page.products[0] }

    static func product(id: Int = 1, title: String? = nil) -> Product {
        ProductMapper.toDomain(productDTO(id: id, title: title))
    }

    static func products(_ ids: ClosedRange<Int>) -> [Product] {
        ids.map { product(id: $0) }
    }

    static func reviewDTO(rating: Int = 5) -> ReviewDTO {
        let review = template.reviews[0]
        return ReviewDTO(rating: rating, comment: review.comment, reviewerName: review.reviewerName)
    }

    static func productDTO(
        id: Int? = nil,
        title: String? = nil,
        price: Double? = nil,
        stock: Int? = nil,
        brand: String?? = nil,
        thumbnail: String? = nil,
        images: [String]? = nil,
        reviews: [ReviewDTO]? = nil
    ) -> ProductDTO {
        let base = template
        return ProductDTO(
            id: id ?? base.id,
            title: title ?? base.title,
            description: base.description,
            category: base.category,
            price: price ?? base.price,
            discountPercentage: base.discountPercentage,
            rating: base.rating,
            stock: stock ?? base.stock,
            brand: brand ?? base.brand,
            thumbnail: thumbnail ?? base.thumbnail,
            images: images ?? base.images,
            reviews: reviews ?? base.reviews
        )
    }

    static func productObject(id: Int = 1) throws -> [String: Any] {
        let root = try JSONSerialization.jsonObject(with: pageData) as? [String: Any]
        guard var object = (root?["products"] as? [[String: Any]])?.first else {
            throw StubError(message: "products.json has no products")
        }
        object["id"] = id
        return object
    }

    static func json(_ object: Any) throws -> Data {
        try JSONSerialization.data(withJSONObject: object)
    }
}

struct StubError: LocalizedError, Equatable {
    var message = "Stub failure"
    var errorDescription: String? { message }
}
