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
    
    func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
        let container = transitionContext.containerView
        
        guard let toViewController = transitionContext.viewController(forKey: .to),
              let detailContentViewController = toViewController as? (UIViewController & DetailTransitioningProtocol),
              let targetImageViewFrame = detailContentViewController.getContentFrame() else {
            transitionContext.completeTransition(false)
            return
        }
        
        let startFrame = referenceView.convert(referenceView.bounds, to: container)
        
        let finalFrame = transitionContext.finalFrame(for: toViewController)
        toViewController.view.frame = finalFrame
        container.addSubview(toViewController.view)
        
        var endFrame: CGRect = container.bounds
        
        let thumbnailImageView = UIImageView() // 추가
        var targetImageView: UIView = UIView()
        
        targetImageView = detailContentViewController.getDetailContentView() ?? UIView()
        
        thumbnailImageView.image = detailContentViewController.getThumbnailView()
        thumbnailImageView.frame = startFrame
        targetImageView.alpha = 0
        endFrame = targetImageView.convert(targetImageViewFrame, to: container)
        
        toViewController.view.alpha = 0
        referenceView.isHidden = true
        
        container.addSubview(thumbnailImageView)
        
        UIView.animate(withDuration: config.duration,
                       delay: config.delay,
                       usingSpringWithDamping: config.springWithDamping,
                       initialSpringVelocity: config.initialSpringVelocity,
                       options: [.beginFromCurrentState, .curveEaseInOut]) {
            
            thumbnailImageView.frame = endFrame
            
            toViewController.view.alpha = 1.0
            toViewController.view.backgroundColor = .white
            
        } completion: { finished in
            targetImageView.alpha = 1
            thumbnailImageView.removeFromSuperview()
            
            self.referenceView.isHidden = false
            transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
        }
    }
    
    func animationEnded(_ transitionCompleted: Bool) {
        transitionContext = nil
    }
}
