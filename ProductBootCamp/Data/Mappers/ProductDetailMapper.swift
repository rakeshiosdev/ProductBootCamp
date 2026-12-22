//
//  ProductDetailMapper.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import Foundation

nonisolated enum ProductDetailMapper {
    static func map(from dto: ProductDTO) -> Product {
        ProductMapper.toDomain(dto)
    }
}
