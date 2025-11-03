//
//  AlbumPermissionManager.swift
//  Diana_Album
//
//  Created by Yejin Hong on 10/22/25.
//

import Photos
import RxSwift
import RxCocoa

final class AlbumPermissionManager {
    var authorizationStatus: PublishRelay<Bool> = PublishRelay()

    func checkPermission() {
        let status = PHPhotoLibrary.authorizationStatus()
        switch status {
        case .authorized:
            authorizationStatus.accept(true)
        case .notDetermined:
            requestPermission()
        case .denied, .restricted, .limited:
            authorizationStatus.accept(false)
        @unknown default:
            authorizationStatus.accept(false)
        }
    }

    private func requestPermission() {
        PHPhotoLibrary.requestAuthorization { status in
            DispatchQueue.main.async {
                self.authorizationStatus.accept(status == .authorized)
            }
        }
    }
}

