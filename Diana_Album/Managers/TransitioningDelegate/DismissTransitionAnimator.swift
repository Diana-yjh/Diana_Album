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
    
    // Non-Interactive인 경우
    func animateTransition(using transitionContext: any UIViewControllerContextTransitioning) {
        guard let fromViewController = transitionContext.viewController(forKey: .from),
        let detailContentViewController = fromViewController as? DetailContentViewController,
        let detailContentView = detailContentViewController.getDetailContentView() else { return }
        
        self.transitionContext = transitionContext
        
        detailContentViewController.view.isHidden = true
        
        let containerView = transitionContext.containerView
        let startPoint = CGPoint(x: detailContentView.frame.minX,
                                 y: detailContentView.frame.minY + detailContentViewController.view.frame.minY)
        let startSize = detailContentView.frame.size
        
        let transitionView = UIView(frame: CGRect(origin: startPoint, size: startSize))
        transitionView.backgroundColor = detailContentView.backgroundColor
        containerView.addSubview(transitionView)
        
        let finalFrame = containerView.convert(referenceView.bounds, from: referenceView)
        
        UIView.animate(withDuration: config.duration,
                       delay: config.delay,
                       usingSpringWithDamping: config.springWithDamping,
                       initialSpringVelocity: config.initialSpringVelocity,
                       options: [.beginFromCurrentState]) {
            transitionView.frame = finalFrame
        } completion: { wasCancelled in
            transitionContext.completeTransition(true)
        }
    }
    
    
    func animationEnded(_ transitionCompleted: Bool) {
        transitionContext = nil
    }
}

extension DismissTransitionAnimator: UIViewControllerInteractiveTransitioning {
    // Interactive인 경우
    func startInteractiveTransition(_ transitionContext: any UIViewControllerContextTransitioning) {
        
    }
}
