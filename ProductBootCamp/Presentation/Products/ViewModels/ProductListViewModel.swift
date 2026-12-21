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
    private let pageSize = 20
    private var hasMore = true

    private(set) var products: [Product] = []
    private(set) var hasLoaded = false
    private(set) var isLoading = false
    private(set) var isLoadingNextPage = false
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

    func loadInitialProducts() async {
        guard !hasLoaded else { return }
        await refreshProducts()
    }

    func refreshProducts() async {
        guard !isLoading, !isLoadingNextPage else { return }
        isLoading = true
        defer { isLoading = false }
        await fetch(skip: 0)
    }

    func loadMoreIfNeeded(after product: Product) async {
        guard product.id == products.last?.id, errorMessage == nil else { return }
        await loadNextPage()
    }

    func retry() async {
        if products.isEmpty {
            await refreshProducts()
        } else {
            await loadNextPage()
        }
    }

    private func loadNextPage() async {
        guard hasMore, !isLoading, !isLoadingNextPage else { return }
        isLoadingNextPage = true
        defer { isLoadingNextPage = false }
        await fetch(skip: products.count)
    }

    private func fetch(skip: Int) async {
        errorMessage = nil
        do {
            let page = try await fetchProductsUseCase.execute(limit: pageSize, skip: skip)
            if skip == 0 {
                products = page
            } else {
                products.append(contentsOf: page)
            }
            hasMore = page.count == pageSize
            hasLoaded = true
        } catch {
            errorMessage = error.localizedDescription
            hasLoaded = true
        }
    }
}
