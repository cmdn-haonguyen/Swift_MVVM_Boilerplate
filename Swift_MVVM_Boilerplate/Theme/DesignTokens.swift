//
//  DesignTokens.swift
//  Swift_MVVM_Boilerplate
//
//  Created by GitHub Copilot on 21/11/2025.
//

import UIKit

enum DesignTokens {
    // MARK: - Colors
    
    enum Colors {
        static let primary = UIColor.systemBlue
        static let secondary = UIColor.systemGray
        static let background = UIColor.systemBackground
        static let secondaryBackground = UIColor.secondarySystemBackground
        static let error = UIColor.systemRed
        static let success = UIColor.systemGreen
        static let warning = UIColor.systemOrange
        static let text = UIColor.label
        static let secondaryText = UIColor.secondaryLabel
        static let separator = UIColor.separator
    }
    
    // MARK: - Spacing
    
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }
    
    // MARK: - Typography
    
    enum Typography {
        static let largeTitle = UIFont.preferredFont(forTextStyle: .largeTitle)
        static let title1 = UIFont.preferredFont(forTextStyle: .title1)
        static let title2 = UIFont.preferredFont(forTextStyle: .title2)
        static let title3 = UIFont.preferredFont(forTextStyle: .title3)
        static let headline = UIFont.preferredFont(forTextStyle: .headline)
        static let body = UIFont.preferredFont(forTextStyle: .body)
        static let callout = UIFont.preferredFont(forTextStyle: .callout)
        static let subheadline = UIFont.preferredFont(forTextStyle: .subheadline)
        static let footnote = UIFont.preferredFont(forTextStyle: .footnote)
        static let caption1 = UIFont.preferredFont(forTextStyle: .caption1)
        static let caption2 = UIFont.preferredFont(forTextStyle: .caption2)
    }
    
    // MARK: - Corner Radius
    
    enum CornerRadius {
        static let small: CGFloat = 4
        static let medium: CGFloat = 8
        static let large: CGFloat = 12
        static let extraLarge: CGFloat = 16
        static let rounded: CGFloat = 999 // For fully rounded corners
    }
    
    // MARK: - Border Width
    
    enum BorderWidth {
        static let thin: CGFloat = 0.5
        static let regular: CGFloat = 1
        static let thick: CGFloat = 2
    }
    
    // MARK: - Shadow
    
    enum Shadow {
        static let small = ShadowStyle(radius: 2, opacity: 0.1, offset: CGSize(width: 0, height: 1))
        static let medium = ShadowStyle(radius: 4, opacity: 0.15, offset: CGSize(width: 0, height: 2))
        static let large = ShadowStyle(radius: 8, opacity: 0.2, offset: CGSize(width: 0, height: 4))
    }
    
    struct ShadowStyle {
        let radius: CGFloat
        let opacity: Float
        let offset: CGSize
        let color: UIColor = .black
        
        func apply(to layer: CALayer) {
            layer.shadowColor = color.cgColor
            layer.shadowRadius = radius
            layer.shadowOpacity = opacity
            layer.shadowOffset = offset
        }
    }
}
