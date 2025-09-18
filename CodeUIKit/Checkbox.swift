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
        }
    }
    
    public var checkmarkTintColor: UIColor = .systemBlue {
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
        let imageName = isChecked ? "checkmark.square.fill" : "square"
        imageView.image = UIImage(systemName: imageName)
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
                .frame(width: 44, height: 44)
            
            CheckboxWrapper()
                .previewDisplayName("Custom Color")
                .frame(width: 44, height: 44)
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
