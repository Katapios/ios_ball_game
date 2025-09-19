//
//  Ball.swift
//  CodeUIKit
//
//  Created by Денис Рюмин on 19.09.2025.
//

import UIKit

// MARK: - Ball Model
struct Ball: Identifiable, Equatable {
    let id: UUID
    let color: BallColor
    var position: BallPosition
    var velocity: CGPoint
    let mass: CGFloat
    let radius: CGFloat
    
    init(color: BallColor, position: BallPosition, velocity: CGPoint = .zero, mass: CGFloat = 1.0, radius: CGFloat = 35) {
        self.id = UUID()
        self.color = color
        self.position = position
        self.velocity = velocity
        self.mass = mass
        self.radius = radius
    }
    
    // MARK: - Physics Methods
    mutating func updatePosition(deltaTime: CGFloat) {
        position.x += velocity.x * deltaTime
        position.y += velocity.y * deltaTime
    }
    
    mutating func applyForce(_ force: CGPoint, deltaTime: CGFloat) {
        velocity.x += force.x * deltaTime / mass
        velocity.y += force.y * deltaTime / mass
    }
    
    mutating func applyFriction(_ friction: CGFloat) {
        velocity.x *= friction
        velocity.y *= friction
    }
    
    // MARK: - Collision Detection
    func distance(to other: Ball) -> CGFloat {
        let dx = position.x - other.position.x
        let dy = position.y - other.position.y
        return sqrt(dx * dx + dy * dy)
    }
    
    func isColliding(with other: Ball) -> Bool {
        return distance(to: other) < (radius + other.radius)
    }
    
    // MARK: - Boundary Checks
    func isOutOfBounds(in bounds: CGRect) -> Bool {
        return position.x - radius < bounds.minX ||
               position.x + radius > bounds.maxX ||
               position.y - radius < bounds.minY ||
               position.y + radius > bounds.maxY
    }
    
    mutating func constrainToBounds(_ bounds: CGRect, restitution: CGFloat = 0.8) {
        if position.x - radius < bounds.minX {
            position.x = bounds.minX + radius
            velocity.x *= -restitution
        }
        if position.x + radius > bounds.maxX {
            position.x = bounds.maxX - radius
            velocity.x *= -restitution
        }
        if position.y - radius < bounds.minY {
            position.y = bounds.minY + radius
            velocity.y *= -restitution
        }
        if position.y + radius > bounds.maxY {
            position.y = bounds.maxY - radius
            velocity.y *= -restitution
        }
    }
}

// MARK: - Ball Position
struct BallPosition: Equatable {
    var x: CGFloat
    var y: CGFloat
    
    init(x: CGFloat, y: CGFloat) {
        self.x = x
        self.y = y
    }
    
    init(_ point: CGPoint) {
        self.x = point.x
        self.y = point.y
    }
    
    var cgPoint: CGPoint {
        return CGPoint(x: x, y: y)
    }
    
    static func +(lhs: BallPosition, rhs: CGPoint) -> BallPosition {
        return BallPosition(x: lhs.x + rhs.x, y: lhs.y + rhs.y)
    }
    
    static func -(lhs: BallPosition, rhs: BallPosition) -> CGPoint {
        return CGPoint(x: lhs.x - rhs.x, y: lhs.y - rhs.y)
    }
}

// MARK: - Ball Color
enum BallColor: CaseIterable {
    case red
    case blue
    case green
    case orange
    case purple
    case teal
    case pink
    case indigo
    case gray
    case yellow
    case brown
    case black
    
    var uiColor: UIColor {
        switch self {
        case .red: return .systemRed
        case .blue: return .systemBlue
        case .green: return .systemGreen
        case .orange: return .systemOrange
        case .purple: return .systemPurple
        case .teal: return .systemTeal
        case .pink: return .systemPink
        case .indigo: return .systemIndigo
        case .gray: return .systemGray
        case .yellow: return .systemYellow
        case .brown: return .systemBrown
        case .black: return .black
        }
    }
    
    static func random() -> BallColor {
        return allCases.randomElement() ?? .blue
    }
}
