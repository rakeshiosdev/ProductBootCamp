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
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
    }
}

