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
        
        guard let toVC = transitionContext.viewController(forKey: .to),
              let detailVC = toVC as? DetailContentViewController,
              let targetImageViewFrame = detailVC.getContentFrame() else {
            transitionContext.completeTransition(false)
            return
        }
        
        let startFrame = referenceView.convert(referenceView.bounds, to: container)
        
        let finalFrame = transitionContext.finalFrame(for: toVC)
        toVC.view.frame = finalFrame
        container.addSubview(toVC.view)

        var endFrame: CGRect = container.bounds
        
        let thumbnailImageView = UIImageView() // 추가
        var targetImageView: UIView = UIView()
        
        if let detailVC = toVC as? DetailContentViewController{
            targetImageView = detailVC.getDetailContentView() ?? UIView()
            
            thumbnailImageView.image = detailVC.getThumbnailView()
            thumbnailImageView.frame = startFrame
            targetImageView.alpha = 0
            endFrame = targetImageView.convert(targetImageViewFrame, to: container)
        }
        
        toVC.view.alpha = 0
        referenceView.isHidden = true // 시작 뷰 숨김
        
        container.addSubview(thumbnailImageView)
        
        UIView.animate(withDuration: config.duration,
                       delay: config.delay,
                       usingSpringWithDamping: config.springWithDamping,
                       initialSpringVelocity: config.initialSpringVelocity,
                       options: [.beginFromCurrentState, .curveEaseInOut]) {
            
            thumbnailImageView.frame = endFrame
            
            toVC.view.alpha = 1.0
            toVC.view.backgroundColor = .white
            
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
