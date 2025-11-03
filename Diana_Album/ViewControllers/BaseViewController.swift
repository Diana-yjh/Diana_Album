//
//  BaseViewController.swift
//  Diana_Album
//
//  Created by Yejin Hong on 10/21/25.
//

import UIKit
import RxSwift

protocol BaseViewController: AnyObject {
    var disposeBag: DisposeBag { get set }
    
    func setUI()
    func bind()
}
