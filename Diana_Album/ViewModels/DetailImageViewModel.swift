//
//  DetailImageViewModel.swift
//  Diana_Album
//
//  Created by Yejin Hong on 10/23/25.
//

import RxRelay
import RxSwift
import UIKit
import Photos

final class DetailImageViewModel: BaseViewModel {
    private let albumFetcher = AlbumFetcher()
    
    var albumInfo: AlbumInfo
    var thumbnail: UIImage = UIImage()
    
    init(albumInfo: AlbumInfo) {
        self.albumInfo = albumInfo
    }
    
    func fetchOriginalImage() async -> UIImage? {
        let options = PHImageRequestOptions()
        options.isSynchronous = true
        options.deliveryMode = .highQualityFormat
        
        let image = await albumFetcher.getImage(asset: albumInfo.asset, options: options) ?? UIImage()
        
        return image
    }
}
