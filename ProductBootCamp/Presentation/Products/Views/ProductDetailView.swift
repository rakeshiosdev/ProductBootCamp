//
//  ProductDetailView.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import SwiftUI

struct ProductDetailView: View {
    @State private var viewModel: ProductDetailsViewModel
    init(viewModel: ProductDetailsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }
    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView("Loading product...")
            } else if let errorMessage = viewModel.errorMessage {
                ErrorView(message: errorMessage) {
                    Task {
                        await viewModel.loadProductDetails()
                    }
                }
            } else if let product = viewModel.product {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(product.title)
                            .font(.title2.bold())
                        Text(product.description)
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Product Details")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadProductDetails()
        }
    }
}

