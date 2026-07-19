//
//  MainVelosharingItemsCell.swift
//  client
//
//  Created by Ualikhan Sabden on 21.09.2024.
//

import UIKit
import SnapKit

class MainVelosharingItemsCell: UICollectionViewCell {
    private weak var containerView: UIView!
    private weak var itemsCollectionView: UICollectionView!
    private var products: [VelosharingProduct] = [VelosharingProduct]()
    
    var didSelectedItem: ((VelosharingProduct) -> ())?
    var catalogName: String = ""
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        catalogName = setLocale(name: "ALL")
        setupUIForView()
    }
    
    func configure(products: [VelosharingProduct], catalogName: String) {
        self.products = products
        self.catalogName = catalogName
        
        DispatchQueue.main.async {
            self.itemsCollectionView.reloadData()
        }
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
}

extension MainVelosharingItemsCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "VelosharingItemCell", for: indexPath) as! VelosharingItemCell
        cell.configure(velosharingProduct: products[indexPath.item])
        cell.didButtonPressed = { [weak self] in
            guard let self = self else { return }
            self.didSelectedItem?(self.products[indexPath.item])
        }
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if products.count >= indexPath.item {
            didSelectedItem?(products[indexPath.item])
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return products.count
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (collectionView.frame.width - 40 - 16) / 2
        return .init(width: width, height: 271)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 16
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 16
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        return .init(width: collectionView.frame.width, height: 72.0)
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        if kind == UICollectionView.elementKindSectionHeader {
            let headerView = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "RecommendationHeaderCell", for: indexPath) as! RecommendationHeaderCell
            
            headerView.setTitle(text: catalogName)
            
            return headerView
        }
        return UICollectionReusableView()
    }
}

//UI
extension MainVelosharingItemsCell {
    
    private func setupUIForView() {
        contentView.backgroundColor = .appColorWhite
        makeContainerView()
        makeItemsCollectionView()
    }
    
    private func makeContainerView() {
        let containerView = UIView()
        
        contentView.addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.leading.trailing.equalToSuperview()
        }
        
        self.containerView = containerView
    }
    
    private func makeItemsCollectionView() {
        let itemsCollectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        
        itemsCollectionView.backgroundColor = .appColorWhite
        
        itemsCollectionView.delegate = self
        itemsCollectionView.dataSource = self
        itemsCollectionView.isScrollEnabled = false
        
        
        itemsCollectionView.contentInset = .init(top: 0, left: 20, bottom: 0, right: 20)
        itemsCollectionView.register(RecommendationHeaderCell.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "RecommendationHeaderCell")
        itemsCollectionView.register(VelosharingItemCell.self, forCellWithReuseIdentifier: "VelosharingItemCell")
        
        containerView.addSubview(itemsCollectionView)
        itemsCollectionView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        
        self.itemsCollectionView = itemsCollectionView
        
    }
    
}


class VelosharingItemCell: UICollectionViewCell {
    private weak var itemImageView: UIImageView!
    private weak var priceLabel: UILabel!
    private weak var nameLabel: UILabel!
    private weak var addButton: UIButton!
    private weak var eBikeView: UIView!
    
    var didButtonPressed: (() -> ())?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUIForView()
        
        addButton.addAction { [weak self] in
            self?.didButtonPressed?()
        }
    }
    
    func configure(velosharingProduct: VelosharingProduct) {
        priceLabel.text = velosharingProduct.price
        let tagText = velosharingProduct.tag?.name ?? ""
        
        nameLabel.text = tagText.isEmpty ? velosharingProduct.name : "\(velosharingProduct.name)\n\(tagText)"
        
        eBikeView.isHidden = (tagText == "")
        
        DispatchQueue.main.async {
            let imageUrl = velosharingProduct.images_small.first ?? velosharingProduct.images.first ?? ""
            self.itemImageView.downloaded(from: imageUrl, contentMode: .scaleAspectFit, no_photo: "no_photo_offer.png")
        }
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
}

//UI
extension VelosharingItemCell {
    private func setupUIForView() {
        contentView.layer.cornerRadius = 12
        contentView.layer.borderColor = UIColor.lightGray.cgColor
        contentView.layer.borderWidth = 0.5
        contentView.clipsToBounds = true
        contentView.layer.masksToBounds = true
        
        makeItemImageView()
        makeEBikeView()
        makePriceLabel()
        makeNameLabel()
        makeAddButton()
    }
    
    private func makeItemImageView() {
        let itemImageView = UIImageView()
        itemImageView.backgroundColor = .clear
        itemImageView.contentMode = .scaleAspectFill
        itemImageView.layer.cornerRadius = 12
        itemImageView.clipsToBounds = true
        itemImageView.layer.masksToBounds = true
        
        contentView.addSubview(itemImageView)
        itemImageView.snp.makeConstraints {
            $0.top.centerX.equalToSuperview()
            $0.width.equalTo(contentView.bounds.width)
            $0.height.lessThanOrEqualTo(contentView.bounds.width)
        }
        
        self.itemImageView = itemImageView
    }
    
    private func makeEBikeView() {
        let eBikeView = UIView()
        eBikeView.backgroundColor = .appColorOrange
        eBikeView.layer.cornerRadius = 12
        
        contentView.addSubview(eBikeView)
        eBikeView.snp.makeConstraints {
            $0.top.equalTo(itemImageView.snp.top).offset(5)
            $0.trailing.equalTo(itemImageView.snp.trailing).offset(-5)
        }
        
        let boltImageView = UIImageView()
        boltImageView.image = .boltMiniIcon
        eBikeView.addSubview(boltImageView)
        boltImageView.snp.makeConstraints {
            $0.top.bottom.equalToSuperview().inset(4)
            $0.leading.equalToSuperview().inset(8)
            $0.size.equalTo(16)
        }
        
        let eBikeLabel = UILabel()
        eBikeLabel.text = setLocale(name: "ELECTRICAL")
        eBikeLabel.textAlignment = .center
        eBikeLabel.font = UIFont.init(name: "Rubik-Regular", size: 12)
        eBikeLabel.textColor = .appColorWhite
        eBikeView.addSubview(eBikeLabel)
        eBikeLabel.snp.makeConstraints {
            $0.centerY.equalToSuperview()
            $0.leading.equalTo(boltImageView.snp.trailing).offset(3)
            $0.trailing.equalToSuperview().inset(8)
        }
        
        self.eBikeView = eBikeView
    }
    
    private func makePriceLabel() {
        let priceLabel = UILabel()
        priceLabel.font = UIFont.init(name: "Rubik-Medium", size: 14)
        priceLabel.textColor = UIColor.appColorTextDark
        priceLabel.textAlignment = .left
        
        addSubview(priceLabel)
        priceLabel.snp.makeConstraints { make in
            make.top.equalTo(itemImageView.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview()
        }
        
        self.priceLabel = priceLabel
    }
    
    private func makeNameLabel() {
        let nameLabel = UILabel()
        nameLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        nameLabel.textColor = UIColor.appColorTextDark
        nameLabel.textAlignment = .left
        nameLabel.numberOfLines = 2
        
        addSubview(nameLabel)
        nameLabel.snp.makeConstraints { make in
            make.top.equalTo(priceLabel.snp.bottom).offset(2)
            make.leading.trailing.equalToSuperview()
        }
        
        self.nameLabel = nameLabel
    }
    
    private func makeAddButton() {
        let addButton = UIButton()
        addButton.setTitleColor(UIColor.appColorWhite, for: .normal)
        addButton.setTitle(setLocale(name: "TO_A_RENT"), for: .normal)
        addButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 14)
        addButton.backgroundColor = .appColorPurple
        addButton.clipsToBounds = true
        addButton.layer.cornerRadius = 12
        
        addSubview(addButton)
        addButton.snp.makeConstraints {
            $0.top.equalTo(nameLabel.snp.bottom).offset(8)
            $0.leading.trailing.bottom.equalToSuperview()
            $0.height.equalTo(30)
        }
        
        self.addButton = addButton
    }
}
