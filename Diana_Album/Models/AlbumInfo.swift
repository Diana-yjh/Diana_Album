//
//  AlbumInfo.swift
//  Diana_Album
//
//  Created by Yejin Hong on 10/22/25.
//

import UIKit
import Photos

struct AlbumInfo {
    let asset: PHAsset
    var thumbnail: UIImage?
    let creationDate: Date?
    let mediaType: PHAssetMediaType
}
