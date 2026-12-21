//
//  ProductListView.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import SwiftUI

struct ProductListView: View {
    @State private var viewModel: ProductListViewModel
    init(viewModel: ProductListViewModel) {
        _viewModel = State(initialValue: viewModel)
    }
    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.products.isEmpty {
                LoadingView()
            } else if let errorMessage = viewModel.errorMessage,
                      viewModel.products.isEmpty {
                ErrorView(message: errorMessage) {
                    Task {
                        await viewModel.retry()
                    }
                }
            } else if viewModel.products.isEmpty {
                ContentUnavailableView(
                    "No Product Found",
                    systemImage: "basket.fill",
                    description: Text("There are no product to display.")
                )
            } else {
                List(viewModel.products) { product in
                    Button {
                        viewModel.selectProduct(product)
                    } label: {
                        Text(product.title)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .navigationTitle("Products")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await viewModel.loadProducts()
        }
    }
}
