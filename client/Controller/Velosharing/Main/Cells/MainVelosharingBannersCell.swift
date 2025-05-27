//
//  MainVelosharingBannersCell.swift
//  client
//
//  Created by Ualikhan Sabden on 21.09.2024.
//

import UIKit
import SnapKit

class MainVelosharingBannersCell: UICollectionViewCell {
    
    private weak var containerView: UIView!
    private weak var horizontalCollectionView: UICollectionView!
    
    private var bannersItems: [VelosharingBanner] = [VelosharingBanner]()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUIForView()
    }
    
    func configure(bannersItems: [VelosharingBanner]) {
        self.bannersItems = bannersItems
        
        DispatchQueue.main.async {
            self.horizontalCollectionView.reloadData()
        }
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
}

extension MainVelosharingBannersCell: UICollectionViewDelegate, UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "VelosharingBannerCell", for: indexPath) as! VelosharingBannerCell
        cell.configure(velosharingBanner: bannersItems[indexPath.item])
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return bannersItems.count
    }
    
}

//UI
extension MainVelosharingBannersCell {
    
    private func setupUIForView() {
        contentView.backgroundColor = .appColorWhite
        makeContainerView()
        makeHorizontalCollectionView()
    }
    
    private func makeContainerView() {
        let containerView = UIView()
        
        contentView.addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(16)
            make.leading.trailing.equalToSuperview()
        }
        
        self.containerView = containerView
    }
    
    private func makeHorizontalCollectionView() {
        let horizontalCollectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        
        if let flowLayout = horizontalCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            flowLayout.scrollDirection = .horizontal
            flowLayout.sectionInset = .init(top: 0, left: 20, bottom: 0, right: 20)
            flowLayout.minimumLineSpacing = 10
            flowLayout.minimumInteritemSpacing = 10
            flowLayout.itemSize = .init(width: 280, height: 140)
        }
        
        horizontalCollectionView.backgroundColor = .appColorWhite
        horizontalCollectionView.delegate = self
        horizontalCollectionView.dataSource = self
        horizontalCollectionView.showsHorizontalScrollIndicator = false
        
        horizontalCollectionView.register(VelosharingBannerCell.self, forCellWithReuseIdentifier: "VelosharingBannerCell")
        
        containerView.addSubview(horizontalCollectionView)
        horizontalCollectionView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        
        self.horizontalCollectionView = horizontalCollectionView
        
    }
    
}


class VelosharingBannerCell: UICollectionViewCell {
    
    private weak var containerView: UIView!
    private weak var bannerImageView: UIImageView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUIForView()
    }
    
    func configure(velosharingBanner: VelosharingBanner) {
        DispatchQueue.main.async {
            self.bannerImageView.downloaded(from: velosharingBanner.image, contentMode: .scaleAspectFill, no_photo: "no_photo_offer.png")
        }
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
}

//UI
extension VelosharingBannerCell {
    
    private func setupUIForView() {
        makeContainerView()
        makeBannerImageView()
    }
    
    private func makeContainerView() {
        let containerView = UIView()
        contentView.addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        self.containerView = containerView
    }
    
    private func makeBannerImageView() {
        let bannerImageView = UIImageView()
        bannerImageView.contentMode = .scaleAspectFill
        bannerImageView.backgroundColor = .clear
        bannerImageView.clipsToBounds = true
        bannerImageView.layer.masksToBounds = true
        bannerImageView.layer.cornerRadius = 12
        
        containerView.addSubview(bannerImageView)
        bannerImageView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        
        self.bannerImageView = bannerImageView
    }
}
