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
    
    func fetchAlbumContents(offset: Int, limit: Int) -> Observable<[AlbumInfo]> {
        return Observable.create { observer in
            DispatchQueue.global().async {
                let options = PHFetchOptions()
                options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
                options.fetchLimit = offset + limit // 전체 범위 가져오기
                
                let fetchResult = PHAsset.fetchAssets(with: options)
                let startIndex = min(offset, fetchResult.count)
                let endIndex = min(offset + limit, fetchResult.count)
                
                var albumInfos: [AlbumInfo] = []
                
                let imageOptions = PHImageRequestOptions()
                imageOptions.isSynchronous = true
                imageOptions.deliveryMode = .highQualityFormat
                imageOptions.resizeMode = .exact
                
                let group = DispatchGroup()
                
                if startIndex < endIndex {
                    for i in startIndex..<endIndex {
                        let asset = fetchResult.object(at: i)
                        group.enter()
                        
                        self.imageManager.requestImage(for: asset,
                                                       targetSize: CGSize(width: asset.pixelWidth / 5, height: asset.pixelHeight / 5),
                                                       contentMode: .aspectFill,
                                                       options: imageOptions) { image, _ in
                            albumInfos.append(AlbumInfo(asset: asset,
                                                        thumbnail: image,
                                                        creationDate: asset.creationDate,
                                                        mediaType: asset.mediaType))
                            group.leave()
                        }
                    }
                }
                
                group.notify(queue: .main) {
                    observer.onNext(albumInfos)
                    observer.onCompleted()
                }
            }
            return Disposables.create()
        }
    }
    
    func getImage(asset: PHAsset, options: PHImageRequestOptions) async -> UIImage? {
        await withCheckedContinuation { continuation in
            imageManager.requestImage(
                for: asset,
                targetSize: PHImageManagerMaximumSize,
                contentMode: .aspectFit,
                options: options) { image, _ in
                    continuation.resume(returning: image)
                }
        }
    }
    
    func getVideo(asset: PHAsset, options: PHVideoRequestOptions) async -> AVPlayerItem {
        await withCheckedContinuation { continuation in
            imageManager.requestPlayerItem(forVideo: asset, options: options) { [weak self] playerItem, info in
                
                guard let self = self, let playerItem = playerItem else { return }
                
                continuation.resume(returning: playerItem)
            }
        }
    }
}
