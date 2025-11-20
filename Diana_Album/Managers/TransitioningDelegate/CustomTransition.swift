//
//  CustomTransition.swift
//  Diana_Album
//
//  Created by Yejin Hong on 10/28/25.
//

import UIKit

final class CustomTransition: NSObject {
    private let config: TransitionConfiguration
    private let referenceView: UIView
    
    private let presentingTransitionAnimator: PresentingTransitionAnimator
    private let dismissTransitionAnimator: DismissTransitionAnimator
    
    private var presentationController: UIPresentationController?
    
    private var currentTranslationX: CGFloat = 0
    private var currentTranslationY: CGFloat = 0
    
    init(config: TransitionConfiguration = TransitionConfiguration(), referenceView: UIView) {
        self.config = config
        self.referenceView = referenceView
        
        presentingTransitionAnimator = PresentingTransitionAnimator(
            config: config,
            referenceView: referenceView
        )
        
        dismissTransitionAnimator = DismissTransitionAnimator(
            config: config,
            referenceView: referenceView
        )
    }
}

extension CustomTransition: UIViewControllerTransitioningDelegate {
    // 뷰 컨트롤러를 프레젠팅할 때 트랜지션 애니메이터 객체를 요청하는 메서드
    func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? {
        return presentingTransitionAnimator
    }
    
    // 뷰 컨트롤러를 디스미스할 때 트렌지션 애니메이터 객체를 요청하는 메서드
    func animationController(forDismissed dismissed: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? {
        return dismissTransitionAnimator
    }
    
    // Interactive animator 객체가 있는지 확인(Present)
    func interactionControllerForPresentation(using animator: any UIViewControllerAnimatedTransitioning) -> (any UIViewControllerInteractiveTransitioning)? {
        return nil
    }
    
    // Interactive animator 객체가 있는지 확인(Dismiss)
    func interactionControllerForDismissal(using animator: any UIViewControllerAnimatedTransitioning) -> (any UIViewControllerInteractiveTransitioning)? {
        return dismissTransitionAnimator
    }
    
    // Presented: 표시 될 ViewController, Presenting: 표시를 요청한 ViewController
    func presentationController(forPresented presented: UIViewController, presenting: UIViewController?, source: UIViewController) -> UIPresentationController? {
        let presentationController = UIPresentationController(
            presentedViewController: presented,
            presenting: source
        )
        
        let panGestureRecognizer = UIPanGestureRecognizer(
            target: self,
            action: #selector(handlePanGesture(_:))
        )
        
        presented.view.addGestureRecognizer(panGestureRecognizer)
        
        self.presentationController = presentationController
        
        return presentationController
    }
    
    @objc
    private func handlePanGesture(_ gestureRecognizer: UIPanGestureRecognizer) {
        guard let presentedViewController = presentationController?.presentedViewController else {
            return
        }
        
        switch gestureRecognizer.state {
        case .changed:
            let translation = gestureRecognizer.translation(in: presentedViewController.view)
            
            presentedViewController.view.transform = CGAffineTransform(translationX: translation.x, y: translation.y)
            currentTranslationX = translation.x
            currentTranslationY = translation.y
            presentedViewController.view.backgroundColor = UIColor(white: 1.0, alpha: 1.0 - (abs(currentTranslationY) / (presentedViewController.view.frame.height / 2)))
        case .ended, .cancelled:
            if currentTranslationY > config.panGestureDismissThreshold {
                presentedViewController.dismiss(animated: true, completion: nil)
            } else {
                presentedViewController.view.backgroundColor = UIColor(white: 1.0, alpha: 1.0)
                
                currentTranslationX = 0
                currentTranslationY = 0
                
                UIView.animate(withDuration: 0.1) {
                    presentedViewController.view.transform = .identity
                }
            }
        default:
            break
        }
    }
}
