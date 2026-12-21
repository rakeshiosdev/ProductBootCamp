//
//  ProductListViewModel.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class ProductListViewModel {
    private let fetchProductsUseCase: FetchProductsUseCaseProtocol
    private let onSelectProduct: @MainActor (Product) -> Void
    private(set) var products: [Product] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    init(
        fetchProductsUseCase: FetchProductsUseCaseProtocol,
        onSelectProduct: @escaping @MainActor (Product) -> Void
    ) {
        self.fetchProductsUseCase = fetchProductsUseCase
        self.onSelectProduct = onSelectProduct
    }
    func selectProduct(_ product: Product) {
        onSelectProduct(product)
    }
    func loadProducts() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer {
            isLoading = false
        }
        do {
            products = try await fetchProductsUseCase.execute()
        } catch is CancellationError {
            // A cancelled request should not be presented as an error.
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    func refreshProducts() async {
        await loadProducts()
    }
    func retry() async {
        await loadProducts()
    }
}
