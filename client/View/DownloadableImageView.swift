//
//  DownloadableImageView.swift
//  client
//
//  Created by Nurlan Baimbetov on 27.08.2022.
//

import UIKit

var APP_IMAGE_CACHE = NSCache<AnyObject, AnyObject>()
class DownloadableImageView: UIImageView {
    
    var urlString: String?
    var dataTask: URLSessionDataTask?
    
    func downloadToCollectionView(
        at cell: UICollectionViewCell,
        urlStr: String,
        contentMode mode: UIView.ContentMode,
        no_photo: String,
        image_frame: CGRect? = nil
    ) {
        urlString = urlStr

        guard let url = URL(string: urlStr) else { return }
        
        // Check cache first to avoid flickering
        if let imageFromCache = APP_IMAGE_CACHE.object(forKey: urlStr as AnyObject) as? UIImage {
            self.image = imageFromCache
            self.contentMode = mode
            if let image_frame = image_frame {
                self.frame = image_frame
            }
            self.clipsToBounds = true
            return
        }
        
        // Only set placeholder if image not in cache
        image = UIImage(named: no_photo)
        self.contentMode = mode
        if let image_frame = image_frame {
            self.frame = image_frame
        }
        self.clipsToBounds = true
        
        self.dataTask = URLSession.shared.dataTask(with: url) { data, response, error in
            
            guard
                let httpURLResponse = response as? HTTPURLResponse, httpURLResponse.statusCode == 200,
                let mimeType = response?.mimeType, mimeType.hasPrefix("image"),
                let data = data, error == nil,
                let image = UIImage(data: data)
            else {
                DispatchQueue.main.async() { [weak self] in
                    self?.image = UIImage(named: no_photo)
                    self?.contentMode = mode
                    if let image_frame = image_frame {
                        self?.frame = image_frame
                    }
                }
                return
            }
            DispatchQueue.main.async() { [weak self] in
                self?.image = image
                self?.contentMode = mode
                if let image_frame = image_frame {
                    self?.frame = image_frame
                }

                APP_IMAGE_CACHE.setObject(image, forKey: urlStr as AnyObject)
            }
        }
        
        dataTask?.resume()
    }
    
    func downloadToTableView(
        at cell: UITableViewCell,
        urlStr: String,
        contentMode mode: UIView.ContentMode,
        no_photo: String,
        image_frame: CGRect? = nil
    ) {
        urlString = urlStr

        guard let url = URL(string: urlStr) else { return }
        
        // Check cache first to avoid flickering
        if let imageFromCache = APP_IMAGE_CACHE.object(forKey: urlStr as AnyObject) as? UIImage {
            self.image = imageFromCache
            self.contentMode = mode
            if let image_frame = image_frame {
                self.frame = image_frame
            }
            self.clipsToBounds = true
            return
        }
        
        // Only set placeholder if image not in cache
        image = UIImage(named: no_photo)
        self.contentMode = mode
        if let image_frame = image_frame {
            self.frame = image_frame
        }
        self.clipsToBounds = true
        
        self.dataTask = URLSession.shared.dataTask(with: url) { data, response, error in
            
            guard
                let httpURLResponse = response as? HTTPURLResponse, httpURLResponse.statusCode == 200,
                let mimeType = response?.mimeType, mimeType.hasPrefix("image"),
                let data = data, error == nil,
                let image = UIImage(data: data)
            else {
                DispatchQueue.main.async() { [weak self] in
                    self?.image = UIImage(named: no_photo)
                    self?.contentMode = mode
                    if let image_frame = image_frame {
                        self?.frame = image_frame
                    }
                }
                return
            }
            DispatchQueue.main.async() { [weak self] in
                self?.image = image
                self?.contentMode = mode
                if let image_frame = image_frame {
                    self?.frame = image_frame
                }

                APP_IMAGE_CACHE.setObject(image, forKey: urlStr as AnyObject)
            }
        }
        
        dataTask?.resume()
    }

    
    func cancelLoadingImage() {
        dataTask?.cancel()
        dataTask = nil
    }
}
