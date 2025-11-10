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
    var backButton: UIButton = UIButton()
    
    private var loadTask: Task<Void, Never>?
    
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
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(true)
        
        startLoadingOriginalIfNeeded()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // 화면을 떠나면 로드 취소
        loadTask?.cancel()
        loadTask = nil
    }
    
    deinit {
        loadTask?.cancel()
    }
    
    func setUI() {
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.image = viewModel.thumbnail
        view.addSubview(imageView)
        
        backButton.translatesAutoresizingMaskIntoConstraints = false
        let backImage = UIImage(named: "chevron.backward")?.withRenderingMode(.alwaysOriginal)
        backButton.setImage(backImage, for: .normal)
        backButton.backgroundColor = .black
        backButton.tintColor = .white
        backButton.layer.cornerRadius = 10
        backButton.layer.masksToBounds = true
        
        view.addSubview(backButton)
        
        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            imageView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 10),
            backButton.widthAnchor.constraint(equalToConstant: 50),
            backButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    func bind() {
        backButton
            .rx
            .tap
            .throttle(.milliseconds(500), scheduler: MainScheduler.instance) // 연속 클릭 방지
            .subscribe(onNext: { [weak self] in
                self?.dismiss(animated: true)
            })
            .disposed(by: disposeBag)
    }
    
    func getDetailContentView() -> UIView? {
        return self.imageView
    }
    
    private func startLoadingOriginalIfNeeded() {
        // 이미 원본이 세팅되어 있거나 로드 중이면 무시
        guard loadTask == nil else { return }
        
        // start Task
        loadTask = Task { [weak self] in
            guard let self = self else { return }
            
            // 실제 비동기 로드
            let image = await self.viewModel.fetchOriginalImage()
            
            // Task 취소되었으면 UI 갱신하지 않음
            if Task.isCancelled { return }
            
            await MainActor.run {
                if let image = image {
                    self.imageView.image = image
                } else {
                    // 실패 처리(플레이스홀더/에러 UI)
                }
            }
        }
    }
}
