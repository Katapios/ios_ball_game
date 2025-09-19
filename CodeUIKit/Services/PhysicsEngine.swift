//
//  PhysicsEngine.swift
//  CodeUIKit
//
//  Created by Денис Рюмин on 19.09.2025.
//

import UIKit

// MARK: - Physics Engine Protocol
protocol PhysicsEngineProtocol {
    var isRunning: Bool { get }
    var deltaTime: CGFloat { get }
    
    func start()
    func stop()
    func update()
    func setBounds(_ bounds: CGRect)
    func setBalls(_ balls: [Ball])
    func updateBall(_ ball: Ball)
}

// MARK: - Physics Configuration
struct PhysicsConfig {
    let friction: CGFloat
    let restitution: CGFloat
    let gravity: CGPoint
    let maxVelocity: CGFloat
    let deltaTime: CGFloat
    
    static let defaultConfig = PhysicsConfig(
        friction: 0.98,
        restitution: 0.8,
        gravity: CGPoint(x: 0, y: 0),
        maxVelocity: 1000,
        deltaTime: 1.0 / 60.0
    )
    
    static let billiardConfig = PhysicsConfig(
        friction: 0.95,
        restitution: 0.8,
        gravity: CGPoint(x: 0, y: 0),
        maxVelocity: 800,
        deltaTime: 1.0 / 60.0
    )
}

// MARK: - Physics Engine
class PhysicsEngine: PhysicsEngineProtocol {
    
    // MARK: - Properties
    private(set) var isRunning: Bool = false
    private(set) var deltaTime: CGFloat = 1.0 / 60.0
    
    var balls: [Ball] = []
    private var bounds: CGRect = .zero
    private var config: PhysicsConfig
    private var displayLink: CADisplayLink?
    
    // MARK: - Initialization
    
    init(config: PhysicsConfig = .defaultConfig) {
        self.config = config
        self.deltaTime = config.deltaTime
    }
    
    // MARK: - Physics Engine Protocol
    
    func start() {
        guard !isRunning else { return }
        
        isRunning = true
        displayLink = CADisplayLink(target: self, selector: #selector(updatePhysics))
        displayLink?.add(to: .main, forMode: .common)
    }
    
    func stop() {
        guard isRunning else { return }
        
        isRunning = false
        displayLink?.invalidate()
        displayLink = nil
    }
    
    func update() {
        updatePhysics()
    }
    
    func setBounds(_ bounds: CGRect) {
        self.bounds = bounds
    }
    
    func setBalls(_ balls: [Ball]) {
        self.balls = balls
    }
    
    func updateBall(_ ball: Ball) {
        guard let index = balls.firstIndex(where: { $0.id == ball.id }) else { return }
        balls[index] = ball
    }
    
    // MARK: - Physics Update
    
    @objc private func updatePhysics() {
        guard !balls.isEmpty else { return }
        
        // Update each ball
        for i in 0..<balls.count {
            var ball = balls[i]
            
            // Apply physics
            applyPhysics(to: &ball)
            
            // Handle collisions
            handleCollisions(for: &ball, at: i)
            
            // Constrain to bounds
            ball.constrainToBounds(bounds, restitution: config.restitution)
            
            // Update ball in array
            balls[i] = ball
        }
    }
    
    func applyPhysics(to ball: inout Ball) {
        // Apply friction
        ball.applyFriction(config.friction)
        
        // Apply gravity
        ball.applyForce(config.gravity, deltaTime: deltaTime)
        
        // Limit velocity
        let velocityMagnitude = sqrt(ball.velocity.x * ball.velocity.x + ball.velocity.y * ball.velocity.y)
        if velocityMagnitude > config.maxVelocity {
            let scale = config.maxVelocity / velocityMagnitude
            ball.velocity.x *= scale
            ball.velocity.y *= scale
        }
        
        // Update position
        ball.updatePosition(deltaTime: deltaTime)
    }
    
    private func handleCollisions(for ball: inout Ball, at index: Int) {
        // Check collisions with other balls
        for j in (index + 1)..<balls.count {
            var otherBall = balls[j]
            
            if ball.isColliding(with: otherBall) {
                resolveCollision(between: &ball, and: &otherBall)
                balls[j] = otherBall
            }
        }
    }
    
    private func resolveCollision(between ball1: inout Ball, and ball2: inout Ball) {
        let dx = ball1.position.x - ball2.position.x
        let dy = ball1.position.y - ball2.position.y
        let distance = sqrt(dx * dx + dy * dy)
        
        guard distance > 0 else { return }
        
        let minDistance = ball1.radius + ball2.radius
        
        // Normalize collision vector
        let normalX = dx / distance
        let normalY = dy / distance
        
        // Separate balls
        let overlap = minDistance - distance
        let separationX = normalX * overlap * 0.5
        let separationY = normalY * overlap * 0.5
        
        ball1.position.x += separationX
        ball1.position.y += separationY
        ball2.position.x -= separationX
        ball2.position.y -= separationY
        
        // Calculate relative velocity
        let relativeVelocityX = ball1.velocity.x - ball2.velocity.x
        let relativeVelocityY = ball1.velocity.y - ball2.velocity.y
        
        // Project relative velocity onto collision normal
        let velocityAlongNormal = relativeVelocityX * normalX + relativeVelocityY * normalY
        
        // Don't resolve if velocities are separating
        if velocityAlongNormal > 0 {
            return
        }
        
        // Calculate impulse
        let impulse = -(1 + config.restitution) * velocityAlongNormal
        let totalMass = ball1.mass + ball2.mass
        let impulseX = impulse * normalX / totalMass
        let impulseY = impulse * normalY / totalMass
        
        // Apply impulse
        ball1.velocity.x += impulseX * ball2.mass
        ball1.velocity.y += impulseY * ball2.mass
        ball2.velocity.x -= impulseX * ball1.mass
        ball2.velocity.y -= impulseY * ball1.mass
    }
}

// MARK: - Attraction Physics Engine
class AttractionPhysicsEngine: PhysicsEngine {
    
    private var targetPositions: [UUID: BallPosition] = [:]
    private var attractionForce: CGFloat = 500
    private var avoidanceForce: CGFloat = 400
    
    func setTargetPosition(_ position: BallPosition, for ballId: UUID) {
        targetPositions[ballId] = position
    }
    
    func setAttractionForce(_ force: CGFloat) {
        attractionForce = force
    }
    
    func setAvoidanceForce(_ force: CGFloat) {
        avoidanceForce = force
    }
    
    override func applyPhysics(to ball: inout Ball) {
        // Apply base physics
        super.applyPhysics(to: &ball)
        
        // Apply attraction force to target
        if let targetPosition = targetPositions[ball.id] {
            applyAttractionForce(to: &ball, target: targetPosition)
        }
        
        // Apply avoidance force to other balls
        applyAvoidanceForce(to: &ball)
    }
    
    private func applyAttractionForce(to ball: inout Ball, target: BallPosition) {
        let directionToTarget = CGPoint(
            x: target.x - ball.position.x,
            y: target.y - ball.position.y
        )
        let distanceToTarget = sqrt(directionToTarget.x * directionToTarget.x + directionToTarget.y * directionToTarget.y)
        
        if distanceToTarget > 3 {
            let normalizedDirection = CGPoint(
                x: directionToTarget.x / distanceToTarget,
                y: directionToTarget.y / distanceToTarget
            )
            
            let force = CGPoint(
                x: normalizedDirection.x * attractionForce,
                y: normalizedDirection.y * attractionForce
            )
            
            ball.applyForce(force, deltaTime: deltaTime)
        } else {
            // Reached target - stop
            ball.velocity = .zero
            ball.position = target
        }
    }
    
    private func applyAvoidanceForce(to ball: inout Ball) {
        for otherBall in balls {
            guard otherBall.id != ball.id else { continue }
            
            let dx = ball.position.x - otherBall.position.x
            let dy = ball.position.y - otherBall.position.y
            let distance = sqrt(dx * dx + dy * dy)
            let minDistance = ball.radius + otherBall.radius + 20
            
            if distance < minDistance && distance > 0 {
                let normalizedX = dx / distance
                let normalizedY = dy / distance
                let avoidanceStrength = (minDistance - distance) / minDistance
                
                let force = CGPoint(
                    x: normalizedX * avoidanceForce * avoidanceStrength * avoidanceStrength,
                    y: normalizedY * avoidanceForce * avoidanceStrength * avoidanceStrength
                )
                
                ball.applyForce(force, deltaTime: deltaTime)
                
                // Additional separation
                let separationForce = CGFloat((minDistance - distance) * 0.5)
                ball.position.x += normalizedX * separationForce
                ball.position.y += normalizedY * separationForce
            }
        }
    }
}
