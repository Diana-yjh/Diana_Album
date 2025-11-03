//
//  DetailContentView.swift
//  Diana_Album
//
//  Created by Yejin Hong on 10/23/25.
//

import UIKit
import RxSwift

class DetailContentViewController: UIViewController, BaseViewController {
    var viewModel: DetailContentViewModel
    var imageView: UIImageView = UIImageView()
    
    var disposeBag = DisposeBag()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        bind()
        setUI()
    }
    
    init(viewModel: DetailContentViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .custom
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setUI() {
        view.backgroundColor = .white
        
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        imageView.image = viewModel.albumInfo.thumbnail
        
        view.addSubview(imageView)
        
        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            imageView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    func bind() {
        print("Detail Content View bind")
    }
    
    func getDetailContentView() -> UIView? {
        return self.view
    }
}
