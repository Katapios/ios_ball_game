//
//  AnimationService.swift
//  CodeUIKit
//
//  Created by Денис Рюмин on 19.09.2025.
//

import UIKit

// MARK: - Animation Service Protocol
protocol AnimationServiceProtocol {
    func animateBallAppearance(_ ball: Ball, completion: (() -> Void)?)
    func animateBallDisappearance(_ ball: Ball, completion: (() -> Void)?)
    func animateBallMovement(from startPosition: BallPosition, to endPosition: BallPosition, duration: TimeInterval, completion: (() -> Void)?)
    func animateShuffle(_ balls: [Ball], completion: (() -> Void)?)
    func animateCollection(_ balls: [Ball], to positions: [BallPosition], completion: (() -> Void)?)
}

// MARK: - Animation Configuration
struct AnimationConfig {
    let duration: TimeInterval
    let springDamping: CGFloat
    let springVelocity: CGFloat
    let options: UIView.AnimationOptions
    
    static let defaultConfig = AnimationConfig(
        duration: 0.3,
        springDamping: 0.7,
        springVelocity: 0.5,
        options: [.curveEaseInOut]
    )
    
    static let shuffleConfig = AnimationConfig(
        duration: 0.8,
        springDamping: 0.6,
        springVelocity: 0.8,
        options: [.curveEaseInOut, .allowUserInteraction]
    )
    
    static let collectionConfig = AnimationConfig(
        duration: 1.2,
        springDamping: 0.8,
        springVelocity: 0.3,
        options: [.curveEaseInOut]
    )
}

// MARK: - Animation Service
class AnimationService: AnimationServiceProtocol {
    
    // MARK: - Properties
    private let config: AnimationConfig
    
    // MARK: - Initialization
    
    init(config: AnimationConfig = .defaultConfig) {
        self.config = config
    }
    
    // MARK: - Ball Animations
    
    func animateBallAppearance(_ ball: Ball, completion: (() -> Void)? = nil) {
        // This would be called on the actual BallView
        // For now, we'll provide the animation parameters
        let animation = BallAppearanceAnimation(ball: ball, config: config)
        animation.execute(completion: completion)
    }
    
    func animateBallDisappearance(_ ball: Ball, completion: (() -> Void)? = nil) {
        let animation = BallDisappearanceAnimation(ball: ball, config: config)
        animation.execute(completion: completion)
    }
    
    func animateBallMovement(from startPosition: BallPosition, to endPosition: BallPosition, duration: TimeInterval, completion: (() -> Void)? = nil) {
        let animation = BallMovementAnimation(
            from: startPosition,
            to: endPosition,
            duration: duration,
            config: config
        )
        animation.execute(completion: completion)
    }
    
    // MARK: - Complex Animations
    
    func animateShuffle(_ balls: [Ball], completion: (() -> Void)? = nil) {
        let animation = ShuffleAnimation(balls: balls, config: .shuffleConfig)
        animation.execute(completion: completion)
    }
    
    func animateCollection(_ balls: [Ball], to positions: [BallPosition], completion: (() -> Void)? = nil) {
        let animation = CollectionAnimation(balls: balls, targetPositions: positions, config: .collectionConfig)
        animation.execute(completion: completion)
    }
}

// MARK: - Base Animation Class
class BaseAnimation {
    let config: AnimationConfig
    
    init(config: AnimationConfig) {
        self.config = config
    }
    
    func execute(completion: (() -> Void)?) {
        // Override in subclasses
        completion?()
    }
}

// MARK: - Ball Appearance Animation
class BallAppearanceAnimation: BaseAnimation {
    let ball: Ball
    
    init(ball: Ball, config: AnimationConfig) {
        self.ball = ball
        super.init(config: config)
    }
    
    override func execute(completion: (() -> Void)?) {
        // Scale from 0 to 1 with spring animation
        UIView.animate(
            withDuration: config.duration,
            delay: 0,
            usingSpringWithDamping: config.springDamping,
            initialSpringVelocity: config.springVelocity,
            options: config.options,
            animations: {
                // This would be applied to the actual BallView
                // view.transform = CGAffineTransform(scaleX: 1.0, y: 1.0)
            },
            completion: { _ in
                completion?()
            }
        )
    }
}

// MARK: - Ball Disappearance Animation
class BallDisappearanceAnimation: BaseAnimation {
    let ball: Ball
    
    init(ball: Ball, config: AnimationConfig) {
        self.ball = ball
        super.init(config: config)
    }
    
    override func execute(completion: (() -> Void)?) {
        // Scale to 0 and fade out
        UIView.animate(
            withDuration: config.duration,
            delay: 0,
            usingSpringWithDamping: config.springDamping,
            initialSpringVelocity: config.springVelocity,
            options: config.options,
            animations: {
                // This would be applied to the actual BallView
                // view.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
                // view.alpha = 0.0
            },
            completion: { _ in
                completion?()
            }
        )
    }
}

// MARK: - Ball Movement Animation
class BallMovementAnimation: BaseAnimation {
    let startPosition: BallPosition
    let endPosition: BallPosition
    let duration: TimeInterval
    
    init(from startPosition: BallPosition, to endPosition: BallPosition, duration: TimeInterval, config: AnimationConfig) {
        self.startPosition = startPosition
        self.endPosition = endPosition
        self.duration = duration
        super.init(config: config)
    }
    
    override func execute(completion: (() -> Void)?) {
        UIView.animate(
            withDuration: duration,
            delay: 0,
            usingSpringWithDamping: config.springDamping,
            initialSpringVelocity: config.springVelocity,
            options: config.options,
            animations: {
                // This would be applied to the actual BallView
                // view.center = endPosition.cgPoint
            },
            completion: { _ in
                completion?()
            }
        )
    }
}

// MARK: - Shuffle Animation
class ShuffleAnimation: BaseAnimation {
    let balls: [Ball]
    
    init(balls: [Ball], config: AnimationConfig) {
        self.balls = balls
        super.init(config: config)
    }
    
    override func execute(completion: (() -> Void)?) {
        // Animate each ball with a slight delay
        for (index, _) in balls.enumerated() {
            let delay = Double(index) * 0.1
            
            UIView.animate(
                withDuration: config.duration,
                delay: delay,
                usingSpringWithDamping: config.springDamping,
                initialSpringVelocity: config.springVelocity,
                options: config.options,
                animations: {
                    // Random rotation and scale
                    let _ = CGFloat.random(in: -Double.pi...Double.pi)
                    let _ = CGFloat.random(in: 0.8...1.2)
                    // view.transform = CGAffineTransform(rotationAngle: randomRotation).scaledBy(x: randomScale, y: randomScale)
                },
                completion: { [weak self] _ in
                    if index == self?.balls.count ?? 0 - 1 {
                        completion?()
                    }
                }
            )
        }
    }
}

// MARK: - Collection Animation
class CollectionAnimation: BaseAnimation {
    let balls: [Ball]
    let targetPositions: [BallPosition]
    
    init(balls: [Ball], targetPositions: [BallPosition], config: AnimationConfig) {
        self.balls = balls
        self.targetPositions = targetPositions
        super.init(config: config)
    }
    
    override func execute(completion: (() -> Void)?) {
        guard balls.count == targetPositions.count else {
            completion?()
            return
        }
        
        var completedAnimations = 0
        let totalAnimations = balls.count
        
        for (index, _) in balls.enumerated() {
            let _ = targetPositions[index]
            let delay = Double(index) * 0.05 // Stagger animations
            
            UIView.animate(
                withDuration: config.duration,
                delay: delay,
                usingSpringWithDamping: config.springDamping,
                initialSpringVelocity: config.springVelocity,
                options: config.options,
                animations: {
                    // Move to target position
                    // view.center = targetPosition.cgPoint
                    // view.transform = CGAffineTransform.identity
                },
                completion: { _ in
                    completedAnimations += 1
                    if completedAnimations == totalAnimations {
                        completion?()
                    }
                }
            )
        }
    }
}
