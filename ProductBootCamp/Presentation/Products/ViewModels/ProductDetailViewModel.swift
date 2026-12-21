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
    let productID: Int
    private let fetchProductDetailsUseCase: FetchProductDetailsUseCase
    private(set) var product: Product?
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    init(
            productID: Int,
            fetchProductDetailsUseCase: FetchProductDetailsUseCase
        ) {
            self.productID = productID
            self.fetchProductDetailsUseCase = fetchProductDetailsUseCase
        }

        func loadProductDetails() async {
            guard !isLoading else { return }

            isLoading = true
            errorMessage = nil

            defer {
                isLoading = false
            }

            do {
                product = try await fetchProductDetailsUseCase.execute(productID: productID)
            } catch is CancellationError {
                return
            } catch {
                errorMessage = error.localizedDescription
            }
        }
}
