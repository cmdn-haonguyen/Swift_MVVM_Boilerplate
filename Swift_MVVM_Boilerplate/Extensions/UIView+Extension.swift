//
//  UIView+Extension.swift
//  Swift_MVVM_Boilerplate
//
//  Created by GitHub Copilot on 21/11/2025.
//

import UIKit

extension UIView {
    /// Add multiple subviews at once
    func addSubviews(_ views: UIView...) {
        views.forEach { addSubview($0) }
    }
    
    /// Round specific corners with radius
    func roundCorners(corners: UIRectCorner, radius: CGFloat) {
        let maskPath = UIBezierPath(
            roundedRect: bounds,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        let maskLayer = CAShapeLayer()
        maskLayer.path = maskPath.cgPath
        layer.mask = maskLayer
    }
    
    /// Add shadow using design tokens
    func applyShadow(_ shadow: DesignTokens.ShadowStyle) {
        shadow.apply(to: layer)
        layer.masksToBounds = false
    }
    
    /// Remove all constraints
    func removeAllConstraints() {
        removeConstraints(constraints)
    }
    
    /// Pin edges to superview with optional insets
    func pinToSuperview(insets: UIEdgeInsets = .zero) {
        guard let superview = superview else { return }
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            topAnchor.constraint(equalTo: superview.topAnchor, constant: insets.top),
            leadingAnchor.constraint(equalTo: superview.leadingAnchor, constant: insets.left),
            trailingAnchor.constraint(equalTo: superview.trailingAnchor, constant: -insets.right),
            bottomAnchor.constraint(equalTo: superview.bottomAnchor, constant: -insets.bottom)
        ])
    }
    
    /// Pin edges to safe area with optional insets
    func pinToSafeArea(of viewController: UIViewController, insets: UIEdgeInsets = .zero) {
        let safeArea = viewController.view.safeAreaLayoutGuide
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            topAnchor.constraint(equalTo: safeArea.topAnchor, constant: insets.top),
            leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: insets.left),
            trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -insets.right),
            bottomAnchor.constraint(equalTo: safeArea.bottomAnchor, constant: -insets.bottom)
        ])
    }
    
    /// Center in superview
    func centerInSuperview(offset: CGPoint = .zero) {
        guard let superview = superview else { return }
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            centerXAnchor.constraint(equalTo: superview.centerXAnchor, constant: offset.x),
            centerYAnchor.constraint(equalTo: superview.centerYAnchor, constant: offset.y)
        ])
    }
    
    /// Set size constraints
    func setSize(width: CGFloat? = nil, height: CGFloat? = nil) {
        translatesAutoresizingMaskIntoConstraints = false
        if let width = width {
            widthAnchor.constraint(equalToConstant: width).isActive = true
        }
        if let height = height {
            heightAnchor.constraint(equalToConstant: height).isActive = true
        }
    }
}
