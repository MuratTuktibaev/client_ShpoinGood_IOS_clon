//
//  RecommendationsCell.swift
//  client
//
//  Created by Ualikhan Sabden on 04.06.2024.
//

import UIKit
import SnapKit

class RecommendationsCell: UITableViewCell {
    
    var addNewProduct: ((Recommendation) -> ())?
    var recommendations = [Recommendation]()
    
    private weak var titleLabel: UILabel!
    private weak var collectionView: UICollectionView!
    
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .appColorWhite
        makeTitleLabel()
        makeCollectionView()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(_ rec: [[String: Any]]) {
        self.recommendations = rec.compactMap { Recommendation(dictionary: $0) }
        
        DispatchQueue.main.async {
            self.collectionView.reloadData()
        }
        
    }
    
}

extension RecommendationsCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return recommendations.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "RecommendationCell", for: indexPath) as! RecommendationCell
        cell.configure(recommendations[indexPath.item], isBasket: true)
        cell.addAction = { [weak self] product in
            
            self?.addNewProduct?(product)
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return .init(width: 114, height: 233)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
    
}

//UI
extension RecommendationsCell {
    
    func makeTitleLabel() {
        let titleLabel = UILabel()
        titleLabel.font = UIFont.init(name: "Rubik-Medium", size: 20)
        titleLabel.textColor = UIColor.appColorTextDark
        titleLabel.text = setLocale(name: "FORGOT_TO_BUY")
        titleLabel.textAlignment = .left
        
        addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(16)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        self.titleLabel = titleLabel
    }
    
    private func makeCollectionView() {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        
        
        collectionView.backgroundColor = .appColorWhite
        collectionView.register(RecommendationCell.self, forCellWithReuseIdentifier: "RecommendationCell")
        
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.contentInset = .init(top: 0, left: 20, bottom: 16, right: 20)
        
        contentView.addSubview(collectionView)
        collectionView.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(12)
            $0.leading.trailing.bottom.equalToSuperview()
        }
        
        
        self.collectionView = collectionView
        
        
    }
}
