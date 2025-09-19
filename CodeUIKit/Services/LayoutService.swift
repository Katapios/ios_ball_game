//
//  LayoutService.swift
//  CodeUIKit
//
//  Created by Денис Рюмин on 19.09.2025.
//

import UIKit

// MARK: - Layout Service Protocol
protocol LayoutServiceProtocol {
    func calculateGridLayout(ballCount: Int, columnsCount: Int, ballSize: CGFloat, spacing: CGFloat) -> GridLayout
    func calculateContainerSize(for layout: GridLayout) -> CGSize
    func centerContainer(in bounds: CGRect, containerSize: CGSize) -> CGRect
    func calculateBallPosition(in grid: GridLayout, at index: Int) -> BallPosition
}

// MARK: - Grid Layout Model
struct GridLayout {
    let columnsCount: Int
    let rowsCount: Int
    let ballSize: CGFloat
    let spacing: CGFloat
    let totalWidth: CGFloat
    let totalHeight: CGFloat
    
    var ballCount: Int {
        return columnsCount * rowsCount
    }
    
    func positionForBall(at index: Int) -> BallPosition {
        let row = index / columnsCount
        let col = index % columnsCount
        
        let x = CGFloat(col) * (ballSize + spacing)
        let y = CGFloat(row) * (ballSize + spacing)
        
        return BallPosition(x: x, y: y)
    }
}

// MARK: - Layout Service
class LayoutService: LayoutServiceProtocol {
    
    // MARK: - Grid Layout Calculation
    
    func calculateGridLayout(ballCount: Int, columnsCount: Int, ballSize: CGFloat, spacing: CGFloat) -> GridLayout {
        let rowsCount = Int(ceil(Double(ballCount) / Double(columnsCount)))
        let totalWidth = CGFloat(columnsCount) * (ballSize + spacing) - spacing
        let totalHeight = CGFloat(rowsCount) * (ballSize + spacing) - spacing
        
        return GridLayout(
            columnsCount: columnsCount,
            rowsCount: rowsCount,
            ballSize: ballSize,
            spacing: spacing,
            totalWidth: totalWidth,
            totalHeight: totalHeight
        )
    }
    
    func calculateContainerSize(for layout: GridLayout) -> CGSize {
        return CGSize(width: layout.totalWidth, height: layout.totalHeight)
    }
    
    func centerContainer(in bounds: CGRect, containerSize: CGSize) -> CGRect {
        let x = bounds.midX - containerSize.width / 2
        let y = bounds.midY - containerSize.height / 2
        
        return CGRect(
            x: x,
            y: y,
            width: containerSize.width,
            height: containerSize.height
        )
    }
    
    func calculateBallPosition(in grid: GridLayout, at index: Int) -> BallPosition {
        return grid.positionForBall(at: index)
    }
    
    // MARK: - Responsive Layout
    
    func calculateOptimalColumnsCount(for ballCount: Int, in bounds: CGRect, ballSize: CGFloat, spacing: CGFloat) -> Int {
        let availableWidth = bounds.width - 40 // 20px margin on each side
        let ballWithSpacing = ballSize + spacing
        
        let maxColumns = Int(availableWidth / ballWithSpacing)
        let optimalColumns = min(maxColumns, ballCount)
        
        return max(1, optimalColumns)
    }
    
    func calculateOptimalBallSize(for ballCount: Int, in bounds: CGRect, columnsCount: Int, spacing: CGFloat) -> CGFloat {
        let availableWidth = bounds.width - 40 // 20px margin on each side
        let totalSpacing = CGFloat(columnsCount - 1) * spacing
        let availableForBalls = availableWidth - totalSpacing
        
        return availableForBalls / CGFloat(columnsCount)
    }
    
    // MARK: - Animation Layout Helpers
    
    func calculateShufflePositions(for ballCount: Int, in bounds: CGRect, ballSize: CGFloat) -> [BallPosition] {
        var positions: [BallPosition] = []
        let margin: CGFloat = ballSize + 20
        
        for _ in 0..<ballCount {
            let x = CGFloat.random(in: margin...(bounds.width - margin))
            let y = CGFloat.random(in: margin...(bounds.height - margin))
            positions.append(BallPosition(x: x, y: y))
        }
        
        return positions
    }
    
    func calculateCollectionPositions(for balls: [Ball], in bounds: CGRect, columnsCount: Int, ballSize: CGFloat, spacing: CGFloat) -> [BallPosition] {
        let layout = calculateGridLayout(
            ballCount: balls.count,
            columnsCount: columnsCount,
            ballSize: ballSize,
            spacing: spacing
        )
        
        let containerFrame = centerContainer(in: bounds, containerSize: CGSize(width: layout.totalWidth, height: layout.totalHeight))
        
        return balls.enumerated().map { index, _ in
            let gridPosition = layout.positionForBall(at: index)
            return BallPosition(
                x: containerFrame.minX + gridPosition.x + ballSize / 2,
                y: containerFrame.minY + gridPosition.y + ballSize / 2
            )
        }
    }
    
    // MARK: - Constraint Helpers
    
    func createBallConstraints(for ballView: UIView, in containerView: UIView, at position: BallPosition, size: CGFloat) -> [NSLayoutConstraint] {
        return [
            ballView.widthAnchor.constraint(equalToConstant: size),
            ballView.heightAnchor.constraint(equalToConstant: size),
            ballView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: position.x),
            ballView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: position.y)
        ]
    }
    
    func createContainerConstraints(for containerView: UIView, in parentView: UIView, size: CGSize) -> [NSLayoutConstraint] {
        return [
            containerView.centerXAnchor.constraint(equalTo: parentView.centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: parentView.centerYAnchor),
            containerView.widthAnchor.constraint(equalToConstant: size.width),
            containerView.heightAnchor.constraint(equalToConstant: size.height)
        ]
    }
}
