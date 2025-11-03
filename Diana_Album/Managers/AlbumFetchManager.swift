//
//  AlbumFetchManager.swift
//  Diana_Album
//
//  Created by Yejin Hong on 10/22/25.
//

import Photos
import RxSwift
import UIKit

final class AlbumFetcher {
    private let imageManager = PHCachingImageManager()

    func fetchAlbumContents(mediaType: PHAssetMediaType, targetSize: CGSize) -> Observable<[AlbumInfo]> {
        return Observable.create { observer in
            let options = PHFetchOptions()
            options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
            
            let fetchResult = PHAsset.fetchAssets(with: options)
            var albumInfos: [AlbumInfo] = []
            let imageOptions = PHImageRequestOptions()
            imageOptions.isSynchronous = false
            imageOptions.deliveryMode = .highQualityFormat

            let group = DispatchGroup()

            fetchResult.enumerateObjects { asset, _, _ in
                group.enter()
                self.imageManager.requestImage(for: asset,
                                               targetSize: targetSize,
                                               contentMode: .aspectFill,
                                               options: imageOptions) { image, _ in
                    let info = AlbumInfo(asset: asset,
                                         thumbnail: image,
                                         creationDate: asset.creationDate,
                                         mediaType: asset.mediaType)
                    albumInfos.append(info)
                    group.leave()
                }
            }

            group.notify(queue: .main) {
                observer.onNext(albumInfos)
                observer.onCompleted()
            }

            return Disposables.create()
        }
    }
}
