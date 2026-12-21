//
//  ProductRow.swift
//  ProductBootCamp
//
//  Created by Rakesh's MacBook on 21/12/26.
//

import SwiftUI

struct ProductRow: View {
    let product: Product
    
    var body: some View {
        HStack(spacing: 14) {
            AsyncImage(url: product.thumbnail) { phase in
                if let image = phase.image {
                    image.resizable().scaledToFit()
                } else if phase.error != nil {
                    Image(systemName: "photo").foregroundStyle(.secondary)
                } else {
                    ProgressView()
                }
            }
            .frame(width: 64, height: 64)
            .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 10))
            
            VStack(alignment: .leading, spacing: 6) {
                Text(product.title)
                    .font(.headline)
                    .lineLimit(2)
                
                HStack(spacing: 12) {
                    Text(product.price, format: .currency(code: "USD"))
                    Label {
                        Text(product.rating, format: .number.precision(.fractionLength(1)))
                    } icon: {
                        Image(systemName: "star.fill").foregroundStyle(.orange)
                    }
                    .labelStyle(.titleAndIcon)
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
            
            Spacer(minLength: 0)
        }
        .padding(12)
        .contentShape(Rectangle())
    }
}

struct ProductCardStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                configuration.isPressed ? Color.orange.opacity(0.35) : Color.pink.opacity(0.08),
                in: RoundedRectangle(cornerRadius: 14)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(configuration.isPressed ? Color.orange : Color.brown.opacity(0.35))
            )
    }
}
