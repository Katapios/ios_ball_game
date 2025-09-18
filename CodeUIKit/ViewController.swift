import SwiftUI
import UIKit

class ViewController: UIViewController {
    
    // MARK: - Properties
    
    private let checkbox: Checkbox = {
        let checkbox = Checkbox()
        checkbox.translatesAutoresizingMaskIntoConstraints = false
        return checkbox
    }()
    
    private let circlesViewController = MultipleCirclesViewController()

    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        setupCirclesViewController()
        setupCheckbox()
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
            checkbox.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            checkbox.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            checkbox.widthAnchor.constraint(equalToConstant: 50),
            checkbox.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    private func setupCheckboxActions() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTapGesture))
        checkbox.addGestureRecognizer(tapGesture)
    }
    
    // MARK: - Actions
    
    @objc private func handleTapGesture() {
        checkbox.toggle()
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
