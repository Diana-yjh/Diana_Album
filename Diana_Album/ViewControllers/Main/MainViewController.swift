//
//  MainViewController.swift
//  Diana_Album
//
//  Created by Yejin Hong on 10/21/25.
//

import UIKit
import RxSwift

final class MainViewController: UIViewController, BaseViewController, UIViewControllerTransitioningDelegate {
    var viewModel: MainViewModel
    var disposeBag = DisposeBag()
    
    var customTransition: CustomTransition?
    
    private var albumInfos = [AlbumInfo]()
    
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        let itemSize = (view.bounds.width - 2 * 2) / 3
        layout.itemSize = CGSize(width: itemSize, height: itemSize)
        layout.minimumLineSpacing = 2
        layout.minimumInteritemSpacing = 2
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.register(AlbumCell.self, forCellWithReuseIdentifier: "AlbumCell")
        
        collectionView.dataSource = self
        collectionView.delegate = self
        
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .white
        
        return collectionView
    }()
    
    init(viewModel: MainViewModel = MainViewModel()) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .white
        
        bind()
        setUI()
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appWillEnterForeground),
            name: UIApplication.willEnterForegroundNotification,
            object: nil
        )
    }
    
    @objc private func appWillEnterForeground() {
        viewModel.checkAlbumAccess()
    }
    
    func setUI() {
        view.backgroundColor = .white
        
        view.addSubview(collectionView)
        
        NSLayoutConstraint.activate([
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    func bind() {
        viewModel.albumAuthorizationOK
            .observe(on: MainScheduler.instance)
            .bind(onNext: { [weak self] isAuth in
                if isAuth {
                    self?.viewModel.loadAlbum()
                } else {
                    print("권한 거절")
                    self?.showAlbumAccessAlert()
                }
            })
            .disposed(by: disposeBag)
        
        viewModel.albumContents
            .bind(onNext: { [weak self] newItems in
                guard let self = self else { return }
                self.albumInfos.append(contentsOf: newItems) // append OK, 중복 없음
                self.collectionView.reloadData()
            })
            .disposed(by: disposeBag)

    }
    
    private func showAlbumAccessAlert() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self, self.view.window != nil else { return }
            
            let alert = UIAlertController(
                title: "사진 접근 권한 필요",
                message: "앱에서 사진에 접근하려면 설정에서 사진 접근을 허용해주세요.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "설정 열기", style: .default) { _ in
                guard let url = URL(string: UIApplication.openSettingsURLString),
                      UIApplication.shared.canOpenURL(url) else { return }
                UIApplication.shared.open(url)
            })
            
            self.present(alert, animated: true)
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

extension MainViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return albumInfos.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "AlbumCell", for: indexPath) as? AlbumCell else {
            return UICollectionViewCell()
        }
        
        cell.configure(with: albumInfos[indexPath.item])
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let cell = collectionView.cellForItem(at: indexPath) else { return }
        
        let referenceView = cell.contentView
        
        let config = TransitionConfiguration()
        customTransition = CustomTransition(config: config, referenceView: referenceView)
        
        let albumInfo = albumInfos[indexPath.item]
        
        if albumInfo.mediaType == .video {
            let detailVideoViewController = DetailVideoViewController(viewModel: .init(albumInfo: albumInfo))
            detailVideoViewController.modalPresentationStyle = .custom
            detailVideoViewController.transitioningDelegate = customTransition
            
            present(detailVideoViewController, animated: true, completion: nil)
        } else {
            let detailImageViewController = DetailImageViewController(viewModel: .init(albumInfo: albumInfo))
            detailImageViewController.modalPresentationStyle = .custom
            detailImageViewController.transitioningDelegate = customTransition
            
            present(detailImageViewController, animated: true, completion: nil)
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = collectionView.contentSize.height
        let frameHeight = scrollView.frame.size.height
        
        if offsetY > contentHeight - frameHeight * 1.2 { // 스크롤 하단 근처
            viewModel.loadAlbum()
        }
    }
}
