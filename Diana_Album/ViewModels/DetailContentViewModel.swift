//
//  DetailContentViewModel.swift
//  Diana_Album
//
//  Created by Yejin Hong on 10/23/25.
//

import RxRelay
import RxSwift
import UIKit
import Photos

final class DetailContentViewModel {
    private let albumFetcher = AlbumFetcher()
    var albumInfo: AlbumInfo
    var thumbnail: UIImage = UIImage()
    var isTouched = BehaviorRelay<Bool>(value: false)
    
    init(albumInfo: AlbumInfo) {
        self.albumInfo = albumInfo
    }
    
    func setTouhced(_ touched: Bool) {
        isTouched.accept(!touched)
    }
    
    func fetchOriginalImage() async -> UIImage? {
        let options = PHImageRequestOptions()
        options.isSynchronous = true
        options.deliveryMode = .highQualityFormat
        
        let image = await albumFetcher.getImage(asset: albumInfo.asset, targetSize: PHImageManagerMaximumSize, options: options) ?? UIImage()
        
        return image
    }
}
