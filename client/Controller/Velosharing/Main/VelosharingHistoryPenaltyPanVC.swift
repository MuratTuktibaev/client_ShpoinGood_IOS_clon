//
//  VelosharingHistoryPenaltyPanVC.swift
//  client
//
//  Created by Ualikhan Sabden on 11.10.2024.
//

import UIKit
import SnapKit
import PanModal

enum PenaltyPanType {
    case method
    case provider
    case card
}

class VelosharingHistoryPenaltyPanVC: UIViewController {
    var didSelectCell: ((VelosharingHistoryDetail.VelosharingPaymentData.PaymentMethod?, VelosharingHistoryDetail.VelosharingPaymentData.PaymentProvider?, VelosharingHistoryDetail.VelosharingPaymentData.PaymentCard?) -> ())?
    
    var currentPanType: PenaltyPanType = PenaltyPanType.method
    
    private weak var collectionView: UICollectionView!
    
    var detailInfo: VelosharingHistoryDetail!
    
    var panScrollable: UIScrollView?
    
    var height: CGFloat = 250
    
    init(_ detailInfo: VelosharingHistoryDetail, type: PenaltyPanType) {
        self.detailInfo = detailInfo
        self.currentPanType = type
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUIForView()
        DispatchQueue.main.async {
            self.collectionView.reloadData()
        }
    }
    
}

extension VelosharingHistoryPenaltyPanVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        switch currentPanType {
        case .method:
            return detailInfo.payment.method.count
        case .provider:
            return detailInfo.payment.provider.count
        case .card:
            return detailInfo.payment.cards.count
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        switch currentPanType {
        case .method:
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "AddCardsBottomSheetCell", for: indexPath) as! AddCardsBottomSheetCell
            cell.configure(detailInfo.payment.method[indexPath.item])
            return cell
        case .provider:
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "AddCardsBottomSheetCell", for: indexPath) as! AddCardsBottomSheetCell
            cell.configure(detailInfo.payment.provider[indexPath.item])
            return cell
        case .card:
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ProfileSavingCardsCell", for: indexPath) as! ProfileSavingCardsCell
            cell.configure(detailInfo.payment.cards[indexPath.item])
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        switch currentPanType {
        case .method:
            didSelectCell?(detailInfo.payment.method[indexPath.item], nil, nil)
        case .provider:
            didSelectCell?(nil, detailInfo.payment.provider[indexPath.item], nil)
        case .card:
            didSelectCell?(nil, nil, detailInfo.payment.cards[indexPath.item])
        }
        self.dismiss(animated: true)
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        switch currentPanType {
        case .card:
            return .init(width: collectionView.frame.width - 40, height: 65)
        default:
            return .init(width: collectionView.frame.width - 40, height: 56)
        }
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
            
            switch currentPanType {
            case .method:
                headerView.titleLabel.text = setLocale(name: "SELECT_PAYMENT_METHOD")
            case .provider:
                headerView.titleLabel.text = setLocale(name: "SELECT_PAYMENT_METHOD")
            case .card:
                headerView.titleLabel.text = setLocale(name: "SELECT_CARD")
            }
            
            return headerView
        }
        
        return UICollectionReusableView()
    }
}

//UI
extension VelosharingHistoryPenaltyPanVC {
    private func setupUIForView() {
        view.backgroundColor = .appColorWhite
        makeCollectionView()
    }
    
    private func makeCollectionView() {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        
        collectionView.backgroundColor = .appColorWhite
        collectionView.register(AddCardsBottomSheetHeaderCell.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "AddCardsBottomSheetHeaderCell")
        collectionView.register(AddCardsBottomSheetCell.self, forCellWithReuseIdentifier: "AddCardsBottomSheetCell")
        collectionView.register(ProfileSavingCardsCell.self, forCellWithReuseIdentifier: "ProfileSavingCardsCell")
        
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.isScrollEnabled = true
        
        collectionView.contentInset = .init(top: 20, left: 20, bottom: 20, right: 20)
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.height.equalTo(340)
        }
        
        self.collectionView = collectionView
    }
    
}



extension VelosharingHistoryPenaltyPanVC: PanModalPresentable {
    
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
