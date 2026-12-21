//
//  ProductMapper.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import Foundation

enum ProductMapper {
    static func toDomain(_ dto: ProductDTO) -> Product {
        Product(
            id: dto.id,
            title: dto.title,
            description: dto.description,
            category: dto.category,
            price: dto.price,
            discountPercentage: dto.discountPercentage,
            rating: dto.rating,
            stock: dto.stock,
            brand: dto.brand,
            thumbnail: URL(string: dto.thumbnail),
            images: dto.images.compactMap(URL.init(string:))
        )
    }

    static func toDomain(_ response: ProductResponseDTO) -> [Product] {
        response.products.map(toDomain)
    }
}
