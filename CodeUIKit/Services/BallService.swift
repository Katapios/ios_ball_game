//
//  BallService.swift
//  CodeUIKit
//
//  Created by Денис Рюмин on 19.09.2025.
//

import UIKit

// MARK: - Ball Service Protocol
protocol BallServiceProtocol {
    var balls: [Ball] { get }
    var ballCount: Int { get }
    
    func addBall(at position: BallPosition?, color: BallColor?) -> Ball?
    func removeLastBall() -> Ball?
    func removeBall(with id: UUID) -> Ball?
    func clearAllBalls()
    func getBall(with id: UUID) -> Ball?
    func updateBall(_ ball: Ball)
    func findNonCollidingPosition(in bounds: CGRect, radius: CGFloat) -> BallPosition?
}

// MARK: - Ball Service
class BallService: BallServiceProtocol {
    
    // MARK: - Properties
    private(set) var balls: [Ball] = []
    
    var ballCount: Int {
        return balls.count
    }
    
    // MARK: - Ball Management
    
    func addBall(at position: BallPosition? = nil, color: BallColor? = nil) -> Ball? {
        let ballColor = color ?? BallColor.random()
        let ballPosition = position ?? BallPosition(x: 100, y: 100) // Default position
        
        let newBall = Ball(
            color: ballColor,
            position: ballPosition,
            velocity: .zero,
            mass: 1.0,
            radius: 35
        )
        
        balls.append(newBall)
        return newBall
    }
    
    func removeLastBall() -> Ball? {
        guard !balls.isEmpty else { return nil }
        return balls.removeLast()
    }
    
    func removeBall(with id: UUID) -> Ball? {
        guard let index = balls.firstIndex(where: { $0.id == id }) else { return nil }
        return balls.remove(at: index)
    }
    
    func clearAllBalls() {
        balls.removeAll()
    }
    
    func getBall(with id: UUID) -> Ball? {
        return balls.first { $0.id == id }
    }
    
    func updateBall(_ ball: Ball) {
        guard let index = balls.firstIndex(where: { $0.id == ball.id }) else { return }
        balls[index] = ball
    }
    
    // MARK: - Position Management
    
    func findNonCollidingPosition(in bounds: CGRect, radius: CGFloat) -> BallPosition? {
        let maxAttempts = 50
        let safeMargin: CGFloat = 20
        
        let availableWidth = bounds.width - 2 * (radius + safeMargin)
        let availableHeight = bounds.height - 2 * (radius + safeMargin)
        
        guard availableWidth > 0 && availableHeight > 0 else { return nil }
        
        for _ in 0..<maxAttempts {
            let randomX = bounds.minX + radius + safeMargin + CGFloat.random(in: 0...availableWidth)
            let randomY = bounds.minY + radius + safeMargin + CGFloat.random(in: 0...availableHeight)
            let candidatePosition = BallPosition(x: randomX, y: randomY)
            
            if !isPositionColliding(candidatePosition, radius: radius) {
                return candidatePosition
            }
        }
        
        // Fallback: return center position
        return BallPosition(x: bounds.midX, y: bounds.midY)
    }
    
    private func isPositionColliding(_ position: BallPosition, radius: CGFloat) -> Bool {
        for ball in balls {
            let distance = sqrt(pow(position.x - ball.position.x, 2) + pow(position.y - ball.position.y, 2))
            let minDistance = radius + ball.radius + 10 // 10px buffer
            
            if distance < minDistance {
                return true
            }
        }
        return false
    }
    
    // MARK: - Grid Position Management
    
    func getGridPosition(for index: Int, columnsCount: Int, ballSize: CGFloat, spacing: CGFloat) -> BallPosition {
        let row = index / columnsCount
        let col = index % columnsCount
        
        let x = CGFloat(col) * (ballSize + spacing)
        let y = CGFloat(row) * (ballSize + spacing)
        
        return BallPosition(x: x, y: y)
    }
    
    func calculateGridSize(columnsCount: Int, ballSize: CGFloat, spacing: CGFloat) -> CGSize {
        let totalRows = Int(ceil(Double(balls.count) / Double(columnsCount)))
        let totalWidth = CGFloat(columnsCount) * (ballSize + spacing) - spacing
        let totalHeight = CGFloat(totalRows) * (ballSize + spacing) - spacing
        
        return CGSize(width: totalWidth, height: totalHeight)
    }
    
    // MARK: - Physics Helpers
    
    func getBallsInRadius(_ center: BallPosition, radius: CGFloat) -> [Ball] {
        return balls.filter { ball in
            let distance = sqrt(pow(center.x - ball.position.x, 2) + pow(center.y - ball.position.y, 2))
            return distance <= radius
        }
    }
    
    func getNearestBall(to position: BallPosition) -> Ball? {
        return balls.min { ball1, ball2 in
            let distance1 = sqrt(pow(position.x - ball1.position.x, 2) + pow(position.y - ball1.position.y, 2))
            let distance2 = sqrt(pow(position.x - ball2.position.x, 2) + pow(position.y - ball2.position.y, 2))
            return distance1 < distance2
        }
    }
}
