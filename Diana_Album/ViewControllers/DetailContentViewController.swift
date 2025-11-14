//
//  DetailContentViewController.swift
//  Diana_Album
//
//  Created by Yejin Hong on 10/23/25.
//

import UIKit
import RxSwift

class DetailContentViewController: UIViewController, BaseViewController {
    var viewModel: DetailContentViewModel
    var imageView: UIImageView = UIImageView()
    var imageScrollView: UIScrollView = UIScrollView()
    var backButton: UIButton = UIButton()
    
    private var loadTask: Task<Void, Never>?
    
    var disposeBag = DisposeBag()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setUI()
        bind()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        startLoadingOriginalIfNeeded()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        loadTask?.cancel()
        loadTask = nil
    }
    
    deinit {
        loadTask?.cancel()
    }
    
    override func viewDidLayoutSubviews() {
        if imageView.image != nil {
            configureInitialZoom()
        }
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
        imageScrollView.delegate = self
        imageScrollView.translatesAutoresizingMaskIntoConstraints = false
        imageScrollView.showsVerticalScrollIndicator = false
        imageScrollView.showsHorizontalScrollIndicator = false
        imageScrollView.maximumZoomScale = 5.0
        imageScrollView.minimumZoomScale = 1.0
        view.addSubview(imageScrollView)
        
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.image = viewModel.thumbnail
        imageView.isUserInteractionEnabled = true
        imageScrollView.addSubview(imageView)
        
        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.setImage(UIImage(named: "chevron.backward"), for: .normal)
        backButton.backgroundColor = .black
        backButton.tintColor = .white
        backButton.layer.cornerRadius = 10
        backButton.layer.masksToBounds = true
        view.addSubview(backButton)
        
        NSLayoutConstraint.activate([
            imageScrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            imageScrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            imageScrollView.topAnchor.constraint(equalTo: view.topAnchor),
            imageScrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 10),
            backButton.widthAnchor.constraint(equalToConstant: 50),
            backButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    func bind() {
        backButton.rx.tap
            .throttle(.milliseconds(500), scheduler: MainScheduler.instance)
            .subscribe(onNext: { [weak self] in
                self?.dismiss(animated: true)
            })
            .disposed(by: disposeBag)
    }
    
    private func startLoadingOriginalIfNeeded() {
        guard loadTask == nil else { return }
        
        loadTask = Task { [weak self] in
            guard let self = self else { return }
            let image = await self.viewModel.fetchOriginalImage()
            if Task.isCancelled { return }
            await MainActor.run {
                if let image = image {
                    self.imageView.image = image
                    self.configureInitialZoom()
                }
            }
        }
    }
    
    private func configureInitialZoom() {
        guard let image = imageView.image else { return }
        guard image.size.width > 0 && image.size.height > 0 else { return }
        
        let scrollViewSize = imageScrollView.bounds.size
        let widthScale = scrollViewSize.width / image.size.width
        let heightScale = scrollViewSize.height / image.size.height
        let minScale = min(widthScale, heightScale)
        
        imageScrollView.minimumZoomScale = minScale
        imageScrollView.zoomScale = minScale
        
        let imageViewWidth = image.size.width * minScale
        let imageViewHeight = image.size.height * minScale
        imageView.frame = CGRect(x: 0, y: 0, width: imageViewWidth, height: imageViewHeight)
        
        centerImage()
    }
    
    private func centerImage() {
        let scrollViewSize = imageScrollView.bounds.size
        let imageViewSize = imageView.frame.size
        
        let verticalPadding = max(0, (scrollViewSize.height - imageViewSize.height)/2)
        let horizontalPadding = max(0, (scrollViewSize.width - imageViewSize.width)/2)
        
        imageScrollView.contentInset = UIEdgeInsets(
            top: verticalPadding,
            left: horizontalPadding,
            bottom: verticalPadding,
            right: horizontalPadding
        )
    }
    
    func getContentFrame() -> CGRect? {
        // 1. 이미지의 픽셀 크기
        let imageWidth = CGFloat(viewModel.albumInfo.asset.pixelWidth)
        let imageHeight = CGFloat(viewModel.albumInfo.asset.pixelHeight)
        
        // 유효성 검사
        guard imageWidth > 0 && imageHeight > 0 else { return nil }
        
        let imageRatio = imageHeight / imageWidth
        
        // 2. 뷰의 프레임 크기 (DetailContentViewController.view의 크기)
        let viewWidth = view.frame.width
        let viewHeight = view.frame.height
        
        // 유효성 검사
        guard viewWidth > 0 && viewHeight > 0 else { return nil }
        
        let viewRatio = viewHeight / viewWidth
        
        var finalWidth: CGFloat
        var finalHeight: CGFloat
        var originX: CGFloat
        var originY: CGFloat
        
        // 3. Aspect Fit 계산 (비율 비교)
        if imageRatio > viewRatio {
            // 이미지가 뷰보다 세로로 길다 (세로가 기준)
            // 이미지의 높이를 뷰의 높이에 맞추고, 너비를 계산
            finalHeight = viewHeight
            finalWidth = finalHeight / imageRatio
        } else {
            // 이미지가 뷰보다 가로로 길거나 같다 (가로가 기준)
            // 이미지의 너비를 뷰의 너비에 맞추고, 높이를 계산
            finalWidth = viewWidth
            finalHeight = finalWidth * imageRatio
        }
        
        // 4. 중앙 정렬 (Center) 위치 계산
        // 뷰의 크기에서 계산된 이미지 크기를 빼고 2로 나누면 중앙으로 오게 됩니다.
        originX = (viewWidth - finalWidth) / 2
        originY = (viewHeight - finalHeight) / 2
        
        // 5. 최종 CGRect 반환
        return CGRect(x: originX, y: originY, width: finalWidth, height: finalHeight)
    }
    
    func getDetailContentView() -> UIView? {
        return self.imageView
    }
    
    func getThumbnailView() -> UIImage? {
        return viewModel.albumInfo.thumbnail
    }
}

extension DetailContentViewController: UIScrollViewDelegate {
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return imageView
    }
    
    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        centerImage()
    }
}
