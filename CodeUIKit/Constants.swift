//
//  Constants.swift
//  CodeUIKit
//
//  Created by Денис Рюмин on 18.09.2025.
//

import UIKit

struct Constants {
    
    // MARK: - Checkbox Constants
    struct Checkbox {
        static let size: CGFloat = 50
        static let defaultTintColor: UIColor = .systemBlue
        static let checkedImageName = "checkmark.square.fill"
        static let uncheckedImageName = "square"
    }
    
    // MARK: - Circle Constants
    struct Circle {
        static let size: CGFloat = 70
        static let spacing: CGFloat = 15
        static let shadowOffset = CGSize(width: 0, height: 4)
        static let shadowOpacity: Float = 0.3
        static let shadowRadius: CGFloat = 6
        static let shadowColor = UIColor.black.cgColor
    }
    
    // MARK: - Layout Constants
    struct Layout {
        static let checkboxTopMargin: CGFloat = 20
        static let checkboxLeadingMargin: CGFloat = 20
        static let defaultColumnsCount = 3
        static let labelSpacing: CGFloat = 12
    }
    
    // MARK: - Colors
    struct Colors {
        static let defaultColors: [UIColor] = [
            .systemRed,
            .systemBlue,
            .systemGreen,
            .systemOrange,
            .systemPurple,
            .systemTeal,
            .systemPink,
            .systemIndigo,
            .systemGray,
            .systemYellow,
            .systemBrown,
            .black
        ]
        
        static func randomColor() -> UIColor {
            return defaultColors.randomElement() ?? .systemBlue
        }
    }
    
    // MARK: - Accessibility
    struct Accessibility {
        static let checkboxLabel = "Перемешать круги"
        static let checkboxHint = "Double tap to shuffle circles"
        static let circleLabel = "Colored circle"
        static let circlesContainerLabel = "Colorful circles grid"
        static let shuffleLabel = "Перемешать"
        static let shuffleHint = "Double tap to shuffle circles"
    }
    
    // MARK: - Animation
    struct Animation {
        static let shuffleDuration: TimeInterval = 0.8
        static let returnDuration: TimeInterval = 0.6
        static let springDamping: CGFloat = 0.7
        static let springVelocity: CGFloat = 0.5
        static let rotationAngle: CGFloat = .pi * 2 // Полный оборот
    }
}
