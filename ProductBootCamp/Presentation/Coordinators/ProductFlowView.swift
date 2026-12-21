//
//  ProductFlowView.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import SwiftUI

struct ProductFlowView: View {
    @Bindable var coordinator: ProductCoordinator

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            ProductListView(viewModel: coordinator.productListViewModel())
                .navigationDestination(for: ProductRoute.self) { route in
                    destination(for: route)
                }
        }
    }

    @ViewBuilder
    private func destination(for route: ProductRoute) -> some View {
        switch route {
        case .details(let productID):
            ProductDetailView(
                viewModel: coordinator.makeProductDetailsViewModel(productID: productID)
            )
        }
    }
}
