//
//  CircleView.swift
//  CodeUIKit
//
//  Created by Денис Рюмин on 18.09.2025.
//

import UIKit

class CircleView: UIView {
    
    // MARK: - Properties
    
    public var circleColor: UIColor = .systemBlue {
        didSet {
            backgroundColor = circleColor
        }
    }
    
    public var circleSize: CGFloat = Constants.Circle.size {
        didSet {
            updateCornerRadius()
        }
    }
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    convenience init(color: UIColor, size: CGFloat = Constants.Circle.size) {
        self.init(frame: .zero)
        self.circleColor = color
        self.circleSize = size
        setupView()
    }
    
    // MARK: - Setup
    
    private func setupView() {
        backgroundColor = circleColor
        updateCornerRadius()
        setupShadow()
        setupAccessibility()
    }
    
    private func updateCornerRadius() {
        layer.cornerRadius = circleSize / 2
    }
    
    private func setupShadow() {
        layer.shadowColor = Constants.Circle.shadowColor
        layer.shadowOffset = Constants.Circle.shadowOffset
        layer.shadowOpacity = Constants.Circle.shadowOpacity
        layer.shadowRadius = Constants.Circle.shadowRadius
    }
    
    private func setupAccessibility() {
        isAccessibilityElement = true
        accessibilityLabel = Constants.Accessibility.circleLabel
        accessibilityTraits = .image
    }
    
    // MARK: - Public Methods
    
    public func updateColor(_ color: UIColor) {
        circleColor = color
    }
    
    public func updateSize(_ size: CGFloat) {
        circleSize = size
    }
}

#if DEBUG
import SwiftUI

struct CircleViewPreview: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            CircleViewWrapper(color: .systemRed)
                .frame(width: 70, height: 70)
                .previewDisplayName("Red Circle")
            
            CircleViewWrapper(color: .systemBlue)
                .frame(width: 70, height: 70)
                .previewDisplayName("Blue Circle")
            
            CircleViewWrapper(color: .systemGreen)
                .frame(width: 70, height: 70)
                .previewDisplayName("Green Circle")
        }
    }
}

struct CircleViewWrapper: UIViewRepresentable {
    let color: UIColor
    
    func makeUIView(context: Context) -> CircleView {
        return CircleView(color: color)
    }
    
    func updateUIView(_ uiView: CircleView, context: Context) {}
}
#endif
