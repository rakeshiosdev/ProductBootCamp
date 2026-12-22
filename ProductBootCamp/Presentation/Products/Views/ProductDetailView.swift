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
                content(for: product)
            }
        }
        .navigationTitle("Product")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            // Don't reload if the screen reappears with data already loaded
            guard viewModel.product == nil else { return }
            await viewModel.loadProductDetails()
        }
    }
    
    private func content(for product: Product) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                imageCarousel(for: product)
                header(for: product)
                
                Text(product.description)
                    .font(.body)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardStyle()
                
                reviewsSection(for: product)
            }
            .padding()
        }
    }
    
    private func imageCarousel(for product: Product) -> some View {
        TabView {
            ForEach(product.images, id: \.self) { url in
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                    case .failure:
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                            .accessibilityLabel("Image unavailable")
                    default:
                        ProgressView()
                    }
                }
                .padding(.bottom, 32)
                .accessibilityLabel(product.title)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .indexViewStyle(.page(backgroundDisplayMode: .always))
        .frame(height: 280)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private func header(for product: Product) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(product.title)
                .font(.title2.bold())
            
            HStack(spacing: 24) {
                Text(product.price, format: .currency(code: "USD"))
                
                Label {
                    Text(product.rating, format: .number.precision(.fractionLength(1)))
                } icon: {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                }
                .accessibilityElement(children: .combine)
                .accessibilityHint("Average rating out of 5")
            }
            .font(.headline)
            .foregroundStyle(.secondary)
        }
    }
    
    @ViewBuilder
    private func reviewsSection(for product: Product) -> some View {
        Text("Reviews")
            .font(.headline)
        
        if product.reviews.isEmpty {
            Text("No reviews yet")
                .foregroundStyle(.secondary)
        } else {
            // Indexed because the same reviewer can appear more than once
            ForEach(Array(product.reviews.enumerated()), id: \.offset) { _, review in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(review.reviewerName)
                            .font(.subheadline.bold())
                        Spacer()
                        Label("\(review.rating)", systemImage: "star.fill")
                            .font(.subheadline)
                            .accessibilityLabel("Rated \(review.rating) out of 5")
                    }
                    
                    Text(review.comment)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .cardStyle()
            }
        }
    }
}

private extension View {
    func cardStyle() -> some View {
        self
            .padding()
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(.separator))
            }
    }
}
