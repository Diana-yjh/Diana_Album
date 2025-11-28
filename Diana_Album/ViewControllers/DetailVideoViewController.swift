//
//  DetailVideoViewController.swift
//  Diana_Album
//
//  Created by Yejin Hong on 11/14/25.
//

import UIKit
import RxSwift
import AVFoundation

class DetailVideoViewController: UIViewController, BaseViewController, DetailTransitioningProtocol {
    var viewModel: DetailVideoViewModel
    
    private var timeObserver: Any?
    
    var videoScrollView: UIScrollView = UIScrollView()
    var videoView: UIView = UIView()
    var slider: UISlider = UISlider()
    var playButton: UIButton = UIButton()
    var backButton: UIButton = UIButton()
    let bottomStackView: UIStackView = UIStackView()
    
    private var avPlayer = AVPlayer()
    private var avPlayerLayer = AVPlayerLayer()
    
    private var loadTask: Task<Void, Never>?
    
    var disposeBag = DisposeBag()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setUI()
        bind()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        avPlayer.pause()
    }
    
    init(viewModel: DetailVideoViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
        
        modalPresentationStyle = .custom
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setUI() {
        videoScrollView.translatesAutoresizingMaskIntoConstraints = false
        videoScrollView.showsVerticalScrollIndicator = false
        videoScrollView.showsHorizontalScrollIndicator = false
        videoScrollView.maximumZoomScale = 5.0
        videoScrollView.minimumZoomScale = 1.0
        view.addSubview(videoScrollView)
        
        videoView.translatesAutoresizingMaskIntoConstraints = false
        videoScrollView.addSubview(videoView)
        
        avPlayerLayer.videoGravity = .resizeAspect
        videoView.layer.addSublayer(avPlayerLayer)
        
        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.setImage(UIImage(systemName: "chevron.backward")?.withConfiguration(UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)), for: .normal)
        backButton.backgroundColor = .white
        backButton.tintColor = .black
        backButton.layer.cornerRadius = 25
        backButton.layer.masksToBounds = true
        view.addSubview(backButton)
        
        bottomStackView.translatesAutoresizingMaskIntoConstraints = false
        bottomStackView.backgroundColor = .white
        bottomStackView.layer.cornerRadius = 25
        bottomStackView.clipsToBounds = true
        view.addSubview(bottomStackView)
        
        playButton.translatesAutoresizingMaskIntoConstraints = false
        playButton.setImage(UIImage(systemName: "pause.fill")?.withConfiguration(UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)), for: .normal)
        playButton.backgroundColor = .white
        playButton.tintColor = .black
        bottomStackView.addSubview(playButton)
        
        slider.translatesAutoresizingMaskIntoConstraints = false
        slider.minimumValue = 0
        slider.maximumValue = Float(viewModel.albumInfo.asset.duration)
        slider.value = 0
        slider.backgroundColor = .white
        slider.tintColor = .black
        bottomStackView.addSubview(slider)
        
        slider.addTarget(self, action: #selector(sliderValueChanged(_:)), for: .valueChanged)
        
        NSLayoutConstraint.activate([
            videoScrollView.topAnchor.constraint(equalTo: view.topAnchor),
            videoScrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            videoScrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            videoScrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 10),
            backButton.widthAnchor.constraint(equalToConstant: 50),
            backButton.heightAnchor.constraint(equalToConstant: 50),
            
            playButton.topAnchor.constraint(equalTo: bottomStackView.topAnchor),
            playButton.bottomAnchor.constraint(equalTo: bottomStackView.bottomAnchor),
            playButton.leadingAnchor.constraint(equalTo: bottomStackView.leadingAnchor),
            playButton.widthAnchor.constraint(equalToConstant: 50),
            
            slider.topAnchor.constraint(equalTo: bottomStackView.topAnchor),
            slider.bottomAnchor.constraint(equalTo: bottomStackView.bottomAnchor),
            slider.leadingAnchor.constraint(equalTo: playButton.trailingAnchor, constant: 10),
            slider.trailingAnchor.constraint(equalTo: bottomStackView.trailingAnchor, constant: -30),
            
            bottomStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            bottomStackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -30),
            bottomStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            bottomStackView.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        loadTask = Task { [weak self] in
            guard let self = self else { return }
            let aVPlayerItem: AVPlayerItem = await self.viewModel.fetchOriginalVideo()
            if Task.isCancelled { return }
            await MainActor.run {
                self.configureInitialZoom()
                
                self.avPlayer.replaceCurrentItem(with: aVPlayerItem)
                self.avPlayerLayer.player = self.avPlayer
                self.avPlayerLayer.frame = self.videoView.bounds
                self.avPlayer.play()
                
                self.viewModel.isPlaying(true)
            }
        }
    }
    
    private func configureInitialZoom() {
        guard let thumbnail = viewModel.albumInfo.thumbnail else { return }
        guard thumbnail.size.width > 0 && thumbnail.size.height > 0 else { return }
        
        let scrollViewSize = videoScrollView.bounds.size
        let widthScale = scrollViewSize.width / thumbnail.size.width
        let heightScale = scrollViewSize.height / thumbnail.size.height
        let minScale = min(widthScale, heightScale)
        
        videoScrollView.minimumZoomScale = minScale
        videoScrollView.zoomScale = minScale
        
        let videoViewWidth = thumbnail.size.width * minScale
        let videoViewHeight = thumbnail.size.height * minScale
        videoView.frame = CGRect(x: 0, y: 0, width: videoViewWidth, height: videoViewHeight)
        
        centerImage()
    }
    
    private func observePlayerTime(interval: TimeInterval = 0.1) -> Observable<Float> {
        return Observable.create { [weak self] observer in
            guard let self = self else {
                observer.onCompleted()
                return Disposables.create()
            }
            
            let cmInterval = CMTime(seconds: interval, preferredTimescale: 600)
            
            let token = self.avPlayer.addPeriodicTimeObserver(
                forInterval: cmInterval,
                queue: .main
            ) { time in
                let seconds = CMTimeGetSeconds(time)
                observer.onNext(Float(seconds))
            }
            
            return Disposables.create { [weak self] in
                if let self = self {
                    self.avPlayer.removeTimeObserver(token)
                }
            }
        }
    }
    
    func bind() {
        backButton.rx.tap
            .throttle(.milliseconds(500), scheduler: MainScheduler.instance)
            .subscribe(onNext: { [weak self] in
                self?.dismiss(animated: true)
            })
            .disposed(by: disposeBag)
        
        playButton.rx.tap
            .withLatestFrom(viewModel.isPlayingRelay.asObservable())
            .map { !$0 }
            .bind(to: viewModel.isPlayingRelay)
            .disposed(by: disposeBag)
        
        observePlayerTime(interval: 0.1)
            .observe(on: MainScheduler.instance)
            .withUnretained(self)
            .subscribe(onNext: { vc, seconds in
                if vc.slider.isTracking { return }
                vc.slider.value = seconds
                
                if seconds >= Float(vc.viewModel.albumInfo.asset.duration) {
                    vc.viewModel.isPlaying(false)
                    vc.avPlayer.pause()
                    vc.avPlayer.seek(to: .zero)
                    vc.slider.value = .zero
                }
            })
            .disposed(by: disposeBag)
        
        viewModel.isPlayingRelay
            .distinctUntilChanged()
            .withUnretained(self)
            .subscribe(onNext: { vc, isPlaying in
                if isPlaying {
                    vc.avPlayer.play()
                    vc.playButton.setImage(
                        UIImage(systemName: "pause.fill")?.withConfiguration(
                            UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)
                        ),
                        for: .normal
                    )
                } else {
                    vc.avPlayer.pause()
                    vc.playButton.setImage(
                        UIImage(systemName: "play.fill")?.withConfiguration(
                            UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)
                        ),
                        for: .normal
                    )
                }
            })
            .disposed(by: disposeBag)
        
        slider.rx.controlEvent([.touchDown])
            .withUnretained(self)
            .subscribe(onNext: { vc, _ in
                vc.avPlayer.pause()
                vc.viewModel.isPlaying(false)
            })
            .disposed(by: disposeBag)
        
        slider.rx.controlEvent([.touchUpOutside, .touchUpInside])
            .withUnretained(self)
            .subscribe(onNext: { vc, _ in
                vc.avPlayer.play()
                vc.viewModel.isPlaying(true)
            })
            .disposed(by: disposeBag)
        
        
        slider.rx.value
            .distinctUntilChanged()
            .withUnretained(self)
            .subscribe(onNext: { vc, value in
                let time = CMTime(seconds: Double(value), preferredTimescale: 600)
                vc.avPlayer.seek(to: time, toleranceBefore: .zero, toleranceAfter: .zero)
            })
            .disposed(by: disposeBag)
    }
    
    func getThumbnailView() -> UIImage? {
        return viewModel.albumInfo.thumbnail
    }
    
    func getContentFrame() -> CGRect? {
        let videoWidth = CGFloat(viewModel.albumInfo.asset.pixelWidth)
        let videoHeight = CGFloat(viewModel.albumInfo.asset.pixelHeight)
        
        guard videoWidth > 0 && videoHeight > 0 else { return nil }
        
        let videoRatio = videoHeight / videoWidth
        
        let viewWidth = view.frame.width
        let viewHeight = view.frame.height
        
        guard viewWidth > 0 && viewHeight > 0 else { return nil }
        
        let viewRatio = viewHeight / viewWidth
        
        var finalWidth: CGFloat
        var finalHeight: CGFloat
        var originX: CGFloat
        var originY: CGFloat
        
        if videoRatio > viewRatio {
            finalHeight = viewHeight
            finalWidth = finalHeight / videoRatio
        } else {
            finalWidth = viewWidth
            finalHeight = finalWidth * videoRatio
        }
        
        originX = (viewWidth - finalWidth) / 2
        originY = (viewHeight - finalHeight) / 2
        
        return CGRect(x: originX, y: originY, width: finalWidth, height: finalHeight)
    }
    
    func getDetailContentView() -> UIView? {
        return videoView
    }
    
    
    private func centerImage() {
        let scrollViewSize = videoScrollView.bounds.size
        let imageViewSize = videoView.frame.size
        
        let verticalPadding = max(0, (scrollViewSize.height - imageViewSize.height)/2)
        let horizontalPadding = max(0, (scrollViewSize.width - imageViewSize.width)/2)
        
        videoScrollView.contentInset = UIEdgeInsets(
            top: verticalPadding,
            left: horizontalPadding,
            bottom: verticalPadding,
            right: horizontalPadding
        )
    }
    
    @objc private func sliderValueChanged(_ sender: UISlider) {
        let seconds = Double(sender.value)
        let time = CMTime(seconds: seconds, preferredTimescale: 600)
        
        avPlayer.seek(
            to: time,
            toleranceBefore: .zero,
            toleranceAfter: .zero
        )
    }
}

extension DetailVideoViewController: UIScrollViewDelegate {
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return videoView
    }
    
    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        centerImage()
    }
}
