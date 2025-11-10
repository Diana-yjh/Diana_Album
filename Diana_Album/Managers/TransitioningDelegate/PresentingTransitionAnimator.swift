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
//    func animateTransition(using transitionContext: any UIViewControllerContextTransitioning) {
//        let containerView = transitionContext.containerView // Animation의 SuperView
//        
//        // Context가 가지고 있는 정보: ToView
//        guard let toViewController = transitionContext.viewController(forKey: .to) else { return }
//        
//        self.transitionContext = transitionContext
//        
//        let backgroundView = UIView(frame: containerView.bounds)
//        backgroundView.backgroundColor = .white
//        backgroundView.alpha = 0
//        containerView.addSubview(backgroundView)
//        
//        // referenceView를 ContainerView의 좌표계로 옮겨오기
//        let transitionStartFrame = containerView.convert(referenceView.bounds, from: referenceView)
//        let transitionView = UIView(frame: transitionStartFrame)
//        transitionView.backgroundColor = .clear
//        containerView.addSubview(transitionView)
//        
//        let transitionTargetFrame: CGRect
//        var targetColor: UIColor? = .white
//        
//        if let detailContentViewController = toViewController as? DetailContentViewController,
//           let detailContentView = detailContentViewController.getDetailContentView() {
//            transitionTargetFrame = detailContentView.frame
//            targetColor = detailContentView.backgroundColor
//        } else {
//            transitionTargetFrame = containerView.bounds
//        }
//          
//        toViewController.view.isHidden = true
//        containerView.addSubview(toViewController.view)
//        
//        UIView.animate(
//            withDuration: config.duration,
//            delay: config.delay,
//            usingSpringWithDamping: config.springWithDamping,
//            initialSpringVelocity: config.initialSpringVelocity,
//            options: [.beginFromCurrentState]
//        ) {
//            backgroundView.alpha = 1
//            transitionView.frame = transitionTargetFrame
//            transitionView.backgroundColor = targetColor
//        } completion: { _ in
//            backgroundView.removeFromSuperview()
//            transitionView.removeFromSuperview()
//            toViewController.view.backgroundColor = .white
//            toViewController.view.isHidden = false
//            
//            transitionContext.completeTransition(transitionContext.transitionWasCancelled == false)
//        }
//    }

    // PresentingTransitionAnimator.swift (extension 내부 animateTransition 교체)
    func animateTransition(using transitionContext: any UIViewControllerContextTransitioning) {
        let containerView = transitionContext.containerView

        guard let toVC = transitionContext.viewController(forKey: .to) else {
            transitionContext.completeTransition(false)
            return
        }

        self.transitionContext = transitionContext

        // 배경 뷰 (원한다면 블러/색 변경 가능)
        let backgroundView = UIView(frame: containerView.bounds)
        backgroundView.backgroundColor = .clear
        backgroundView.alpha = 0
        containerView.addSubview(backgroundView)

        // referenceView는 셀의 이미지뷰 (이미 전달되어야 함)
        let startFrame = containerView.convert(referenceView.bounds, from: referenceView)

        // snapshot 생성 (이미지를 그대로 복사해서 사용)
        // snapshot이 nil이면, 빈 뷰로 대체
        let snapshot: UIView
        if let snapshotView = (referenceView as? UIImageView)?.snapshotView(afterScreenUpdates: false) {
            snapshot = snapshotView
        } else if let sv = referenceView.snapshotView(afterScreenUpdates: false) {
            snapshot = sv
        } else {
            snapshot = UIView(frame: startFrame)
            snapshot.backgroundColor = referenceView.backgroundColor ?? .clear
        }

        snapshot.frame = startFrame
        snapshot.clipsToBounds = true

        // 타겟 프레임 계산: Detail의 imageView(또는 view)의 프레임을 컨테이너 좌표계로 변환
        var targetFrame = containerView.bounds
        var targetCornerRadius: CGFloat = 0
        var targetContentMode: UIView.ContentMode = .scaleAspectFill

        if let detailVC = toVC as? DetailContentViewController,
           let detailImageView = detailVC.getDetailContentView() {
            // 반드시 toVC.view 레이아웃이 끝난 뒤(target frame 정확히 계산하기 위해) layoutIfNeeded 호출
            toVC.view.frame = transitionContext.finalFrame(for: toVC)
            toVC.view.layoutIfNeeded()

            targetFrame = containerView.convert(detailImageView.bounds, from: detailImageView)
            if let imgView = detailImageView as? UIImageView {
                targetContentMode = imgView.contentMode
            }
        }

        // 숨김 처리: 원본 참조 뷰와 toVC.view(전환 전엔 숨김)
        referenceView.isHidden = true
        toVC.view.isHidden = true
        containerView.addSubview(toVC.view) // toView 먼저 추가해도 snapshot 위에 놓이도록 아래에서 조정
        containerView.addSubview(snapshot)

        // 애니메이션
        UIView.animate(
            withDuration: config.duration,
            delay: config.delay,
            usingSpringWithDamping: config.springWithDamping,
            initialSpringVelocity: config.initialSpringVelocity,
            options: [.beginFromCurrentState, .curveEaseInOut]
        ) {
            backgroundView.alpha = 1.0
            snapshot.frame = targetFrame
            // snapshot의 콘텐츠 모드를/클립 설정은 snapshot이 UIImageView인 경우에만 의미 있음
            // snapshot.layer.cornerRadius = ... // 필요하면 조정
        } completion: { finished in
            // 정리
            backgroundView.removeFromSuperview()
            snapshot.removeFromSuperview()
            toVC.view.isHidden = false
            self.referenceView.isHidden = false

            // (보수) toVC.view의 background 혹은 디테일 뷰 상태를 보정
            toVC.view.backgroundColor = .white

            transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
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
