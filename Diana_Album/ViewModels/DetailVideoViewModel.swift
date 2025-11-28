//
//  DetailVideoViewModel.swift
//  Diana_Album
//
//  Created by Yejin Hong on 11/21/25.
//

import UIKit
import Photos
import RxSwift
import RxCocoa

class DetailVideoViewModel: BaseViewModel {
    private var albumFetcher = AlbumFetcher()
    
    var albumInfo: AlbumInfo
    var isPlayingRelay = BehaviorRelay<Bool>(value: false)
    
    init(albumInfo: AlbumInfo) {
        self.albumInfo = albumInfo
    }
    
    func isPlaying(_ bool: Bool) {
        isPlayingRelay.accept(bool)
    }
    
    func fetchOriginalVideo() async -> AVPlayerItem {
        let options = PHVideoRequestOptions()
        options.deliveryMode = .automatic
        options.isNetworkAccessAllowed = true
        
        let avPlayerItem = await albumFetcher.getVideo(asset: albumInfo.asset, options: options)
        
        return avPlayerItem
    }
}
