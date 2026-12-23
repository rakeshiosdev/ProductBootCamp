//
//  ProductViewModelFactory.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 23/12/26.
//

import Foundation

@MainActor
protocol ProductViewModelFactory {
    func makeList(onSelect: @escaping @MainActor (Product) -> Void) -> ProductListViewModel
    func makeDetails(productID: Int) -> ProductDetailsViewModel
}

struct DefaultProductViewModelFactory: ProductViewModelFactory {
    let fetchProductsUseCase: FetchProductsUseCaseProtocol
    let fetchProductDetailsUseCase: FetchProductDetailsUseCaseProtocol

    func makeList(onSelect: @escaping @MainActor (Product) -> Void) -> ProductListViewModel {
        ProductListViewModel(fetchProductsUseCase: fetchProductsUseCase,
                             onSelectProduct: onSelect)
    }

    func makeDetails(productID: Int) -> ProductDetailsViewModel {
        ProductDetailsViewModel(productID: productID,
                                fetchProductDetailsUseCase: fetchProductDetailsUseCase)
    }
}
