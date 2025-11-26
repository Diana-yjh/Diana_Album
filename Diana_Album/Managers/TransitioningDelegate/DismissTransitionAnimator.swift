//
//  DismissTransitionAnimator.swift
//  Diana_Album
//
//  Created by Yejin Hong on 10/28/25.
//

import UIKit

final class DismissTransitionAnimator: NSObject {
    private let config: TransitionConfiguration
    private let referenceView: UIView
    private var transitionContext: UIViewControllerContextTransitioning? // 애니메이션 실행시 필요한 정보
    
    init(config: TransitionConfiguration, referenceView: UIView) {
        self.config = config
        self.referenceView = referenceView
    }
}

extension DismissTransitionAnimator: UIViewControllerAnimatedTransitioning {
    func transitionDuration(using transitionContext: (any UIViewControllerContextTransitioning)?) -> TimeInterval {
        return config.duration
    }
    
    func animateTransition(using transitionContext: any UIViewControllerContextTransitioning) {
        print("\(#function)")
    }
    
    
    func animationEnded(_ transitionCompleted: Bool) {
        transitionContext = nil
    }
}

extension DismissTransitionAnimator: UIViewControllerInteractiveTransitioning {
    func startInteractiveTransition(_ transitionContext: any UIViewControllerContextTransitioning) {
        guard let fromViewController = transitionContext.viewController(forKey: .from),
              let detailContentViewController = fromViewController as? (UIViewController & DetailTransitioningProtocol) else {
            transitionContext.completeTransition(false)
            return
        }
        
        self.transitionContext = transitionContext
        
        let containerView = transitionContext.containerView
        
        let startFrame = containerView.convert(detailContentViewController.view.frame, to: detailContentViewController.view)
        
        guard let transitionSnapshot = detailContentViewController.view.snapshotView(afterScreenUpdates: false) else {
            transitionContext.completeTransition(false)
            return
        }
        
        transitionSnapshot.frame = startFrame
        
        fromViewController.view.isHidden = true
        
        containerView.addSubview(transitionSnapshot)
        
        guard let referenceSuperview = referenceView.superview else {
            transitionSnapshot.removeFromSuperview()
            transitionContext.completeTransition(false)
            return
        }
        
        let endFrame = containerView.convert(referenceView.bounds, from: referenceSuperview)
        
        UIView.animate(withDuration: config.duration,
                       delay: config.delay,
                       usingSpringWithDamping: config.springWithDamping,
                       initialSpringVelocity: config.initialSpringVelocity,
                       options: [.beginFromCurrentState]) {
            
            transitionSnapshot.frame = endFrame
            transitionSnapshot.contentMode = .scaleAspectFill
            transitionSnapshot.clipsToBounds = true
        } completion: { wasCancelled in
            transitionSnapshot.removeFromSuperview()
            
            transitionContext.completeTransition(true)
        }
    }
}
