//
//  MainVelosharingCategoriesCell.swift
//  client
//
//  Created by Ualikhan Sabden on 21.09.2024.
//

import UIKit
import SnapKit

class MainVelosharingCategoriesCell: UICollectionViewCell {
    private weak var containerView: UIView!
    private weak var horizontalCollectionView: UICollectionView!
    private var catalogs: [VelosharingCatalogs] = []
    private var actualCatalogs: [VelosharingCatalogs] = []
    private var selectedID = 0
    var didSelectedItemHandler: ((VelosharingCatalogs) -> ())?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUIForView()
    }
    
    func configure(catalogs: [VelosharingCatalogs], selectedID: Int? = 0) {
        self.selectedID = selectedID!
        let catalog = VelosharingCatalogs(id: 0, name: setLocale(name: "ALL"))
        self.actualCatalogs = [catalog] + catalogs
        setupInfiniteScrollData()
        DispatchQueue.main.async {
            self.horizontalCollectionView.reloadData()
            // Скроллим на первый элемент в центре
            let middleIndexPath = IndexPath(item: self.actualCatalogs.count * 2, section: 0)
            self.horizontalCollectionView.scrollToItem(at: middleIndexPath, at: .left, animated: false)
        }
    }
    
    private func setupInfiniteScrollData() {
        self.catalogs += actualCatalogs + actualCatalogs + actualCatalogs
        DispatchQueue.main.async {
            self.horizontalCollectionView.reloadData()
        }
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
}

extension MainVelosharingCategoriesCell: UICollectionViewDelegate, UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "VelosharingCategoryCell", for: indexPath) as! VelosharingCategoryCell
        let actualIndex = indexPath.item % actualCatalogs.count // Рассчитываем индекс для текущего элемента
        cell.configure(velosharingCatalog: actualCatalogs[actualIndex], selectedID: selectedID)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return catalogs.count
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let actualIndex = indexPath.item % actualCatalogs.count // Рассчитываем индекс
        didSelectedItemHandler?(actualCatalogs[actualIndex])
    }
    
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let middlePosition = horizontalCollectionView.contentSize.width / 4
        let currentOffset = horizontalCollectionView.contentOffset.x
        let contentWidth = horizontalCollectionView.contentSize.width
        
        // Если пролистали слишком далеко вправо
        if currentOffset > middlePosition + contentWidth / 3 {
            let newOffset = CGPoint(x: currentOffset - contentWidth / 3, y: 0)
            setupInfiniteScrollData()
        }
        // Если пролистали слишком далеко влево
        else if currentOffset < middlePosition - contentWidth / 3 {
            let newOffset = CGPoint(x: currentOffset + contentWidth / 3, y: 0)
            setupInfiniteScrollData()
        }
    }
    
}

//UI
extension MainVelosharingCategoriesCell {
    
    private func setupUIForView() {
        contentView.backgroundColor = .appColorWhite
        makeContainerView()
        makeHorizontalCollectionView()
    }
    
    private func makeContainerView() {
        let containerView = UIView()
        
        contentView.addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(8)
            make.leading.trailing.equalToSuperview()
        }
        
        self.containerView = containerView
    }
    
    private func makeHorizontalCollectionView() {
        let horizontalCollectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        
        if let flowLayout = horizontalCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            flowLayout.scrollDirection = .horizontal
            flowLayout.sectionInset = .init(top: 0, left: 20, bottom: 0, right: 20)
            flowLayout.minimumLineSpacing = 12
            flowLayout.minimumInteritemSpacing = 12
            flowLayout.estimatedItemSize = .init(width: 70, height: 33)
        }
        horizontalCollectionView.isPagingEnabled = false
        horizontalCollectionView.backgroundColor = .appColorWhite
        horizontalCollectionView.delegate = self
        horizontalCollectionView.dataSource = self
        horizontalCollectionView.showsHorizontalScrollIndicator = false
        
        horizontalCollectionView.register(VelosharingCategoryCell.self, forCellWithReuseIdentifier: "VelosharingCategoryCell")
        
        containerView.addSubview(horizontalCollectionView)
        horizontalCollectionView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        
        self.horizontalCollectionView = horizontalCollectionView
    }
    
}


class VelosharingCategoryCell: UICollectionViewCell {
    private weak var containerView: UIView!
    private weak var categoryNameLabel: UILabel!
    
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUIForView()
    }
    
    func configure(velosharingCatalog: VelosharingCatalogs, selectedID: Int) {
        categoryNameLabel.text = velosharingCatalog.name
        containerView.backgroundColor = selectedID == velosharingCatalog.id ? .appColorPurple : .clear
        categoryNameLabel.textColor = selectedID == velosharingCatalog.id ? UIColor.white : UIColor.appColorTextDark
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
}

//UI
extension VelosharingCategoryCell {
    private func setupUIForView() {
        makeContainerView()
        makeCategoryNameLabel()
    }
    
    private func makeContainerView() {
        let containerView = UIView()
        containerView.backgroundColor = .clear
        containerView.clipsToBounds = true
        containerView.layer.cornerRadius = 12
        containerView.layer.borderWidth = 0.6
        containerView.layer.borderColor = UIColor.appColorPurple.cgColor
        
        contentView.addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // Ensuring pixel alignment for better rendering
        containerView.layer.shouldRasterize = true
        containerView.layer.rasterizationScale = UIScreen.main.scale
        
        self.containerView = containerView
    }
    
    private func makeCategoryNameLabel() {
        let categoryNameLabel = UILabel()
        categoryNameLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        categoryNameLabel.textColor = UIColor.appColorTextDark
//        categoryNameLabel.text = setLocale(name: "RECEPTION_TIME")
        categoryNameLabel.textAlignment = .center
        
        containerView.addSubview(categoryNameLabel)
        categoryNameLabel.snp.makeConstraints {
            $0.top.bottom.equalToSuperview().inset(8)
            $0.leading.trailing.equalToSuperview().inset(20)
        }
        
        self.categoryNameLabel = categoryNameLabel
    }
}
