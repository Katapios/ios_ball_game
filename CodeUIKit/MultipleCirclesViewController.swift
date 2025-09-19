//
//  MultipleCirclesViewController.swift
//  CodeUIKit
//
//  Created by Денис Рюмин on 13.09.2025.
//
import SwiftUI
import UIKit

// MARK: - Billiard Ball Structure
struct BilliardBall {
    let view: CircleView
    var position: CGPoint
    var velocity: CGPoint
    let mass: CGFloat
    let radius: CGFloat = 35 // Половина размера круга
    
    mutating func updatePosition(deltaTime: CGFloat) {
        position.x += velocity.x * deltaTime
        position.y += velocity.y * deltaTime
    }
    
    mutating func applyForce(_ force: CGPoint, deltaTime: CGFloat) {
        velocity.x += force.x * deltaTime / mass
        velocity.y += force.y * deltaTime / mass
    }
}

class MultipleCirclesViewController: UIViewController {
    
    // MARK: - Properties
    
    private var circleViews: [CircleView] = []
    private var containerView: UIView?
    private var currentColors: [UIColor] = []
    private let columnsCount = Constants.Layout.defaultColumnsCount
    private var isAnimating = false
    private var originalPositions: [CGPoint] = [] // Сохраняем исходные позиции шариков
    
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
        originalPositions.removeAll()
        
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
            
            // Сохраняем исходную позицию
            originalPositions.append(circleView.center)
        }
    }
    
    private func recreateCirclesGrid() {
        // Удаляем старый контейнер
        containerView?.removeFromSuperview()
        containerView = nil
        
        // Пересоздаем сетку с новыми цветами
        setupCirclesGrid(colors: currentColors, columns: columnsCount)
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
        print("🔄 Начинаем разлет шариков")
        
        // Останавливаем любую текущую анимацию
        stopBilliardPhysics()
        isAnimating = true
        
        // Создаем простую имитацию перемешивания
        animateShuffle()
    }
    
    func collectCircles() {
        print("🎯 collectCircles вызван")
        // Останавливаем текущую физику
        stopBilliardPhysics()
        isAnimating = true
        print("🎯 Запускаем сборку с физикой")
        startCollectionPhysics()
    }
    
    func addBall() {
        print("➕ ===== НАЧАЛО ДОБАВЛЕНИЯ ШАРИКА =====")
        print("➕ Текущее количество шариков: \(circleViews.count)")
        print("➕ Размеры view: \(view.bounds)")
        print("➕ isAnimating: \(isAnimating)")
        
        // Проверяем, что view имеет размеры
        if view.bounds.width == 0 || view.bounds.height == 0 {
            print("❌ View не имеет размеров, ждем...")
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.addBall()
            }
            return
        }
        
        // Останавливаем любую текущую анимацию
        stopBilliardPhysics()
        isAnimating = false
        
        // Генерируем случайный цвет
        let randomColor = Constants.Colors.randomColor()
        currentColors.append(randomColor)
        print("➕ Сгенерирован цвет: \(randomColor)")
        
        // Добавляем шарик в случайном месте
        addBallAtRandomPosition(color: randomColor)
        
        print("➕ Итоговое количество шариков: \(circleViews.count)")
        print("➕ ===== КОНЕЦ ДОБАВЛЕНИЯ ШАРИКА =====")
    }
    
    func removeBall() {
        print("➖ Удаляем шарик")
        
        // Проверяем, что есть шарики для удаления
        guard circleViews.count > 1 else {
            print("⚠️ Нельзя удалить последний шарик")
            return
        }
        
        // Останавливаем любую текущую анимацию
        stopBilliardPhysics()
        isAnimating = false
        
        // Удаляем последний добавленный шарик
        if let lastCircleView = circleViews.last {
            lastCircleView.removeFromSuperview()
            circleViews.removeLast()
            currentColors.removeLast()
            originalPositions.removeLast()
            print("✅ Удален последний шарик")
            
            // Обновляем размеры контейнера после удаления
            updateContainerViewSize()
        }
    }
    
    private func addBallAtRandomPosition(color: UIColor) {
        print("🎯 Начинаем добавление шарика в случайном месте")
        let circleSize = Constants.Circle.size
        
        // Проверяем, что view имеет размеры
        guard view.bounds.width > 0 && view.bounds.height > 0 else {
            print("❌ View не имеет размеров: \(view.bounds)")
            return
        }
        
        // Проверяем, что containerView существует
        guard let containerView = containerView else {
            print("❌ containerView не существует")
            return
        }
        
        // Создаем новый шарик
        let circleView = CircleView(color: color, size: circleSize)
        containerView.addSubview(circleView)
        circleView.translatesAutoresizingMaskIntoConstraints = false
        
        // Вычисляем позицию в сетке (добавляем в конец)
        let newIndex = circleViews.count
        let row = newIndex / columnsCount
        let col = newIndex % columnsCount
        let spacing = Constants.Circle.spacing
        
        // Вычисляем позицию относительно containerView
        let xOffset = CGFloat(col) * (circleSize + spacing)
        let yOffset = CGFloat(row) * (circleSize + spacing)
        
        // Устанавливаем ограничения как у остальных шариков
        NSLayoutConstraint.activate([
            circleView.widthAnchor.constraint(equalToConstant: circleSize),
            circleView.heightAnchor.constraint(equalToConstant: circleSize),
            circleView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: xOffset),
            circleView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: yOffset)
        ])
        
        // Добавляем в массив
        circleViews.append(circleView)
        originalPositions.append(circleView.center)
        
        print("✅ Добавлен шарик в позицию сетки: row=\(row), col=\(col)")
        print("✅ Общее количество шариков: \(circleViews.count)")
        
        // Обновляем размеры containerView для нового шарика
        updateContainerViewSize()
    }
    
    private func updateContainerViewSize() {
        guard let containerView = containerView else { return }
        
        let circleSize = Constants.Circle.size
        let spacing = Constants.Circle.spacing
        let totalRows = Int(ceil(Double(circleViews.count) / Double(columnsCount)))
        let totalWidth = CGFloat(columnsCount) * (circleSize + spacing) - spacing
        let totalHeight = CGFloat(totalRows) * (circleSize + spacing) - spacing
        
        // Обновляем размеры контейнера
        containerView.constraints.forEach { constraint in
            if constraint.firstAttribute == .width {
                constraint.constant = totalWidth
            } else if constraint.firstAttribute == .height {
                constraint.constant = totalHeight
            }
        }
        
        print("📐 Обновлены размеры контейнера: \(totalWidth) x \(totalHeight)")
    }
    
    private func isPositionColliding(with position: CGPoint, radius: CGFloat) -> Bool {
        print("🔍 Проверяем коллизии для позиции \(position) с радиусом \(radius)")
        print("🔍 Всего существующих шариков: \(circleViews.count)")
        
        for (index, existingCircle) in circleViews.enumerated() {
            let distance = sqrt(pow(position.x - existingCircle.center.x, 2) + pow(position.y - existingCircle.center.y, 2))
            let minDistance = radius + (Constants.Circle.size / 2) + 10 // Добавляем буфер в 10 пикселей
            
            print("🔍 Шарик \(index): позиция=\(existingCircle.center), расстояние=\(distance), мин.расстояние=\(minDistance)")
            
            if distance < minDistance {
                print("💥 Коллизия обнаружена!")
                return true
            }
        }
        
        print("✅ Коллизий не найдено")
        return false
    }
    
    // MARK: - Simple Shuffle Animation
    
    private func animateShuffle() {
        // Создаем физические объекты для бильярдной физики
        var billiardBalls: [BilliardBall] = []
        
        for (index, circleView) in circleViews.enumerated() {
            let billiardBall = BilliardBall(
                view: circleView,
                position: circleView.center,
                velocity: CGPoint.zero,
                mass: 1.0
            )
            billiardBalls.append(billiardBall)
        }
        
        // Запускаем бильярдную физику
        startBilliardPhysics(with: billiardBalls)
    }
    
    private func startBilliardPhysics(with billiardBalls: [BilliardBall]) {
        var balls = billiardBalls
        
        // Даем начальный импульс всем шарикам от центра
        let centerX = view.bounds.width / 2
        let centerY = view.bounds.height / 2
        
        for i in 0..<balls.count {
            let angle = (Double(i) / Double(balls.count)) * 2 * Double.pi
            let initialSpeed: CGFloat = 300 + CGFloat.random(in: 0...200)
            
            balls[i].velocity = CGPoint(
                x: CGFloat(cos(angle)) * initialSpeed,
                y: CGFloat(sin(angle)) * initialSpeed
            )
        }
        
        // Запускаем физический движок
        let displayLink = CADisplayLink(target: self, selector: #selector(updateBilliardPhysics))
        displayLink.add(to: .main, forMode: .common)
        
        self.billiardBalls = balls
        self.displayLink = displayLink
        
        // Добавляем таймаут для разлета (на случай, если пользователь не нажмет повторно)
        DispatchQueue.main.asyncAfter(deadline: .now() + 15.0) {
            if self.isAnimating {
                print("⏰ Таймаут разлета, автоматически собираем шарики")
                self.collectCircles()
            }
        }
    }
    
    private var billiardBalls: [BilliardBall] = []
    private var displayLink: CADisplayLink?
    
    @objc private func updateBilliardPhysics() {
        let deltaTime: CGFloat = 1.0 / 60.0 // 60 FPS
        let friction: CGFloat = 0.98
        let restitution: CGFloat = 0.8 // Коэффициент восстановления (отскок)
        
        for i in 0..<billiardBalls.count {
            var ball = billiardBalls[i]
            
            // Применяем трение
            ball.velocity.x *= friction
            ball.velocity.y *= friction
            
            // Обновляем позицию
            ball.updatePosition(deltaTime: deltaTime)
            
            // Проверяем коллизии с границами экрана
            if ball.position.x - ball.radius < 0 {
                ball.position.x = ball.radius
                ball.velocity.x *= -restitution
            }
            if ball.position.x + ball.radius > view.bounds.width {
                ball.position.x = view.bounds.width - ball.radius
                ball.velocity.x *= -restitution
            }
            if ball.position.y - ball.radius < 100 {
                ball.position.y = 100 + ball.radius
                ball.velocity.y *= -restitution
            }
            if ball.position.y + ball.radius > view.bounds.height {
                ball.position.y = view.bounds.height - ball.radius
                ball.velocity.y *= -restitution
            }
            
            // Проверяем коллизии с другими шариками
            for j in (i+1)..<billiardBalls.count {
                var otherBall = billiardBalls[j]
                
                let dx = ball.position.x - otherBall.position.x
                let dy = ball.position.y - otherBall.position.y
                let distance = sqrt(dx * dx + dy * dy)
                let minDistance = ball.radius + otherBall.radius
                
                if distance < minDistance && distance > 0 {
                    // Нормализуем вектор столкновения
                    let normalX = dx / distance
                    let normalY = dy / distance
                    
                    // Раздвигаем шарики
                    let overlap = minDistance - distance
                    let separationX = normalX * overlap * 0.5
                    let separationY = normalY * overlap * 0.5
                    
                    ball.position.x += separationX
                    ball.position.y += separationY
                    otherBall.position.x -= separationX
                    otherBall.position.y -= separationY
                    
                    // Вычисляем относительную скорость
                    let relativeVelocityX = ball.velocity.x - otherBall.velocity.x
                    let relativeVelocityY = ball.velocity.y - otherBall.velocity.y
                    
                    // Проекция относительной скорости на нормаль столкновения
                    let velocityAlongNormal = relativeVelocityX * normalX + relativeVelocityY * normalY
                    
                    // Не обрабатываем столкновение, если шарики уже разлетаются
                    if velocityAlongNormal > 0 {
                        continue
                    }
                    
                    // Вычисляем импульс столкновения
                    let impulse = -(1 + restitution) * velocityAlongNormal
                    let totalMass = ball.mass + otherBall.mass
                    let impulseX = impulse * normalX / totalMass
                    let impulseY = impulse * normalY / totalMass
                    
                    // Применяем импульс
                    ball.velocity.x += impulseX * otherBall.mass
                    ball.velocity.y += impulseY * otherBall.mass
                    otherBall.velocity.x -= impulseX * ball.mass
                    otherBall.velocity.y -= impulseY * ball.mass
                    
                    // Обновляем другой шарик в массиве
                    billiardBalls[j] = otherBall
                }
            }
            
            // Обновляем позицию view
            ball.view.center = ball.position
            
            // Обновляем массив
            billiardBalls[i] = ball
        }
    }
    
    private func stopBilliardPhysics() {
        print("🛑 Останавливаем физику")
        displayLink?.invalidate()
        displayLink = nil
        billiardBalls.removeAll()
        print("🛑 Физика остановлена")
    }
    
    private func startCollectionPhysics() {
        // Создаем физические объекты с исходными позициями
        var collectionBalls: [BilliardBall] = []
        var originalIndices: [Int] = []
        
        for (index, circleView) in circleViews.enumerated() {
            // Каждый шарик возвращается в свою исходную позицию
            let targetPosition = getOriginalPosition(for: index)
            originalIndices.append(index)
            
            print("🔙 Шарик \(index) возвращается в позицию: \(targetPosition)")
            
            let collectionBall = BilliardBall(
                view: circleView,
                position: circleView.center,
                velocity: CGPoint.zero,
                mass: 1.0
            )
            collectionBalls.append(collectionBall)
        }
        
        // Запускаем физику сборки
        startCollectionEngine(with: collectionBalls, targetIndices: originalIndices)
    }
    
    private func startCollectionEngine(with collectionBalls: [BilliardBall], targetIndices: [Int]) {
        let displayLink = CADisplayLink(target: self, selector: #selector(updateCollectionPhysics))
        displayLink.add(to: .main, forMode: .common)
        
        self.billiardBalls = collectionBalls
        self.displayLink = displayLink
        self.targetIndices = targetIndices
        
        print("🔙 Запущена физика сборки для \(collectionBalls.count) шариков")
    }
    
    private var targetIndices: [Int] = []
    
    @objc private func updateCollectionPhysics() {
        let deltaTime: CGFloat = 1.0 / 60.0 // 60 FPS
        let friction: CGFloat = 0.95
        let restitution: CGFloat = 0.8
        let attractionForce: CGFloat = 500 // Увеличиваем силу притяжения
        let avoidanceForce: CGFloat = 400 // Уменьшаем силу избежания для лучшего баланса
        
        var allAtTarget = true
        var frameCount = 0
        
        for i in 0..<billiardBalls.count {
            var ball = billiardBalls[i]
            let targetIndex = targetIndices[i]
            let targetPosition = getOriginalPosition(for: targetIndex)
            
            // Применяем трение
            ball.velocity.x *= friction
            ball.velocity.y *= friction
            
            // Применяем силу притяжения к цели
            let directionToTarget = CGPoint(
                x: targetPosition.x - ball.position.x,
                y: targetPosition.y - ball.position.y
            )
            let distanceToTarget = sqrt(directionToTarget.x * directionToTarget.x + directionToTarget.y * directionToTarget.y)
            
            if frameCount < 5 && i == 0 { // Отладка только для первого шарика в первых 5 кадрах
                print("🎯 Шарик \(i): позиция=\(ball.position), цель=\(targetPosition), расстояние=\(distanceToTarget)")
            }
            
            if distanceToTarget > 3 { // Если не достигли цели (уменьшаем порог)
                allAtTarget = false
                let normalizedDirection = CGPoint(
                    x: directionToTarget.x / distanceToTarget,
                    y: directionToTarget.y / distanceToTarget
                )
                
                // Применяем силу притяжения с приоритетом для нижних рядов
                let row = targetIndex / columnsCount
                let totalRows = (circleViews.count + columnsCount - 1) / columnsCount
                let priorityMultiplier = CGFloat(totalRows - row) / CGFloat(totalRows) // Нижние ряды имеют больший приоритет
                let adjustedAttractionForce = attractionForce * (0.7 + priorityMultiplier * 0.3)
                
                ball.velocity.x += normalizedDirection.x * adjustedAttractionForce * deltaTime
                ball.velocity.y += normalizedDirection.y * adjustedAttractionForce * deltaTime
            } else {
                // Достигли цели - останавливаемся
                ball.velocity = CGPoint.zero
                ball.position = targetPosition
                if frameCount < 5 && i == 0 {
                    print("✅ Шарик \(i) достиг цели!")
                }
            }
            
            // Проверяем коллизии с другими шариками и избегаем их
            for j in 0..<billiardBalls.count {
                if i != j {
                    let otherBall = billiardBalls[j]
                    let dx = ball.position.x - otherBall.position.x
                    let dy = ball.position.y - otherBall.position.y
                    let distance = sqrt(dx * dx + dy * dy)
                       let minDistance = ball.radius + otherBall.radius + 20 // Уменьшаем буфер для лучшего сближения
                    
                    if distance < minDistance && distance > 0 {
                        // Вычисляем силу избежания
                        let normalizedX = dx / distance
                        let normalizedY = dy / distance
                        let avoidanceStrength = (minDistance - distance) / minDistance
                        
                        // Применяем силу избежания (более агрессивно)
                        let avoidanceMultiplier = avoidanceStrength * avoidanceStrength // Квадратичная зависимость
                        ball.velocity.x += normalizedX * avoidanceForce * avoidanceMultiplier * deltaTime
                        ball.velocity.y += normalizedY * avoidanceForce * avoidanceMultiplier * deltaTime
                        
                        // Дополнительно раздвигаем шарики
                        let separationForce = (minDistance - distance) * 0.5
                        ball.position.x += normalizedX * separationForce
                        ball.position.y += normalizedY * separationForce
                    }
                }
            }
            
            // Обновляем позицию
            ball.updatePosition(deltaTime: deltaTime)
            
            // Дополнительная проверка на наложение с другими шариками
            for j in 0..<billiardBalls.count {
                if i != j {
                    let otherBall = billiardBalls[j]
                    let dx = ball.position.x - otherBall.position.x
                    let dy = ball.position.y - otherBall.position.y
                    let distance = sqrt(dx * dx + dy * dy)
                       let minDistance = ball.radius + otherBall.radius + 2
                    
                    if distance < minDistance && distance > 0 {
                        // Принудительно раздвигаем шарики
                        let normalizedX = dx / distance
                        let normalizedY = dy / distance
                        let separation = (minDistance - distance) * 0.5
                        
                        ball.position.x += normalizedX * separation
                        ball.position.y += normalizedY * separation
                    }
                }
            }
            
            // Проверяем коллизии с границами экрана
            if ball.position.x - ball.radius < 0 {
                ball.position.x = ball.radius
                ball.velocity.x *= -restitution
            }
            if ball.position.x + ball.radius > view.bounds.width {
                ball.position.x = view.bounds.width - ball.radius
                ball.velocity.x *= -restitution
            }
            if ball.position.y - ball.radius < 100 {
                ball.position.y = 100 + ball.radius
                ball.velocity.y *= -restitution
            }
            if ball.position.y + ball.radius > view.bounds.height {
                ball.position.y = view.bounds.height - ball.radius
                ball.velocity.y *= -restitution
            }
            
            // Обновляем позицию view
            ball.view.center = ball.position
            
            // Обновляем массив
            billiardBalls[i] = ball
        }
        
        // Если все шарики достигли целей, останавливаем физику
        if allAtTarget {
            print("🔙 Все шарики достигли целей")
            stopBilliardPhysics()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                self.isAnimating = false
                print("✅ Анимация завершена, isAnimating = false")
            }
        }
        
        // Дополнительная проверка - если прошло много времени, принудительно завершаем
        if frameCount > 300 { // 5 секунд при 60 FPS
            print("⏰ Принудительное завершение анимации сборки")
            stopBilliardPhysics()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.isAnimating = false
                print("✅ Анимация принудительно завершена")
            }
        }
        
        frameCount += 1
    }
    
    
    
    // MARK: - Helper Methods
    
    private func getOriginalPosition(for index: Int) -> CGPoint {
        guard index < originalPositions.count else {
            print("❌ Индекс \(index) выходит за границы массива originalPositions")
            return .zero
        }
        
        let position = originalPositions[index]
        print("📍 Исходная позиция для индекса \(index): \(position)")
        return position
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

