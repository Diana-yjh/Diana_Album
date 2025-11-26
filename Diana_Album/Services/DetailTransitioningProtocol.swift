//
//  DetailTransitioningProtocol.swift
//  Diana_Album
//
//  Created by Yejin Hong on 11/26/25.
//

import UIKit

protocol DetailTransitioningProtocol: AnyObject {
    func getContentFrame() -> CGRect?
    func getDetailContentView() -> UIView?
    func getThumbnailView() -> UIImage?
}
