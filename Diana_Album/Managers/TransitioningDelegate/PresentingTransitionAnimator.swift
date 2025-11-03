//
//  PresentingTransitionAnimator.swift
//  Diana_Album
//
//  Created by Yejin Hong on 10/28/25.
//

import UIKit

final class PresentingTransitionAnimator: NSObject {
    private let config: TransitionConfiguration
    private let referenceView: UIView
    private var transitionContext: UIViewControllerContextTransitioning? // 애니메이션 실행시 필요한 정보
    
    init(config: TransitionConfiguration, referenceView: UIView) {
        self.config = config
        self.referenceView = referenceView
    }
}

extension PresentingTransitionAnimator: UIViewControllerAnimatedTransitioning {
    func transitionDuration(using transitionContext: (any UIViewControllerContextTransitioning)?) -> TimeInterval {
        return config.duration
    }
    
    // Non-Interactive인 경우
    func animateTransition(using transitionContext: any UIViewControllerContextTransitioning) {
        let containerView = transitionContext.containerView // Animation의 SuperView
        
        guard let toViewController = transitionContext.viewController(forKey: .to) else { return } // 이동할 View
        
        self.transitionContext = transitionContext // ?
        
        let backgroundView = UIView(frame: containerView.bounds)
        backgroundView.backgroundColor = .white
        backgroundView.alpha = 0
        containerView.addSubview(backgroundView)
        
        let transitionStartFrame = containerView.convert(referenceView.bounds, from: referenceView)
        let transitionView = UIView(frame: transitionStartFrame)
        transitionView.backgroundColor = .clear
        containerView.addSubview(transitionView)
        
        let transitionTargetFrame: CGRect
        var targetColor: UIColor? = .white
        
        if let detailContentViewController = toViewController as? DetailContentViewController,
           let detailContentView = detailContentViewController.getDetailContentView() {
            transitionTargetFrame = detailContentView.frame
            targetColor = detailContentView.backgroundColor
        } else {
            transitionTargetFrame = containerView.bounds
        }
          
        toViewController.view.isHidden = true
        containerView.addSubview(toViewController.view)
        
        UIView.animate(
            withDuration: config.duration,
            delay: config.delay,
            usingSpringWithDamping: config.springWithDamping,
            initialSpringVelocity: config.initialSpringVelocity,
            options: [.beginFromCurrentState]
        ) {
            backgroundView.alpha = 1
            transitionView.frame = transitionTargetFrame
            transitionView.backgroundColor = targetColor
        } completion: { _ in
            backgroundView.removeFromSuperview()
            transitionView.removeFromSuperview()
            toViewController.view.backgroundColor = .white
            toViewController.view.isHidden = false
            transitionContext.completeTransition(transitionContext.transitionWasCancelled == false)
        }
    }

    func animationEnded(_ transitionCompleted: Bool) {
        transitionContext = nil
    }
}

extension PresentingTransitionAnimator: UIViewControllerInteractiveTransitioning {
    // Interactive인 경우
    func startInteractiveTransition(_ transitionContext: any UIViewControllerContextTransitioning) {
        
    }
}
