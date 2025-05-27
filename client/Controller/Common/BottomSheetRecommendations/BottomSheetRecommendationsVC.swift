//
//  BottomSheetRecommendationsVC.swift
//  client
//
//  Created by Ualikhan Sabden on 04.06.2024.
//

import UIKit
import SnapKit
import PanModal

struct Recommendation {
    var id: Int
    var price: Double
    var image: String
    var quantity: Int
    var unit: String
    var name: String
    var description: String
    var descriptionHTML: String
    var variantsType: String
    var hasVariants: Bool
    var showQuantity: Bool
    var propertyIds: [Any]
    var properties: [String]
    var shareLink: String
    
    
    init(dictionary: [String: Any]) {
        id = dictionary["id"] as? Int ?? 0
        price = dictionary["price"] as? Double ?? 0.0
        image = dictionary["image"] as? String ?? ""
        quantity = dictionary["quantity"] as? Int ?? 0
        unit = dictionary["unit"] as? String ?? ""
        name = dictionary["name"] as? String ?? ""
        description = dictionary["description"] as? String ?? ""
        descriptionHTML = dictionary["description_html"] as? String ?? ""
        variantsType = dictionary["variants_type"] as? String ?? ""
        hasVariants = dictionary["has_variants"] as? Bool ?? false
        showQuantity = dictionary["show_quantity"] as? Bool ?? false
        propertyIds = dictionary["property_ids"] as? [Any] ?? []
        properties = dictionary["properties"] as? [String] ?? []
        shareLink = dictionary["share_link"] as? String ?? ""
    }
    
    func toDictionary() -> [String: Any] {
        return [
            "id": id,
            "price": price,
            "image": image,
            "quantity": quantity,
            "unit": unit,
            "name": name,
            "description": description,
            "description_html": descriptionHTML,
            "variants_type": variantsType,
            "has_variants": hasVariants,
            "show_quantity": showQuantity,
            "property_ids": propertyIds,
            "properties": properties,
            "share_link": shareLink
        ]
    }
    
}

class BottomSheetRecommendationsVC: UIViewController {
    var addNewProduct: ((Recommendation) -> ())?
    var noThanks: (() -> ())?
    var panScrollable: UIScrollView?
    var height: CGFloat = 700
    
    private weak var collectionView: UICollectionView!
    
    var recommendations: [Recommendation] = []

    init(_ recommendations: [[String: Any]]) {
        super.init(nibName: nil, bundle: nil)
        self.recommendations = recommendations.compactMap { Recommendation(dictionary: $0) }
        
        height = (recommendations.count > 2) ? 700 : 500
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .appColorWhite
        makeCollectionView()
    }
    
}

extension BottomSheetRecommendationsVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return recommendations.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "RecommendationCell", for: indexPath) as! RecommendationCell
        cell.configure(recommendations[indexPath.item])
        cell.addAction = { [weak self] product in
            
            self?.addNewProduct?(product)
            
            self?.dismiss(animated: true)
        }
        return cell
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

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForFooterInSection section: Int) -> CGSize {
        return .init(width: collectionView.frame.width, height: 88.0)
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        if kind == UICollectionView.elementKindSectionHeader {
            let headerView = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "RecommendationHeaderCell", for: indexPath) as! RecommendationHeaderCell
            return headerView
        } else {
            let footerView = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "RecommendationFooterCell", for: indexPath) as! RecommendationFooterCell
            footerView.closeAction = { [weak self] in
                self?.noThanks?()
                self?.dismiss(animated: true)
            }
            return footerView
        }
    }
}

//UI
extension BottomSheetRecommendationsVC {
    private func makeCollectionView() {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        
        collectionView.backgroundColor = .appColorWhite
        collectionView.register(RecommendationHeaderCell.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "RecommendationHeaderCell")
        collectionView.register(RecommendationCell.self, forCellWithReuseIdentifier: "RecommendationCell")
        collectionView.register(RecommendationFooterCell.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: "RecommendationFooterCell")
        
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.contentInset = .init(top: 0, left: 20, bottom: 90, right: 20)
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        
        
        self.collectionView = collectionView
        
        
    }
}

class RecommendationHeaderCell: UICollectionReusableView {
    
    private weak var titleLabel: UILabel!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        makeTitleLabel()
    }
    
    func makeTitleLabel() {
        let titleLabel = UILabel()
        titleLabel.font = UIFont.init(name: "Rubik-Medium", size: 20)
        titleLabel.textColor = UIColor.appColorTextDark
        titleLabel.text = setLocale(name: "RECOMMENDED")
        titleLabel.textAlignment = .left
        
        addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(16)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview().offset(-32)
        }
        
        self.titleLabel = titleLabel
    }
    
    func setTitle(text: String) {
        titleLabel.text = text
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

class RecommendationCell: UICollectionViewCell {
    
    var offer: Recommendation = Recommendation(dictionary: [:])
    var addAction: ((Recommendation) -> ())?
    
    private weak var itemImageView: DownloadableImageView!
    private weak var priceLabel: UILabel!
    private weak var nameLabel: UILabel!
    private weak var unitLabel: UILabel!
    private weak var addButton: UIButton!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        makeUI()
        
        addButton.addTarget(self, action: #selector(handleAddPressed), for: .touchUpInside)
    }
    
    func configure(_ offer: Recommendation, isBasket: Bool? = false) {
        self.offer = offer
        
        itemImageView.downloaded(from: offer.image, no_photo: "no_photo_offer.png")
        // Цена
        let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
        //priceLabel.text = String(format: "%g", offer.price) + " " + symbol Мурат поменял формат
        priceLabel.text = String(format: "%.0f", offer.price) + " " + symbol
        
        // Наименование
        nameLabel.text = offer.name
        
        // Вес/Объем
        if offer.showQuantity {
            if offer.unit == "" {
                self.unitLabel.text = ""
            } else {
                let unit = offer.unit
                self.unitLabel.text = String(format: "%g", offer.quantity) + " " + unit
            }
        } else {
            self.unitLabel.text = ""
        }
        
        if isBasket! {
            priceLabel.snp.updateConstraints {
                $0.leading.trailing.equalToSuperview().inset(8)
            }
            nameLabel.snp.updateConstraints {
                $0.leading.trailing.equalToSuperview().inset(8)
            }
            unitLabel.snp.updateConstraints {
                $0.leading.trailing.equalToSuperview().inset(8)
            }
            
            addButton.snp.updateConstraints {
                $0.leading.trailing.equalToSuperview().inset(8)
                $0.bottom.equalToSuperview().inset(12)
            }
            
        }
        
    }
    
    @objc func handleAddPressed() {
        addAction?(offer)
    }
    
    func makeUI() {
        contentView.layer.cornerRadius = 12
        contentView.layer.borderColor = UIColor.lightGray.cgColor
        contentView.layer.borderWidth = 0.5
        contentView.clipsToBounds = true
        contentView.layer.masksToBounds = true
        
        makeItemImageView()
        makePriceLabel()
        makeNameLabel()
        makeUnitLabel()
        makeAddButton()
    }
    
    func makeItemImageView() {
        let itemImageView = DownloadableImageView()
        itemImageView.contentMode = .scaleAspectFill
        itemImageView.layer.cornerRadius = 12
        itemImageView.clipsToBounds = true
        itemImageView.layer.masksToBounds = true
        
        contentView.addSubview(itemImageView)
        itemImageView.snp.makeConstraints {
            $0.top.centerX.equalToSuperview()
            $0.size.equalTo(contentView.bounds.width)
        }
        
        self.itemImageView = itemImageView
    }
    
    func makePriceLabel() {
        let priceLabel = UILabel()
        priceLabel.font = UIFont.init(name: "Rubik-Medium", size: 14)
        priceLabel.textColor = UIColor.appColorTextDark
//        priceLabel.text = setLocale(name: "RECEPTION_TIME") //setLocale()
        priceLabel.textAlignment = .left
        
        addSubview(priceLabel)
        priceLabel.snp.makeConstraints { make in
            make.top.equalTo(itemImageView.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview()
        }
        
        self.priceLabel = priceLabel
    }
    
    func makeNameLabel() {
        let nameLabel = UILabel()
        nameLabel.font = UIFont.init(name: "Rubik-Regular", size: 12)
        nameLabel.textColor = UIColor.appColorTextDark
//        nameLabel.text = setLocale(name: "ADDITIONALLY") //setLocale()
        nameLabel.textAlignment = .left
        nameLabel.numberOfLines = 2
        
        addSubview(nameLabel)
        nameLabel.snp.makeConstraints { make in
            make.top.equalTo(priceLabel.snp.bottom).offset(2)
            make.leading.trailing.equalToSuperview()
        }
        
        self.nameLabel = nameLabel
    }
    
    func makeUnitLabel() {
        let unitLabel = UILabel()
        unitLabel.font = UIFont.init(name: "Rubik-Medium", size: 12)
        unitLabel.textColor = UIColor.appColorTextMiddle
//        unitLabel.text = setLocale(name: "ENTRANCE") //setLocale()
        unitLabel.textAlignment = .left
        
        addSubview(unitLabel)
        unitLabel.snp.makeConstraints { make in
            make.top.equalTo(nameLabel.snp.bottom).offset(4)
            make.leading.trailing.equalToSuperview()
        }
        
        self.unitLabel = unitLabel
    }
    
    func makeAddButton() {
        let addButton = UIButton()
        addButton.setTitleColor(UIColor.appColorWhite, for: .normal)
        addButton.setTitle(setLocale(name: "INTO_BASKET"), for: .normal)
        addButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 14)
        addButton.backgroundColor = .appColorPurple
        addButton.clipsToBounds = true
        addButton.layer.cornerRadius = 12
        
        addSubview(addButton)
        addButton.snp.makeConstraints {
            $0.top.equalTo(unitLabel.snp.bottom).offset(8)
            $0.leading.trailing.bottom.equalToSuperview()
            $0.height.equalTo(30)
        }
        
        self.addButton = addButton
        
    }
    
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

class RecommendationFooterCell: UICollectionReusableView {
    
    private weak var closeButton: UIButton!
    var closeAction: (() ->())?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        makeCloseButton()
        closeButton.addTarget(self, action: #selector(handleClosePressed), for: .touchUpInside)
    }
    
    @objc func handleClosePressed() {
        closeAction?()
    }
    
    func makeCloseButton() {
        let closeButton = UIButton()
        closeButton.setTitleColor(UIColor.appColorTextMiddle, for: .normal)
        closeButton.setTitle(setLocale(name: "NO_THANKS"), for: .normal)
        closeButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 16)
        closeButton.backgroundColor = .appColorWhite
        closeButton.clipsToBounds = true
        closeButton.layer.cornerRadius = 12
        closeButton.layer.borderColor = UIColor.appColorPurple.cgColor
        closeButton.layer.borderWidth = 0.5
        
        addSubview(closeButton)
        closeButton.snp.makeConstraints {
            $0.top.equalToSuperview().offset(16)
            $0.leading.trailing.equalToSuperview()
            $0.bottom.equalToSuperview().offset(-29)
            $0.height.equalTo(51)
        }
        
        self.closeButton = closeButton
        
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}


extension BottomSheetRecommendationsVC: PanModalPresentable {
    
    
    var allowsDragToDismiss: Bool {
        return true
    }
    
    var cornerRadius: CGFloat {
        return 12
    }
    
    var longFormHeight: PanModalHeight {
        return shortFormHeight
    }
    
    var shortFormHeight: PanModalHeight {
        return .contentHeight(height)
    }
    
    var anchorModalToLongForm: Bool {
        return false
    }
    
    var showDragIndicator: Bool {
        return true
    }
    
    var isHapticFeedbackEnabled: Bool {
        return true
    }
    
    func update(size: CGFloat) {
        self.height = size
        panModalSetNeedsLayoutUpdate()
        panModalTransition(to: .longForm)
    }
    
}
