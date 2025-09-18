import SwiftUI
import UIKit

class ViewController: UIViewController {
    
    // MARK: - Properties
    
    private let checkbox: Checkbox = {
        let checkbox = Checkbox()
        checkbox.translatesAutoresizingMaskIntoConstraints = false
        return checkbox
    }()
    
    private let shuffleLabel: UILabel = {
        let label = UILabel()
        label.text = Constants.Accessibility.shuffleLabel
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let circlesViewController = MultipleCirclesViewController()

    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        setupCirclesViewController()
        setupCheckbox()
        setupShuffleLabel()
    }
    
    // MARK: - Setup Methods
    
    private func setupView() {
        view.backgroundColor = .systemBackground
    }
    
    private func setupCirclesViewController() {
        // Добавляем MultipleCirclesViewController как дочерний контроллер
        // Это позволяет отображать блок кругов по центру экрана
        addChild(circlesViewController)
        view.addSubview(circlesViewController.view)
        circlesViewController.view.translatesAutoresizingMaskIntoConstraints = false
        circlesViewController.didMove(toParent: self)
        
        // Круги будут отображаться по центру всего экрана
        NSLayoutConstraint.activate([
            circlesViewController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            circlesViewController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            circlesViewController.view.topAnchor.constraint(equalTo: view.topAnchor),
            circlesViewController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupCheckbox() {
        view.addSubview(checkbox)
        setupCheckboxConstraints()
        setupCheckboxActions()
    }
    
    private func setupCheckboxConstraints() {
        NSLayoutConstraint.activate([
            checkbox.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: Constants.Layout.checkboxLeadingMargin),
            checkbox.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: Constants.Layout.checkboxTopMargin),
            checkbox.widthAnchor.constraint(equalToConstant: Constants.Checkbox.size),
            checkbox.heightAnchor.constraint(equalToConstant: Constants.Checkbox.size)
        ])
    }
    
    private func setupShuffleLabel() {
        view.addSubview(shuffleLabel)
        setupShuffleLabelConstraints()
        setupShuffleLabelAccessibility()
    }
    
    private func setupShuffleLabelConstraints() {
        NSLayoutConstraint.activate([
            shuffleLabel.leadingAnchor.constraint(equalTo: checkbox.trailingAnchor, constant: Constants.Layout.labelSpacing),
            shuffleLabel.centerYAnchor.constraint(equalTo: checkbox.centerYAnchor)
        ])
    }
    
    private func setupShuffleLabelAccessibility() {
        shuffleLabel.isAccessibilityElement = true
        shuffleLabel.accessibilityLabel = Constants.Accessibility.shuffleLabel
        shuffleLabel.accessibilityHint = Constants.Accessibility.shuffleHint
        shuffleLabel.accessibilityTraits = .staticText
    }
    
    private func setupCheckboxActions() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTapGesture))
        checkbox.addGestureRecognizer(tapGesture)
    }
    
    // MARK: - Actions
    
    @objc private func handleTapGesture() {
        let wasChecked = checkbox.isChecked
        checkbox.toggle()
        
        // Перемешиваем только при включении чекбокса
        if !wasChecked && checkbox.isChecked {
            circlesViewController.shuffleCircles()
        }
    }
}

// MARK: - SwiftUI Preview
#if DEBUG
import SwiftUI

struct ViewController_Preview: PreviewProvider {
    static var previews: some View {
        ViewControllerWrapper()
            .edgesIgnoringSafeArea(.all)
            .previewDisplayName("ViewController Preview")
    }
}

struct ViewControllerWrapper: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController {
        ViewController()
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}
#endif
