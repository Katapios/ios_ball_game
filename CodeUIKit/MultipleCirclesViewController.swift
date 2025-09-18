//
//  MultipleCirclesViewController.swift
//  CodeUIKit
//
//  Created by Денис Рюмин on 13.09.2025.
//
import Foundation
import SwiftUI
import UIKit

class MultipleCirclesViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupFlexibleCircles()
    }
    
    private func setupFlexibleCircles() {
        // Просто добавьте сюда больше цветов!
        let colors: [UIColor] = [
            .systemRed,
            .systemBlue,
            .systemGreen,
            .systemOrange,
            .systemPurple,       // новый круг
            .systemTeal,         // новый круг
            .systemPink,         // новый круг
            .systemIndigo,       // новый круг
            .gray,               // новый круг
            .systemYellow,       // тест с 10 кругами
            .systemBrown         // тест с 11 кругами
        ]
        
        setupCirclesGrid(colors: colors, columns: 3) // 3 колонки
    }
    
    private func setupCirclesGrid(colors: [UIColor], columns: Int) {
        let circleSize: CGFloat = 70
        let spacing: CGFloat = 15
        
        // Вычисляем общие размеры блока кругов
        // Это позволяет центрировать весь блок независимо от количества кругов
        let totalRows = Int(ceil(Double(colors.count) / Double(columns)))
        let totalWidth = CGFloat(columns) * (circleSize + spacing) - spacing
        let totalHeight = CGFloat(totalRows) * (circleSize + spacing) - spacing
        
        // Создаем контейнер для центрирования всего блока
        let containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(containerView)
        
        // Центрируем контейнер
        NSLayoutConstraint.activate([
            containerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            containerView.widthAnchor.constraint(equalToConstant: totalWidth),
            containerView.heightAnchor.constraint(equalToConstant: totalHeight)
        ])
        
        // Создаем круги внутри контейнера
        for (index, color) in colors.enumerated() {
            let row = index / columns
            let col = index % columns
            
            createCircle(
                color: color,
                size: circleSize,
                row: row,
                col: col,
                totalColumns: columns,
                spacing: spacing,
                containerView: containerView
            )
        }
    }
    
    private func createCircle(color: UIColor, size: CGFloat, row: Int, col: Int, totalColumns: Int, spacing: CGFloat, containerView: UIView) {
        let circleView = UIView()
        circleView.backgroundColor = color
        circleView.layer.cornerRadius = size / 2
        circleView.layer.shadowColor = UIColor.black.cgColor
        circleView.layer.shadowOffset = CGSize(width: 0, height: 4)
        circleView.layer.shadowOpacity = 0.3
        circleView.layer.shadowRadius = 6
        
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
