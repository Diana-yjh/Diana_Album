//
//  Double+Extension.swift
//  Diana_Album
//
//  Created by Yejin Hong on 11/14/25.
//

import Foundation

extension Double {
    func convertSecondsToString() -> String {
        let formatter = DateComponentsFormatter()
        
        formatter.allowedUnits = [.minute, .second]
        formatter.unitsStyle = .positional
        formatter.zeroFormattingBehavior = .pad
        
        return formatter.string(from: self) ?? "00:00"
    }
}
