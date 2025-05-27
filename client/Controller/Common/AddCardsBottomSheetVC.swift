//
//  AddCardsBottomSheetVC.swift
//  client
//
//  Created by Ualikhan Sabden on 06.09.2024.
//

import UIKit
import SnapKit
import PanModal


class AddCardsBottomSheetVC: UIViewController {
    var addNewProduct: ((Recommendation) -> ())?
    var noThanks: (() -> ())?
    var panScrollable: UIScrollView?
    var height: CGFloat = 200
    
    private weak var collectionView: UICollectionView!
    
    var cardsData: [CardsData] = []

    init(_ cardsData: [CardsData]) {
        super.init(nibName: nil, bundle: nil)
        self.cardsData = cardsData
        
        height = (cardsData.count > 2) ? 500 : 200
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .appColorWhite
        makeCollectionView()
    }
    
    private func showAddCardWebVC(_ cardData: CardsData) {
        let vc = WebPaymentSavedCardsViewController(paymentUrl: cardData.payment_url, paymentSuccessUrl: cardData.payment_success, paymentFailureUrl: cardData.payment_failure)
        vc.endPairCard = { [weak self] isSuccess in
            guard let self = self else { return }
//            let profile = Profile()
            if isSuccess {
                self.dismiss(animated: true)

//                profile.postProfileCardAddedSuccessFromServer(activity: self, params: "") { [weak self] res in
//                    guard let self = self else { return }
//                    self.dismiss(animated: true)
//                } error: { [weak self] err in guard let self = self else { return }
//                    DispatchQueue.main.async { [weak self] in guard let self = self else { return }
//                        self.showErrorAlert(error: err)
//                        self.dismiss(animated: true)
//                    }
//                }

            } else {
                
                    self.dismiss(animated: true)
//                profile.postProfileCardAddedFailedFromServer(activity: self, params: "") { [weak self] res in
//                    guard let self = self else { return }
//                    self.dismiss(animated: true)
//                } error: { [weak self] err in guard let self = self else { return }
//                    DispatchQueue.main.async { [weak self] in guard let self = self else { return }
//                        self.showErrorAlert(error: err)
//                        self.dismiss(animated: true)
//                    }
//                }

            }
        }
        self.present(vc, animated: true)
    }
    
}

extension AddCardsBottomSheetVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return cardsData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "AddCardsBottomSheetCell", for: indexPath) as! AddCardsBottomSheetCell
        cell.configure(cardsData[indexPath.item])
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let cardData = cardsData[indexPath.item]
        showAddCardWebVC(cardData)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return .init(width: collectionView.frame.width - 40, height: 56)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        return .init(width: collectionView.frame.width - 40, height: 56.0)
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        if kind == UICollectionView.elementKindSectionHeader {
            let headerView = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "AddCardsBottomSheetHeaderCell", for: indexPath) as! AddCardsBottomSheetHeaderCell
            return headerView
        }
        
        return UICollectionReusableView()
    }
}

//UI
extension AddCardsBottomSheetVC {
    private func makeCollectionView() {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        
        collectionView.backgroundColor = .appColorWhite
        collectionView.register(AddCardsBottomSheetHeaderCell.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "AddCardsBottomSheetHeaderCell")
        collectionView.register(AddCardsBottomSheetCell.self, forCellWithReuseIdentifier: "AddCardsBottomSheetCell")
        
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.contentInset = .init(top: 0, left: 20, bottom: 20, right: 20)
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        
        
        self.collectionView = collectionView
        
        
    }
}

class AddCardsBottomSheetHeaderCell: UICollectionReusableView {
    
    weak var titleLabel: UILabel!
    private weak var separatorLine: UIView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        makeTitleLabel()
        makeSeparatorLine()
    }
    
    func makeTitleLabel() {
        let titleLabel = UILabel()
        titleLabel.font = UIFont.init(name: "Rubik-Medium", size: 20)
        titleLabel.textColor = UIColor.appColorTextDark
        titleLabel.text = setLocale(name: "PAYMENT_METHOD")
        titleLabel.textAlignment = .left
        
        addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(16)
            make.leading.trailing.equalToSuperview()
        }
        
        self.titleLabel = titleLabel
        
    }
    
    private func makeSeparatorLine() {
        let separatorLine = UIView()
        separatorLine.backgroundColor = .appColorLightGrey
        
        addSubview(separatorLine)
        separatorLine.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(0.5)
        }
        
        self.separatorLine = separatorLine
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}


class AddCardsBottomSheetCell: UICollectionViewCell {
//    private var cardsData: CardsData?
    
    private weak var nameLabel: UILabel!
    private weak var rightSelectedImageView: UIImageView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        makeUI()
    }
    
    func configure(_ cardsData: CardsData) {
//        self.cardsData = cardsData
        nameLabel.text = cardsData.name
    }
    
    func configure(_ paymentMethod: VelosharingHistoryDetail.VelosharingPaymentData.PaymentMethod) {
        nameLabel.text = paymentMethod.name
        rightSelectedImageView.isHidden = !paymentMethod.selected
    }
    
    func configure(_ paymentProvider: VelosharingHistoryDetail.VelosharingPaymentData.PaymentProvider) {
        nameLabel.text = paymentProvider.name
        rightSelectedImageView.isHidden = !paymentProvider.selected
    }
    
    func configure(_ data: [String: Any], selected: Int?) {
        if let key = data["key"] as? Int, let value = data["value"] as? String {
            nameLabel.text = value
            rightSelectedImageView.isHidden = !((selected ?? 0) == key)
            nameLabel.textColor = ((selected ?? 0) == key) ? .appColorPurple : .appColorBlack
        }
    }
    
    func makeUI() {
        makeNameLabel()
        makeRightSelectedImageView()
    }
    
    func makeNameLabel() {
        let nameLabel = UILabel()
        nameLabel.font = UIFont.init(name: "Rubik-Regular", size: 16)
        nameLabel.textColor = UIColor.appColorTextDark
        nameLabel.textAlignment = .left
        nameLabel.numberOfLines = 1
        
        addSubview(nameLabel)
        nameLabel.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(16)
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview().offset(-50)
        }
        
        self.nameLabel = nameLabel
    }
    
    func makeRightSelectedImageView() {
        let rightSelectedImageView = UIImageView()
        rightSelectedImageView.contentMode = .scaleAspectFit
        rightSelectedImageView.backgroundColor = .clear
        rightSelectedImageView.image = UIImage(resource: .mark)
        contentView.addSubview(rightSelectedImageView)
        rightSelectedImageView.snp.makeConstraints {
            $0.right.centerY.equalToSuperview()
            $0.size.equalTo(24)
        }
        rightSelectedImageView.isHidden = true
        self.rightSelectedImageView = rightSelectedImageView
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}


extension AddCardsBottomSheetVC: PanModalPresentable {
    
    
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
