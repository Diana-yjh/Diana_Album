//
//  MainViewModel.swift
//  Diana_Album
//
//  Created by Yejin Hong on 10/21/25.
//

import RxSwift
import RxCocoa
import Photos
import UIKit

final class MainViewModel {
    private let permissionManager = AlbumPermissionManager()
    private let albumFetcher = AlbumFetcher()
    
    var albumAuthorizationOK: PublishRelay<Bool> { permissionManager.authorizationStatus }
    var albumContents: PublishRelay<[AlbumInfo]> = PublishRelay()
    
    private let disposeBag = DisposeBag()
    
    private var currentOffset = 0
    private let pageSize = 50
    private var isLoading = false
    
    func checkAlbumAccess() {
        permissionManager.checkPermission()
    }
    
    func loadAlbum(mediaType: PHAssetMediaType, targetSize: CGSize) {
        guard !isLoading else { return }
        isLoading = true
        
        albumFetcher.fetchAlbumContents(mediaType: mediaType, targetSize: targetSize, offset: currentOffset, limit: pageSize)
            .subscribe(onNext: { [weak self] newItems in
                guard let self = self else { return }
                
                if !newItems.isEmpty {
                    self.albumContents.accept(newItems)
                    self.currentOffset += newItems.count
                }
                
                self.isLoading = false
            }, onError: { [weak self] _ in
                self?.isLoading = false
            })
            .disposed(by: disposeBag)
    }
    
    func resetAlbum() {
        currentOffset = 0
        isLoading = false
    }
}
