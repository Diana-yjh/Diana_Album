//
//  DetailContentViewModel.swift
//  Diana_Album
//
//  Created by Yejin Hong on 10/23/25.
//

import RxSwift
import UIKit

final class DetailContentViewModel {
    var albumInfo: AlbumInfo
    
    init(albumInfo: AlbumInfo) {
        self.albumInfo = albumInfo
    }
}
