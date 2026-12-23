//
//  ProductMapper.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import Foundation

nonisolated enum ReviewMapper {
    static func toDomain(_ dto: ReviewDTO) -> Review {
        Review(
            rating: dto.rating,
            comment: dto.comment,
            reviewerName: dto.reviewerName
        )
    }
}

nonisolated enum ProductMapper {
    static func toDomain(_ dto: ProductDTO) -> Product {
        Product(
            id: dto.id,
            title: dto.title,
            description: dto.description,
            category: dto.category,
            price: PriceTransformer.transform(dto.price),
            discountPercentage: dto.discountPercentage,
            rating: dto.rating,
            stock: dto.stock,
            brand: dto.brand,
            thumbnail: URL(string: dto.thumbnail),
            images: dto.images.compactMap(URL.init(string:)),
            reviews: dto.reviews.map(ReviewMapper.toDomain)
        )
    }

    static func toDomain(_ response: ProductResponseDTO) -> [Product] {
        response.products.map(toDomain)
    }
}
