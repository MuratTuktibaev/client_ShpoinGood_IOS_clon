//
//  ImageScrollView.swift
//  client
//
//  Created by Nurlan Baimbetov on 02.05.2022.
//

import UIKit

class ImageScrollView: UIScrollView, UIScrollViewDelegate {

    var imageZoomView: UIImageView!
    
    lazy var zoomingTap: UITapGestureRecognizer = {
        let zoomingTap = UITapGestureRecognizer(target: self, action: #selector(handleZoomingTap))
        zoomingTap.numberOfTapsRequired = 2
        return zoomingTap
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        self.delegate = self
        self.showsVerticalScrollIndicator = false
        self.showsHorizontalScrollIndicator = false
        self.decelerationRate = UIScrollView.DecelerationRate.fast
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        superview?.layoutSubviews()
        
        self.centerImage()
    }
    
    func set(image: UIImage) {
        if imageZoomView != nil {
            imageZoomView.removeFromSuperview()
            imageZoomView = nil
        }
        
        imageZoomView = UIImageView(image: image)
        self.addSubview(imageZoomView)
        
        configurateFor(imageSize: image.size)
    }
    
    func set(link: String, default_image: String) {
        if imageZoomView != nil {
            imageZoomView.removeFromSuperview()
            imageZoomView = nil
        }
        
        download(from: link, default_image: default_image)
    }
    
    func download(from url_str: String, default_image def: String) {
        if url_str == "" {
            self.imageZoomView = UIImageView(image: UIImage(named: def))
            self.addSubview(self.imageZoomView)
            self.configurateFor(imageSize: self.imageZoomView.image!.size)
            self.centerImage()
            return
        }
        let url = URL(string: url_str)!
        URLSession.shared.dataTask(with: url) { data, response, error in
            guard
                let httpURLResponse = response as? HTTPURLResponse, httpURLResponse.statusCode == 200,
                let mimeType = response?.mimeType, mimeType.hasPrefix("image"),
                let data = data, error == nil,
                let image = UIImage(data: data)
            else {
                DispatchQueue.main.async() {
                    self.imageZoomView = UIImageView(image: UIImage(named: def))
                    self.addSubview(self.imageZoomView)
                    self.configurateFor(imageSize: self.imageZoomView.image!.size)
                    self.centerImage()
                }
                return
            }
            DispatchQueue.main.async() {
                self.imageZoomView = UIImageView(image: image)
                self.addSubview(self.imageZoomView)
                self.configurateFor(imageSize: self.imageZoomView.image!.size)
                self.centerImage()
            }
        }.resume()
    }
    
    func configurateFor(imageSize: CGSize) {
        self.contentSize = imageSize
        
        setCurrentMaxAndMinZoomSize()
        self.zoomScale = self.minimumZoomScale
        
        self.imageZoomView.addGestureRecognizer(self.zoomingTap)
        self.imageZoomView.isUserInteractionEnabled = true
    }
    
    func setCurrentMaxAndMinZoomSize() {
        let boundsSize = self.bounds.size
        let imageSize = imageZoomView.bounds.size
        
        let xScale = boundsSize.width / imageSize.width
        let yScale = boundsSize.height / imageSize.height
        let minScale = min(xScale, yScale)
        
        var maxScale: CGFloat = 0.1
        if minScale < 0.1 {
            maxScale = 0.3
        }
        if minScale >= 0.1 && minScale < 0.5 {
            maxScale = 0.7
        }
        if minScale >= 0.5 {
            maxScale = max(5.0, minScale)
        }
        
        self.minimumZoomScale = minScale
        self.maximumZoomScale = maxScale
    }
    
    func centerImage() {
        if imageZoomView == nil {
            return
        }
        
        let boundsSize = self.bounds.size
        var frameToCenter = imageZoomView.frame
        
        if frameToCenter.size.width < boundsSize.width {
            frameToCenter.origin.x = (boundsSize.width - frameToCenter.size.width) / 2
        } else {
            frameToCenter.origin.x = 0
        }
        
        if frameToCenter.size.height < boundsSize.height {
            frameToCenter.origin.y = (boundsSize.height - frameToCenter.size.height) / 2
        } else {
            frameToCenter.origin.y = 0
        }
        
        imageZoomView.frame = frameToCenter
    }
    
    // ***************************
    // Gesture
    // ***************************
    @objc func handleZoomingTap(sender: UITapGestureRecognizer) {
        let location = sender.location(in: sender.view)
        self.zoom(point: location, animated: true)
    }
    
    func zoom(point: CGPoint, animated: Bool) {
        let currentScale = self.zoomScale
        let minScale = self.minimumZoomScale
        let maxScale = self.maximumZoomScale
        
        if (minScale == maxScale && minScale > 1) {
            return
        } else {
            let toScale = maxScale
            let finalScale = (currentScale == minScale) ? toScale : minScale
            let zoomRect = self.zoomRect(scale: finalScale, center: point)
            
            self.zoom(to: zoomRect, animated: true)
        }
    }
    
    func zoomRect(scale: CGFloat, center: CGPoint) -> CGRect {
        var zoomRect = CGRect.zero
        let bounds = self.bounds
        
        zoomRect.size.width = bounds.size.width / scale
        zoomRect.size.height = bounds.size.height / scale
        
        zoomRect.origin.x = center.x - (zoomRect.size.width / 2)
        zoomRect.origin.y = center.y - (zoomRect.size.height / 2)
        
        return zoomRect
    }
    
    // ***************************
    // UIScrollViewDelegate
    // ***************************
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return self.imageZoomView
    }
    
    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        self.centerImage()
    }
}
