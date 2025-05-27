//
//  SwiftUI+Extension.swift
//  client
//
//  Created by Ualikhan Sabden on 22.09.2024.
//

import SwiftUI

@available(iOS 13.0, *)
extension UIViewController {
    func toPreview() -> some View {
        PreviewWrapper(controller: self)
    }
}

@available(iOS 13.0, *)
struct PreviewWrapper<T: UIViewController>: UIViewRepresentable {
    let controller: T

    func makeUIView(context: Context) -> UIView {
        return controller.view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
    }
}
