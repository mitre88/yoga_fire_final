/*
 View+Extensions.swift
 Extensiones de View para modificadores reutilizables en Yoga Fire.
*/

import SwiftUI

extension View {

    /// Aplica un modificador condicionalmente.
    @ViewBuilder
    func `if`<Transform: View>(_ condition: Bool, transform: (Self) -> Transform) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }

    /// Card con fondo oscuro estilo Yoga Fire.
    func yogaCard(cornerRadius: CGFloat = 16) -> some View {
        self
            .background(Color.yogaCardBackground)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }

    /// Sombra sutil para elementos elevados en dark mode.
    func yogaShadow() -> some View {
        self.shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
    }

    /// Ocultar el teclado programáticamente.
    func hideKeyboard() {
        #if canImport(UIKit)
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        #endif
    }
}
