//
//  MultipleCirclesViewController.swift
//  CodeUIKit
//
//  Created by Денис Рюмин on 13.09.2025.
//
import SwiftUI
import UIKit

class MultipleCirclesViewController: UIViewController {
    
    // MARK: - Properties
    
    private var circleViews: [CircleView] = []
    private var containerView: UIView?
    private var currentColors: [UIColor] = []
    private let columnsCount = Constants.Layout.defaultColumnsCount
    private var isAnimating = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        currentColors = Constants.Colors.defaultColors
        setupFlexibleCircles()
    }
    
    private func setupFlexibleCircles() {
        setupCirclesGrid(colors: currentColors, columns: columnsCount)
    }
    
    private func setupCirclesGrid(colors: [UIColor], columns: Int) {
        let circleSize = Constants.Circle.size
        let spacing = Constants.Circle.spacing
        
        // Вычисляем общие размеры блока кругов
        // Это позволяет центрировать весь блок независимо от количества кругов
        let totalRows = Int(ceil(Double(colors.count) / Double(columns)))
        let totalWidth = CGFloat(columns) * (circleSize + spacing) - spacing
        let totalHeight = CGFloat(totalRows) * (circleSize + spacing) - spacing
        
        // Создаем контейнер для центрирования всего блока
        let containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.isAccessibilityElement = true
        containerView.accessibilityLabel = Constants.Accessibility.circlesContainerLabel
        containerView.accessibilityTraits = .none
        view.addSubview(containerView)
        self.containerView = containerView
        
        // Центрируем контейнер
        NSLayoutConstraint.activate([
            containerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            containerView.widthAnchor.constraint(equalToConstant: totalWidth),
            containerView.heightAnchor.constraint(equalToConstant: totalHeight)
        ])
        
        // Очищаем предыдущие круги
        circleViews.forEach { $0.removeFromSuperview() }
        circleViews.removeAll()
        
        // Создаем круги внутри контейнера
        for (index, color) in colors.enumerated() {
            let row = index / columns
            let col = index % columns
            
            let circleView = createCircle(
                color: color,
                size: circleSize,
                row: row,
                col: col,
                totalColumns: columns,
                spacing: spacing,
                containerView: containerView
            )
            circleViews.append(circleView)
        }
    }
    
    private func createCircle(color: UIColor, size: CGFloat, row: Int, col: Int, totalColumns: Int, spacing: CGFloat, containerView: UIView) -> CircleView {
        let circleView = CircleView(color: color, size: size)
        
        containerView.addSubview(circleView)
        circleView.translatesAutoresizingMaskIntoConstraints = false
        
        // Вычисляем позицию относительно контейнера
        let xOffset = CGFloat(col) * (size + spacing)
        let yOffset = CGFloat(row) * (size + spacing)
        
        NSLayoutConstraint.activate([
            circleView.widthAnchor.constraint(equalToConstant: size),
            circleView.heightAnchor.constraint(equalToConstant: size),
            circleView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: xOffset),
            circleView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: yOffset)
        ])
        
        return circleView
    }
    
    // MARK: - Public Methods
    
    func shuffleCircles() {
        guard !isAnimating else { return }
        isAnimating = true
        
        // Создаем простую имитацию перемешивания
        animateShuffle()
    }
    
    // MARK: - Simple Shuffle Animation
    
    private func animateShuffle() {
        // Создаем случайные позиции для каждого шарика
        var randomPositions: [CGPoint] = []
        
        for _ in 0..<circleViews.count {
            let randomX = CGFloat.random(in: 50...view.bounds.width - 50)
            let randomY = CGFloat.random(in: 100...view.bounds.height - 100)
            randomPositions.append(CGPoint(x: randomX, y: randomY))
        }
        
        // Анимируем движение к случайным позициям
        for (index, circleView) in circleViews.enumerated() {
            let randomPosition = randomPositions[index]
            
            UIView.animate(
                withDuration: Constants.Animation.shuffleDuration,
                delay: Double(index) * 0.1,
                usingSpringWithDamping: Constants.Animation.springDamping,
                initialSpringVelocity: Constants.Animation.springVelocity,
                options: [.curveEaseInOut],
                animations: {
                    circleView.center = randomPosition
                    circleView.transform = CGAffineTransform(rotationAngle: Constants.Animation.rotationAngle)
                }
            )
        }
        
        // Через некоторое время возвращаем шарики в исходные позиции
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.returnToOriginalPositions()
        }
    }
    
    private func returnToOriginalPositions() {
        // Создаем случайный порядок для возврата шариков
        var shuffledIndices = Array(0..<circleViews.count)
        shuffledIndices.shuffle()
        
        for (animationIndex, targetIndex) in shuffledIndices.enumerated() {
            let circleView = circleViews[animationIndex] // Берем шарик по порядку анимации
            let targetPosition = getOriginalPosition(for: targetIndex) // Но отправляем в случайную позицию
            
            UIView.animate(
                withDuration: Constants.Animation.returnDuration,
                delay: Double(animationIndex) * 0.05,
                usingSpringWithDamping: 0.8,
                initialSpringVelocity: 0.3,
                options: [.curveEaseOut],
                animations: {
                    circleView.center = targetPosition
                    circleView.transform = .identity
                },
                completion: { _ in
                    if animationIndex == shuffledIndices.count - 1 {
                        self.isAnimating = false
                    }
                }
            )
        }
    }
    
    // MARK: - Helper Methods
    
    private func getOriginalPosition(for index: Int) -> CGPoint {
        guard let containerView = containerView else { return .zero }
        
        let circleSize = Constants.Circle.size
        let spacing = Constants.Circle.spacing
        let columns = columnsCount
        
        let row = index / columns
        let col = index % columns
        
        let xOffset = CGFloat(col) * (circleSize + spacing)
        let yOffset = CGFloat(row) * (circleSize + spacing)
        
        return CGPoint(
            x: containerView.bounds.minX + xOffset + circleSize / 2,
            y: containerView.bounds.minY + yOffset + circleSize / 2
        )
    }
}


// MARK: - Preview
struct MultipleCirclesPreview: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> MultipleCirclesViewController
    {
        return MultipleCirclesViewController()
    }

    func updateUIViewController(
        _ uiViewController: MultipleCirclesViewController,
        context: Context
    ) {}
}

struct MultipleCirclesViewPreview: PreviewProvider {
    static var previews: some View {
        MultipleCirclesPreview()
            .edgesIgnoringSafeArea(.all)
            .previewDisplayName("Multiple Circles")
    }
}
