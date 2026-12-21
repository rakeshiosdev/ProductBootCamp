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
            if let errorMessage = viewModel.errorMessage, viewModel.products.isEmpty {
                ErrorView(message: errorMessage) {
                    Task { await viewModel.retry() }
                }
            } else if !viewModel.hasLoaded || (viewModel.isLoading && viewModel.products.isEmpty) {
                LoadingView()
            } else if viewModel.products.isEmpty {
                ContentUnavailableView(
                    "No Products Found",
                    systemImage: "basket.fill",
                    description: Text("There are no products to display.")
                )
            } else {
                productList
            }
        }
        .navigationTitle("Products")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await viewModel.loadInitialProducts()
        }
    }

    private var productList: some View {
        List {
            ForEach(viewModel.products) { product in
                Button {
                    viewModel.selectProduct(product)
                } label: {
                    ProductRow(product: product)
                }
                .buttonStyle(ProductCardStyle())
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                .onAppear {
                    Task { await viewModel.loadMoreIfNeeded(after: product) }
                }
            }

            footer
                .frame(maxWidth: .infinity)
                .listRowSeparator(.hidden)
        }
        .listStyle(.plain)
        .refreshable {
            await viewModel.refreshProducts()
        }
    }

    @ViewBuilder
    private var footer: some View {
        if viewModel.isLoadingNextPage {
            HStack(spacing: 8) {
                ProgressView()
                Text("Loading next page...")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        } else if let errorMessage = viewModel.errorMessage {
            VStack(spacing: 8) {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Button("Try again") {
                    Task { await viewModel.retry() }
                }
                .buttonStyle(.borderless)
            }
        }
    }
}
