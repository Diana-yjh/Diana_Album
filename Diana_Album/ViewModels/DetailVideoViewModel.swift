//
//  DetailVideoViewModel.swift
//  Diana_Album
//
//  Created by Yejin Hong on 11/21/25.
//

import UIKit
import Photos

class DetailVideoViewModel: BaseViewModel {
    private var albumFetcher = AlbumFetcher()
    
    var albumInfo: AlbumInfo
    var isPlaying: Bool = true
    
    init(albumInfo: AlbumInfo) {
        self.albumInfo = albumInfo
    }
    
    func fetchOriginalVideo() async -> AVPlayerItem {
        let options = PHVideoRequestOptions()
        options.deliveryMode = .automatic
        options.isNetworkAccessAllowed = true
        
        let avPlayerItem = await albumFetcher.getVideo(asset: albumInfo.asset, options: options)
        
        return avPlayerItem
    }
}
