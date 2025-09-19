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
    
    private let addBallButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("+", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        button.backgroundColor = .systemGreen
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 20
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let removeBallButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("-", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        button.backgroundColor = .systemRed
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 20
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let circlesViewController = MultipleCirclesViewController()

    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        print("🎯 viewDidLoad начался")
        setupView()
        print("🎯 setupView завершен")
        setupCirclesViewController()
        print("🎯 setupCirclesViewController завершен")
        setupCheckbox()
        print("🎯 setupCheckbox завершен")
        setupShuffleLabel()
        print("🎯 setupShuffleLabel завершен")
        setupButtons()
        print("🎯 setupButtons завершен")
        print("🎯 viewDidLoad завершен")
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
    
    private func setupButtons() {
        print("🎯 Настраиваем кнопки")
        view.addSubview(addBallButton)
        view.addSubview(removeBallButton)
        print("🎯 Кнопки добавлены в view")
        setupButtonsConstraints()
        setupButtonsActions()
        setupButtonsAccessibility()
        print("🎯 Кнопки настроены: addBallButton=\(addBallButton), removeBallButton=\(removeBallButton)")
    }
    
    private func setupButtonsConstraints() {
        print("🎯 Настраиваем ограничения кнопок")
        print("🎯 Размер view: \(view.bounds)")
        print("🎯 Safe area: \(view.safeAreaLayoutGuide.layoutFrame)")
        
        NSLayoutConstraint.activate([
            // Кнопка добавления
            addBallButton.trailingAnchor.constraint(equalTo: removeBallButton.leadingAnchor, constant: -10),
            addBallButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: Constants.Layout.checkboxTopMargin),
            addBallButton.widthAnchor.constraint(equalToConstant: 40),
            addBallButton.heightAnchor.constraint(equalToConstant: 40),
            
            // Кнопка удаления
            removeBallButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -Constants.Layout.checkboxLeadingMargin),
            removeBallButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: Constants.Layout.checkboxTopMargin),
            removeBallButton.widthAnchor.constraint(equalToConstant: 40),
            removeBallButton.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        print("🎯 Ограничения кнопок активированы")
        
        // Проверяем позиции кнопок после настройки ограничений
        DispatchQueue.main.async {
            print("🎯 Позиция addBallButton: \(self.addBallButton.frame)")
            print("🎯 Позиция removeBallButton: \(self.removeBallButton.frame)")
            print("🎯 addBallButton.isHidden: \(self.addBallButton.isHidden)")
            print("🎯 removeBallButton.isHidden: \(self.removeBallButton.isHidden)")
        }
    }
    
    private func setupButtonsActions() {
        print("🎯 Настраиваем действия кнопок")
        addBallButton.addTarget(self, action: #selector(addBallButtonTapped), for: .touchUpInside)
        removeBallButton.addTarget(self, action: #selector(removeBallButtonTapped), for: .touchUpInside)
        print("🎯 Действия кнопок настроены")
    }
    
    private func setupButtonsAccessibility() {
        addBallButton.isAccessibilityElement = true
        addBallButton.accessibilityLabel = "Добавить шарик"
        addBallButton.accessibilityHint = "Добавляет новый шарик с случайным цветом"
        addBallButton.accessibilityTraits = .button
        
        removeBallButton.isAccessibilityElement = true
        removeBallButton.accessibilityLabel = "Удалить шарик"
        removeBallButton.accessibilityHint = "Удаляет последний добавленный шарик"
        removeBallButton.accessibilityTraits = .button
    }
    
    // MARK: - Actions
    
    @objc private func handleTapGesture() {
        let wasChecked = checkbox.isChecked
        print("🎯 Нажатие: wasChecked=\(wasChecked), isChecked=\(checkbox.isChecked)")
        checkbox.toggle()
        print("🎯 После toggle: isChecked=\(checkbox.isChecked)")
        
        if !wasChecked && checkbox.isChecked {
            // Первое нажатие - разлетаем шарики
            print("🔄 Разлетаем шарики")
            circlesViewController.shuffleCircles()
        } else if wasChecked && !checkbox.isChecked {
            // Повторное нажатие - собираем шарики
            print("🔙 Собираем шарики")
            circlesViewController.collectCircles()
        } else {
            print("❌ Неожиданное состояние: wasChecked=\(wasChecked), isChecked=\(checkbox.isChecked)")
        }
    }
    
    @objc private func addBallButtonTapped() {
        print("🎯 КНОПКА НАЖАТА: Добавляем шарик")
        
        // Визуальная индикация нажатия
        addBallButton.backgroundColor = .systemBlue
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.addBallButton.backgroundColor = .systemGreen
        }
        
        // Добавляем шарик
        circlesViewController.addBall()
        
        print("🎯 Вызов addBall() завершен")
    }
    
    @objc private func removeBallButtonTapped() {
        print("🎯 КНОПКА НАЖАТА: Удаляем шарик")
        circlesViewController.removeBall()
        print("🎯 Вызов removeBall() завершен")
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
