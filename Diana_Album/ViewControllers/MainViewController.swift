//
//  MainViewController.swift
//  Diana_Album
//
//  Created by Yejin Hong on 10/21/25.
//

import UIKit
import RxSwift

final class MainViewController: UIViewController, AppViewController {
    var viewModel = MainViewModel()
    var disposeBag = DisposeBag()
    
    private var albumInfos = [AlbumInfo]()
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        let itemSize = (view.bounds.width - 3 * 4) / 4
        layout.itemSize = CGSize(width: itemSize, height: itemSize)
        layout.minimumLineSpacing = 4
        layout.minimumInteritemSpacing = 4
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.register(AlbumCell.self, forCellWithReuseIdentifier: "AlbumCell")
        
        collectionView.dataSource = self
        collectionView.delegate = self
        
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .white
        
        return collectionView
    }()
    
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
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        viewModel.checkAlbumAccessOK()
    }
    
    @objc private func appWillEnterForeground() {
        viewModel.checkAlbumAccessOK()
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
                    self?.viewModel.setAlbumOptions(mediaType: .image)
                } else {
                    print("권한 거절")
                    self?.showAlbumAccessAlert()
                }
            })
            .disposed(by: disposeBag)
        
        viewModel.albumContents
            .bind(onNext: { [weak self] albumInfos in
                self?.albumInfos = albumInfos
                self?.collectionView.reloadData()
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
}
