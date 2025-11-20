//
//  TransitionConfiguration.swift
//  Diana_Album
//
//  Created by Yejin Hong on 11/3/25.
//

import Foundation

struct TransitionConfiguration {
    var duration: TimeInterval = 0.5
    var panGestureDismissThreshold: CGFloat = 30
    var delay: TimeInterval = 0
    var initialSpringVelocity: CGFloat = 10
    var springWithDamping: CGFloat = 0.9
}
