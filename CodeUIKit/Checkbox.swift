//
//  Checkbox.swift
//  CodeUIKit
//
//  Created by Денис Рюмин on 18.09.2025.
//

import UIKit

class Checkbox: UIView {
    
    // MARK: - Properties
    
    public var isChecked: Bool = false {
        didSet {
            updateCheckmarkImage()
            updateAccessibilityValue()
        }
    }
    
    public var checkmarkTintColor: UIColor = Constants.Checkbox.defaultTintColor {
        didSet {
            imageView.tintColor = checkmarkTintColor
        }
    }
    
    // MARK: - Private Properties
    
    private lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = checkmarkTintColor
        return imageView
    }()
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    // MARK: - Setup
    
    private func setupView() {
        backgroundColor = .clear
        addSubview(imageView)
        setupConstraints()
        setupAccessibility()
        updateCheckmarkImage()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            imageView.topAnchor.constraint(equalTo: topAnchor),
            imageView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
    
    // MARK: - Private Methods
    
    private func updateCheckmarkImage() {
        let imageName = isChecked ? Constants.Checkbox.checkedImageName : Constants.Checkbox.uncheckedImageName
        imageView.image = UIImage(systemName: imageName)
    }
    
    private func setupAccessibility() {
        isAccessibilityElement = true
        accessibilityLabel = Constants.Accessibility.checkboxLabel
        accessibilityHint = Constants.Accessibility.checkboxHint
        accessibilityTraits = .button
        updateAccessibilityValue()
    }
    
    private func updateAccessibilityValue() {
        accessibilityValue = isChecked ? "Checked" : "Unchecked"
    }
    
    // MARK: - Public Methods
    
    public func toggle() {
        isChecked.toggle()
    }
    
}

// MARK: - SwiftUI Preview

#if DEBUG
import SwiftUI

struct CheckboxPreview: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            CheckboxWrapper()
                .previewDisplayName("Default Checkbox")
                .frame(width: Constants.Checkbox.size, height: Constants.Checkbox.size)
            
            CheckboxWrapper()
                .previewDisplayName("Custom Color")
                .frame(width: Constants.Checkbox.size, height: Constants.Checkbox.size)
                .onAppear {
                    // Пример настройки кастомного цвета
                    let checkbox = Checkbox()
                    checkbox.checkmarkTintColor = .red
                }
        }
    }
}

struct CheckboxWrapper: UIViewRepresentable {
    func makeUIView(context: Context) -> Checkbox {
        return Checkbox()
    }
    
    func updateUIView(_ uiView: Checkbox, context: Context) {}
}
#endif
