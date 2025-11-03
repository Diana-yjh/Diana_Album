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
    
    var selectedCell: AlbumCell?
    var selectedCellImageViewSnapshot: UIView?

    func checkAlbumAccess() {
        permissionManager.checkPermission()
    }

    func loadAlbum(mediaType: PHAssetMediaType, targetSize: CGSize) {
        albumFetcher.fetchAlbumContents(mediaType: mediaType, targetSize: targetSize)
            .bind(to: albumContents)
            .disposed(by: disposeBag)
    }
}
