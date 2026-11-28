//
//  UIView+Extension.swift
//  music assignment
//
//  Created by Bagas on 17/10/26.
//

import UIKit

extension UIView {
    func addSubviews(_ subviews: UIView...) {
        for subview in subviews {
            addSubview(subview)
        }
    }
    
    func addSubviews(_ subviews: [UIView]) {
        for subview in subviews {
            addSubview(subview)
        }
    }
    
    func fadeIn(
        to alpha: CGFloat = 1.0,
        _ duration: TimeInterval = 0.15,
        delay: TimeInterval = 0.0,
        completion: @escaping ((Bool) -> Void) = { (_: Bool) in }
    ) {
        UIView.animate(
            withDuration: duration,
            delay: delay,
            options: UIView.AnimationOptions.curveEaseIn,
            animations: { self.alpha = alpha },
            completion: completion
        )
    }

    func fadeInWithScale(
        from initialScale: CGFloat = 1.15,
        to endScale: CGFloat = 1,
        _ duration: TimeInterval = 0.5,
        delay: TimeInterval = 0.0,
        completion: @escaping ((Bool) -> Void) = { (_: Bool) in }
    ) {
        transform = CGAffineTransform(scaleX: initialScale, y: initialScale)
        UIView.animate(
            withDuration: duration,
            delay: delay,
            options: .transitionCurlUp,
            animations: {
                self.alpha = 1.0
                self.transform = CGAffineTransform(scaleX: endScale, y: endScale)
            },
            completion: completion
        )
    }
}
