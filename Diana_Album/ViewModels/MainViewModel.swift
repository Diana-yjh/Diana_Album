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

class MainViewModel: NSObject, AlbumService {
    var albumAuthorizationOK = PublishRelay<Bool>()
    var albumContents = BehaviorRelay<[AlbumInfo]>(value: [])
    
    private let disposBag = DisposeBag()
    private let imageManager = PHCachingImageManager()
    
    func setAlbumOptions(mediaType: PHAssetMediaType) {
        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        
        let fetchResult = PHAsset.fetchAssets(with: mediaType, options: options)
        var albumInfos = [AlbumInfo]()
        
        fetchResult.enumerateObjects { asset, _, _ in
            let targetSize = CGSize(width: 200, height: 200)
            let options = PHImageRequestOptions()
            options.isSynchronous = false
            
            var thumbnail: UIImage? = nil
            
            self.imageManager.requestImage(for: asset,
                                           targetSize: targetSize,
                                           contentMode: .aspectFill,
                                           options: options) { image, _ in
                thumbnail = image
            }
            
            let info = AlbumInfo(asset: asset,
                                 thumbnail: thumbnail,
                                 creationDate: asset.creationDate,
                                 mediaType: asset.mediaType)
            albumInfos.append(info)
        }
        
        albumContents.accept(albumInfos)
    }
    
    func getAlbum(albumType: PHAssetCollectionType) {
        let favoritesCollections = PHAssetCollection.fetchAssetCollections(with: albumType, subtype: .smartAlbumFavorites, options: nil)
        favoritesCollections.enumerateObjects { (collection, _, _) in
            print("앨범 이름: \(collection.localizedTitle ?? "unknown")")
        }
    }
    
    func checkAlbumAccessOK() {
        let authorizationStatus = PHPhotoLibrary.authorizationStatus()
        
        switch authorizationStatus {
        case .authorized:
            albumAuthorizationOK.accept(true)
        case .notDetermined, .denied, .restricted, .limited:
            requestAlbumAccess()
        @unknown default:
            requestAlbumAccess()
        }
    }
    
    func requestAlbumAccess() {
        PHPhotoLibrary.requestAuthorization { status in
            switch status {
            case .authorized:
                self.albumAuthorizationOK.accept(true)
            case .denied, .restricted, .notDetermined:
                self.albumAuthorizationOK.accept(false)
            default:
                self.albumAuthorizationOK.accept(false)
            }
        }
    }
}
