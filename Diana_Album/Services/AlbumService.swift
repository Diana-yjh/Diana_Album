//
//  AlbumService.swift
//  Diana_Album
//
//  Created by Yejin Hong on 10/22/25.
//

import RxSwift
import Photos

enum MediaType {
    case all
    case image
    case video
}

protocol AlbumService {
    func setAlbumOptions(mediaType: PHAssetMediaType)
    func getAlbum(albumType: PHAssetCollectionType)
    func requestAlbumAccess()
}
