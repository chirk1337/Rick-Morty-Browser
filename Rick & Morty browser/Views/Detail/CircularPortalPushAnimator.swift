//
//  CircularPortalPushAnimator.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 01.10.2025.
//

import UIKit

final class CircularPortalPushAnimator: NSObject, UIViewControllerAnimatedTransitioning {
    private var center = CGPoint()
    private let duration: TimeInterval
    
    init(center: CGPoint, duration: TimeInterval = 0.6) {
        self.center = center
        self.duration = duration
    }
    
    func transitionDuration(using transitionContext: (any UIViewControllerContextTransitioning)?) -> TimeInterval {
        duration
    }
    
    func animateTransition(using ctx: any UIViewControllerContextTransitioning) {
        let container = ctx.containerView
        guard
            let toVC = ctx.viewController(forKey: .to),
            let _ = ctx.viewController(forKey: .from)
        else { ctx.completeTransition(false)
            return
        }
        
        let toView = toVC.view!
        toView.frame = container.bounds
        container.addSubview(toView)
        container.layoutIfNeeded()
        
        // финанльный радиус до самого угла
        let bounds = container.bounds
        let dx = max(center.x, bounds.width - center.x)
        let dy = max(center.y, bounds.height - center.y)
        let endRadius = hypot(dx, dy) + 24
        let startRadius: CGFloat = 8
        
        let startPath = UIBezierPath(arcCenter: center,
                                     radius: startRadius,
                                     startAngle: 0,
                                     endAngle: .pi * 2,
                                     clockwise: true)
        let endPath = UIBezierPath(arcCenter: center,
                                   radius: endRadius,
                                   startAngle: 0,
                                   endAngle: .pi * 2,
                                   clockwise: true)
        let mask = CAShapeLayer()
        mask.path = endPath.cgPath
        toView.layer.mask = mask
        
        let pathAnim = CABasicAnimation(keyPath: "path")
        pathAnim.fromValue = startPath.cgPath
        pathAnim.toValue = endPath.cgPath
        pathAnim.duration = duration
        pathAnim.timingFunction = CAMediaTimingFunction(name: .easeIn)
        mask.add(pathAnim, forKey: "path")
        
        toView.transform = CGAffineTransform(scaleX: 1.02, y: 1.02)
        UIView.animate(withDuration: duration, delay: 0, options: [.curveEaseIn]) {
            toView.transform = .identity
        } completion: { _ in
            toView.layer.mask = nil
            ctx.completeTransition(!ctx.transitionWasCancelled)
        }
    }
}
