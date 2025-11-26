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
        
        playButton.translatesAutoresizingMaskIntoConstraints = false
        playButton.setImage(UIImage(systemName: "pause.fill")?.withConfiguration(UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)), for: .normal)
        playButton.backgroundColor = .white
        playButton.tintColor = .black
        playButton.layer.cornerRadius = 25
        playButton.layer.masksToBounds = true
        view.addSubview(playButton)
        
        slider.translatesAutoresizingMaskIntoConstraints = false
        slider.minimumValue = 0
        slider.maximumValue = Float(viewModel.albumInfo.asset.duration)
        slider.value = 0
        slider.backgroundColor = .white
        slider.layer.cornerRadius = 10
        slider.tintColor = .black
        view.addSubview(slider)
        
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
            
            playButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10),
            playButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            playButton.widthAnchor.constraint(equalToConstant: 50),
            playButton.heightAnchor.constraint(equalToConstant: 50),
            
            slider.bottomAnchor.constraint(equalTo: playButton.safeAreaLayoutGuide.topAnchor, constant: -10),
            slider.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            slider.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            slider.heightAnchor.constraint(equalToConstant: 50),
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
                
                self.timeObserver = self.avPlayer.addPeriodicTimeObserver(
                    forInterval: CMTime(seconds: 0.1, preferredTimescale: 600),
                    queue: .main
                ) { [weak self] time in
                    guard let self = self else { return }
                    
                    if self.slider.isTracking { return }
                    
                    let currentSeconds = CMTimeGetSeconds(time)
                    self.slider.value = Float(currentSeconds)
                }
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
    
    func bind() {
        backButton.rx.tap
            .throttle(.milliseconds(500), scheduler: MainScheduler.instance)
            .subscribe(onNext: { [weak self] in
                self?.dismiss(animated: true)
            })
            .disposed(by: disposeBag)
        
        playButton.rx.tap
            .throttle(.milliseconds(500), scheduler: MainScheduler.instance)
            .subscribe(onNext: { [weak self] in
                guard let self = self else { return }
                if self.viewModel.isPlaying {
                    self.avPlayer.pause()
                    self.playButton.setImage(UIImage(systemName: "play.fill")?.withConfiguration(UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)), for: .normal)
                    self.viewModel.isPlaying = false
                } else {
                    self.avPlayer.play()
                    self.playButton.setImage(UIImage(systemName: "pause.fill")?.withConfiguration(UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)), for: .normal)
                    self.viewModel.isPlaying = true
                }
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
    
    deinit {
        if let timeObserver = timeObserver {
            avPlayer.removeTimeObserver(timeObserver)
        }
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
