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
    private let fetchProductDetailsUseCase: FetchProductDetailsUseCaseProtocol
    private(set) var product: Product?
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    init(
            productID: Int,
            fetchProductDetailsUseCase: FetchProductDetailsUseCaseProtocol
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
                // Artificial delay for loading indicator demonstration.
                try await Task.sleep(for: .seconds(2))
                product = try await fetchProductDetailsUseCase.execute(productID: productID)
            } catch is CancellationError {
                // Not a failure. The screen loads again when it reappears.
            } catch {
                errorMessage = error.localizedDescription
            }
        }
}
