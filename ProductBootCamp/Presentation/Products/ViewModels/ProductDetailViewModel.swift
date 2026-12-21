//
//  ProductDetailViewModel.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class ProductDetailsViewModel {
    let product: Product

    init(
        product: Product,
        useCase: FetchProductDetailsUseCase = FetchProductDetailsUseCase()
    ) {
        self.product = useCase.execute(product: product)
    }
}
