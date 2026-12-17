//
//  VelosharingRentPageVC.swift
//
//
//  Created by Ualikhan Sabden on 12.10.2024.
//

import UIKit
import SnapKit

enum RentDataKeyTypes: String {
    case velosharing
    case store
    case months
    case cost
    case payment
    
    case method
    case provider
    case card
}

class VelosharingRentPageVC: UIViewController {
    
    let ACTIVITY_NAME = "VelosharingRentPageVC"
    var requestParams: [String: Any] = [String: Any]()
    var isRenew: Bool = false
    
    var rentalsData: [RentalData] = [RentalData]()
    
    var methodData: RentalData.PaymentItem?
    var selectedMethodData: RentalData.CardItem?
    var providerData: RentalData.PaymentItem?
    var selectedProviderData: RentalData.CardItem?
    var cardData: RentalData.PaymentItem?
    var selectedCardData: RentalData.CardItem?
    
    var currentMapData: VelosharingMapDetail?
    var storeData: VelosharingHistoryDetail.VelosharingStoreData?
    
    private weak var nBarView: NavBarView!
    
    private weak var scrollView: UIScrollView!
    private weak var contentView: UIView!
    
    private weak var rentButton: UIButton!
    
    private weak var orderItemContainerView: UIView!
    private weak var orderItemImageView: UIImageView!
    private weak var orderItemNameLabel: UILabel!
    private weak var orderItemPriceLabel: UILabel!
    
    private weak var storeContainerView: UIView!
    private weak var storeLabel: UILabel!
    private weak var storeAddressLabel: UILabel!
    private weak var changeLabel: UILabel!
    
    
    private weak var rentalContainerView: UIView!
    private weak var rentalLabel: UILabel!
    private weak var rentalMonthCountView: UIView!
    private weak var rentalMonthMinusImageView: UIImageView!
    private weak var rentalMonthPlusImageView: UIImageView!
    private weak var rentalMonthLabel: UILabel!
    
    
    private var payOverallLabels: (UIView, UILabel, UILabel)!
    
    private weak var penaltyPayMethodTitleLabel: UILabel!
    private var penaltyPayMethodView: (UIView, UILabel)!
    private var penaltyPayProviderView: (UIView, UILabel)!
    private var penaltyPayCardView: (UIView, UILabel)!
    
    private var detailProduct: VelosharingDetail
    
    init(detailProduct: VelosharingDetail) {
        self.detailProduct = detailProduct
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        requestParams["months"] = 1
        
        setupUIForView()
        setupSignals()
        setupData()
        
        getPrepare()
        
        GloVar.shared.FOREGROUND_VC = self
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.closeActivity(notification:)),
            name: Notification.Name(rawValue: BROADCAST_CLOSE_ACTIVITY),
            object: nil
        )
    }
    @objc func closeActivity(notification: NSNotification) {
        let answer: String = notification.userInfo?["answer"] as! String
        if answer == self.ACTIVITY_NAME {
            self.dismiss(animated: true)
        }
    }
    
    private func getPrepare() {
        if !isRenew {
            let velosharing = Velosharing()
            
            velosharing.postVelosharingOrderPrepareFromServer(activity: self,
                                                              id: detailProduct.id,
                                                              params: requestParams) { [weak self] prepare in
                guard let self = self else { return }
                
                self.rentalsData = prepare.map { RentalData(dictionary: $0) }
                
                DispatchQueue.main.async {
                    self.setupData()
                }
            } error: { [weak self] error in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    self.showErrorAlert(error: error)
                }
            }
        } else {
            let velosharing = Velosharing()
            
            velosharing.postVelosharingOrderPrepareRenewFromServer(activity: self,
                                                                   id: detailProduct.id,
                                                                   params: requestParams) { [weak self] prepare in
                guard let self = self else { return }
                
                self.rentalsData = prepare.map { RentalData(dictionary: $0) }
                
                DispatchQueue.main.async {
                    self.setupData()
                }
            } error: { [weak self] error in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    self.showErrorAlert(error: error)
                }
            }
        }
    }
    
    private func createOrder() {
        if !isRenew {
            let velosharing = Velosharing()
            
            velosharing.postVelosharingOrderCreateFromServer(activity: self,
                                                             id: detailProduct.id,
                                                             params: requestParams) { [weak self] data in
                guard let self = self else { return }
                
                DispatchQueue.main.async {
                    let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "VelosharingOrderCompleteVC") as! VelosharingOrderCompleteViewController
                    if let idString = data["id"] as? String, let id = Int(idString) {
                        vc.id = id
                        
                        self.present(vc, animated: true)
                        
                    }
                }
            } error: { [weak self] error in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    self.showErrorAlert(error: error)
                }
            }
        } else {
            let velosharing = Velosharing()
            
            velosharing.postVelosharingOrderRenewFromServer(activity: self,
                                                            id: detailProduct.id,
                                                            params: requestParams) { [weak self] data in
                guard let self = self else { return }
                
                DispatchQueue.main.async {
                    self.showRenewSuccessAlert()
                }
            } error: { [weak self] error in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    self.showErrorAlert(error: error)
                }
            }
        }
    }
    
    private func showRenewSuccessAlert() {
        let alert = UIAlertController(
            title: setLocale(name: "SUCCESS"),
            message: setLocale(name: "VELOSHARING_SUCCESSFULLY_EXTENDED"),
            preferredStyle: .alert
        )
        let okAction = UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            self?.navigateToVelosharingHistory()
        }
        alert.addAction(okAction)
        present(alert, animated: true)
    }
    
    private func navigateToVelosharingHistory() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            var current: UIViewController? = self.presentingViewController
            var existingHistoryVC: VelosharingHistoryVC? = nil
            
            while let c = current {
                if let history = c as? VelosharingHistoryVC {
                    existingHistoryVC = history
                    break
                }
                if let nav = c as? UINavigationController,
                   let history = nav.viewControllers.first(where: { $0 is VelosharingHistoryVC }) as? VelosharingHistoryVC {
                    existingHistoryVC = history
                    break
                }
                current = c.presentingViewController
            }
            
            if let historyVC = existingHistoryVC {
                let dismissPresenter: UIViewController = historyVC.presentedViewController != nil ? historyVC : (historyVC.navigationController ?? historyVC)
                dismissPresenter.dismiss(animated: true) {
                    historyVC.getData()
                }
            } else {
                var baseVC: UIViewController? = self.presentingViewController
                while let p = baseVC?.presentingViewController, !(p is UITabBarController) {
                    baseVC = p
                }
                let presenter = baseVC ?? self.presentingViewController
                
                presenter?.dismiss(animated: true) {
                    let historyVC = VelosharingHistoryVC()
                    let navVC = UINavigationController(rootViewController: historyVC)
                    navVC.modalPresentationStyle = .overFullScreen
                    presenter?.present(navVC, animated: true)
                }
            }
        }
    }
    
    func showErrorAlert(error: String, withDismiss: Bool? = false) {
        DispatchQueue.main.async(execute: {
            let alert = UIAlertController(
                title: setLocale(name: "WARNING"),
                message: error,
                preferredStyle: .alert
            )
            let okAction = UIAlertAction(
                title: "OK",
                style: .default) { _ in
                    if withDismiss! {
                        self.dismiss(animated: true)
                    }
                }
            alert.addAction(okAction)
            self.present(alert, animated: true, completion: nil)
        })
    }
    
    
    private func setupData() {
        
        if isRenew {
            if let storeData = storeData {
                self.storeAddressLabel.text = storeData.name + "\n" + storeData.address
                changeLabel.isHidden = true
                storeContainerView.isUserInteractionEnabled = false
            }
        }
        
        if rentalsData.count > 0 {
            //velosharing
            if let itemData = rentalsData.first(where: { $0.key == RentDataKeyTypes.velosharing.rawValue }) {
                if let image = itemData.image {
                    self.orderItemImageView.downloaded(from: image, contentMode: .scaleAspectFit, no_photo: "no_photo_offer.png")
                }
                self.orderItemNameLabel.text = itemData.name
                self.orderItemPriceLabel.text = itemData.price
            }
            
            //store
            if let storeData = rentalsData.first(where: { $0.key == RentDataKeyTypes.store.rawValue }) {
                if let address = storeData.address {
                    self.storeAddressLabel.text = address + ((storeData.value != nil) ? "\n\((storeData.value as? String) ?? "")" : "")
                }
                self.storeLabel.text = storeData.name
            }
            
            //months
            if let monthsData = rentalsData.first(where: { $0.key == RentDataKeyTypes.months.rawValue }) {
                self.rentalLabel.text = monthsData.name
                self.rentalMonthLabel.text = String((monthsData.value as? Int) ?? 0)
                
                self.requestParams["months"] = ((monthsData.value as? Int) ?? 0)
            }
            
            //cost
            if let costData = rentalsData.first(where: { $0.key == RentDataKeyTypes.cost.rawValue }) {
                self.payOverallLabels.1.text = costData.name
                self.payOverallLabels.2.text = (costData.value as? String)
                self.requestParams["cost"] = costData.valueInt
            }
            
            //payment
            if let paymentData = rentalsData.first(where: { $0.key == RentDataKeyTypes.payment.rawValue }) {
                penaltyPayMethodTitleLabel.text = paymentData.name
                
                //method
                if let methodData = paymentData.items?.first(where: { $0.key == RentDataKeyTypes.method.rawValue }) {
                    self.methodData = methodData
                    
                    if let selectedMethodData = methodData.items?.first(where: { $0.id == (methodData.value ?? 0) }) {
                        self.penaltyPayMethodView.1.text = selectedMethodData.name
                        self.selectedMethodData = selectedMethodData
                        self.requestParams["method"] = selectedMethodData.id
                    } else {
                        self.penaltyPayMethodView.1.text = setLocale(name: "NOT_SELECTED")
                        self.selectedMethodData = nil
                    }
                }
                
                //provider
                if let providerData = paymentData.items?.first(where: { $0.key == RentDataKeyTypes.provider.rawValue }) {
                    self.providerData = providerData
                    
                    if let selectedProviderData = providerData.items?.first(where: { $0.id == (providerData.value ?? 0) }) {
                        self.penaltyPayProviderView.1.text = selectedProviderData.name
                        self.selectedProviderData = selectedProviderData
                        self.requestParams["provider"] = selectedProviderData.id
                    } else {
                        self.penaltyPayProviderView.1.text = setLocale(name: "NOT_SELECTED")
                        self.selectedProviderData = nil
                    }
                }
                
                //card
                if let cardData = paymentData.items?.first(where: { $0.key == RentDataKeyTypes.card.rawValue }) {
                    self.cardData = cardData
                    
                    if let selectedCardData = cardData.items?.first(where: { $0.id == (cardData.value ?? 0) }) {
                        self.penaltyPayCardView.1.text = selectedCardData.pan
                        self.selectedCardData = selectedCardData
                        self.requestParams["card"] = selectedCardData.id
                    } else {
                        self.penaltyPayCardView.1.text = setLocale(name: "NOT_SELECTED")
                        self.selectedCardData = nil
                    }
                }
                
                
            }
            
            return
        }
        
        
        
        self.orderItemImageView.downloaded(from: self.detailProduct.images.first ?? "", contentMode: .scaleAspectFit, no_photo: "no_photo_offer.png")
        self.orderItemNameLabel.text = self.detailProduct.name
        self.orderItemPriceLabel.text = self.detailProduct.price
        
        self.payOverallLabels.2.text = self.detailProduct.price
        
        self.penaltyPayMethodView.1.text = setLocale(name: "NOT_SELECTED")
        self.penaltyPayProviderView.1.text = setLocale(name: "NOT_SELECTED")
        self.penaltyPayCardView.1.text = setLocale(name: "NOT_SELECTED")
    }
    
    private func setupSignals() {
        storeContainerView.isUserInteractionEnabled = true
        let tapGestureStoreView = UITapGestureRecognizer(target: self, action: #selector(handleTapStoreView))
        storeContainerView.addGestureRecognizer(tapGestureStoreView)
        
        rentalMonthMinusImageView.isUserInteractionEnabled = true
        let tapGestureMinusView = UITapGestureRecognizer(target: self, action: #selector(handleTapMinus))
        rentalMonthMinusImageView.addGestureRecognizer(tapGestureMinusView)
        
        rentalMonthPlusImageView.isUserInteractionEnabled = true
        let tapGesturePlusView = UITapGestureRecognizer(target: self, action: #selector(handleTapPlus))
        rentalMonthPlusImageView.addGestureRecognizer(tapGesturePlusView)
        
        
        penaltyPayMethodView.0.isUserInteractionEnabled = true
        penaltyPayProviderView.0.isUserInteractionEnabled = true
        penaltyPayCardView.0.isUserInteractionEnabled = true
        
        let tapGesturePayMethodView = UITapGestureRecognizer(target: self, action: #selector(handleTapCardsViews))
        let tapGesturePayProviderView = UITapGestureRecognizer(target: self, action: #selector(handleTapCardsViews))
        let tapGesturePayCardView = UITapGestureRecognizer(target: self, action: #selector(handleTapCardsViews))
        
        penaltyPayMethodView.0.addGestureRecognizer(tapGesturePayMethodView)
        penaltyPayProviderView.0.addGestureRecognizer(tapGesturePayProviderView)
        penaltyPayCardView.0.addGestureRecognizer(tapGesturePayCardView)
        
        rentButton.addAction { [weak self] in
            self?.createOrder()
        }
    }
    
    @objc func handleTapStoreView() {
        if let velosharingItemMapVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "VelosharingItemMapVC") as? VelosharingItemMapVC {
            velosharingItemMapVC.id = self.detailProduct.id
            velosharingItemMapVC.withButtomSelectView = true
            velosharingItemMapVC.didSelectedAddress = { [weak self] mapDetail in
                self?.currentMapData = mapDetail
                self?.storeLabel.text = mapDetail.name
                self?.storeAddressLabel.text = mapDetail.address
                self?.requestParams["store"] = mapDetail.id
                self?.getPrepare()
            }
            
            velosharingItemMapVC.modalPresentationStyle = .fullScreen
            self.present(velosharingItemMapVC, animated: true)
        }
    }
    
    @objc func handleTapMinus() {
        if let text = rentalMonthLabel.text, let month = Int(text) {
            
            if month > 1 {
                let newMonth = month - 1
                rentalMonthLabel.text = "\(newMonth)"
                self.requestParams["months"] = newMonth
                self.getPrepare()
            }
        }
    }
    
    @objc func handleTapPlus() {
        if let text = rentalMonthLabel.text, let month = Int(text) {
            if month < 21 {
                let newMonth = month + 1
                rentalMonthLabel.text = "\(newMonth)"
                self.requestParams["months"] = newMonth
                self.getPrepare()
            }
        }
    }
    
    @objc func handleTapCardsViews(_ tapGesture: UITapGestureRecognizer) {
        guard let tappedView = tapGesture.view else { return }
        var detailInfo = VelosharingHistoryDetail()
        detailInfo.payment.method = self.methodData?.createPaymentMethods() ?? []
        detailInfo.payment.provider = self.providerData?.createProviderMethods() ?? []
        detailInfo.payment.cards = self.cardData?.createPaymentCards() ?? []
        
        switch tappedView {
        case penaltyPayMethodView.0:
            let vc = VelosharingHistoryPenaltyPanVC(detailInfo, type: .method)
            vc.didSelectCell = { [weak self] method, _, _ in
                guard let method = method, let self = self else { return }
                self.penaltyPayMethodView.1.text = method.name
                self.requestParams["method"] = method.id
                self.getPrepare()
            }
            
            self.presentPanModal(vc)
            break
        case penaltyPayProviderView.0:
            let vc = VelosharingHistoryPenaltyPanVC(detailInfo, type: .provider)
            vc.didSelectCell = { [weak self] _, provider, _ in
                guard let provider = provider, let self = self else { return }
                self.penaltyPayProviderView.1.text = provider.name
                self.requestParams["provider"] = provider.id
                self.getPrepare()
            }
            self.presentPanModal(vc)
            break
        case penaltyPayCardView.0:
            let vc = VelosharingHistoryPenaltyPanVC(detailInfo, type: .card)
            vc.didSelectCell = { [weak self] _, _, card in
                guard let card = card, let self = self else { return }
                self.penaltyPayCardView.1.text = card.pan
                self.requestParams["card"] = card.id
                self.getPrepare()
            }
            self.presentPanModal(vc)
            break
        default:
            break
        }
    }
}

//UI
extension VelosharingRentPageVC {
    
    private func setupUIForView() {
        view.backgroundColor = .appColorWhite
        makeNavBarView()
        makeRentButton()
        makeScrollView()
        makeOrderItemContainerView()
        makeStoreContainerView()
        makeRentalContainerView()
        makePayOverallLabels()
        makePenaltyPayMethodTitleLabel()
        makePenaltyPayMethodView()
        makePenaltyPayProviderView()
        makePenaltyPayCardView()
    }
    
    private func makeNavBarView() {
        let nBarView = NavBarView(
            title: setLocale(name: "PLACING_ORDER"),
            leftImage: .iconArrowLeftBlackMini,
            rightImage: nil)
        
        view.addSubview(nBarView)
        nBarView.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(56)
        }
        
        nBarView.left = { [weak self] in
            self?.dismiss(animated: true)
        }
        
        self.nBarView = nBarView
    }
    
    private func makeRentButton() {
        let backView = UIView()
        backView.backgroundColor = .appColorWhite
        
        view.addSubview(backView)
        backView.snp.makeConstraints {
            $0.leading.trailing.bottom.equalToSuperview()
        }
        
        let rentButton = UIButton()
        rentButton.setTitleColor(UIColor.appColorWhite, for: .normal)
        rentButton.setTitle(setLocale(name: "FINISH_ORDERING"), for: .normal)
        rentButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 16)
        rentButton.backgroundColor = .appColorPurple
        rentButton.clipsToBounds = true
        rentButton.layer.cornerRadius = 12
        
        backView.addSubview(rentButton)
        rentButton.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalTo(backView.safeAreaLayoutGuide).inset(8)
            $0.top.equalToSuperview().inset(8)
            $0.height.equalTo(51)
        }
        
        self.rentButton = rentButton
    }
    
    private func makeScrollView() {
        let scrollView = UIScrollView()
        let contentView = UIView()
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        scrollView.snp.makeConstraints {
            $0.top.equalTo(nBarView.snp.bottom)
            $0.leading.trailing.equalToSuperview()
            $0.bottom.equalTo(rentButton.snp.top).offset(-16)
        }
        
        contentView.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.top.bottom.equalToSuperview()
            $0.width.equalTo(UIScreen.main.bounds.width - 40)
        }
        
        self.scrollView = scrollView
        self.contentView = contentView
    }
    
    private func makeOrderItemContainerView() {
        let orderItemContainerView = UIView()
        orderItemContainerView.backgroundColor = .appColorWhite
        
        contentView.addSubview(orderItemContainerView)
        orderItemContainerView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(10)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(64)
        }
        
        let orderItemImageView = UIImageView()
        orderItemImageView.contentMode = .scaleAspectFill
        orderItemImageView.layer.cornerRadius = 12
        orderItemImageView.clipsToBounds = true
        
        orderItemContainerView.addSubview(orderItemImageView)
        orderItemImageView.snp.makeConstraints {
            $0.top.leading.bottom.equalToSuperview()
            $0.size.equalTo(64)
        }
        
        let orderItemPriceLabel = UILabel()
        orderItemPriceLabel.text = "3000 ₽"
        orderItemPriceLabel.textAlignment = .right
        orderItemPriceLabel.font = UIFont.init(name: "Rubik-Medium", size: 16)
        orderItemPriceLabel.textColor = .appColorTextDark
        orderItemPriceLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        
        orderItemContainerView.addSubview(orderItemPriceLabel)
        orderItemPriceLabel.snp.makeConstraints {
            $0.top.trailing.equalToSuperview()
        }
        
        let orderItemNameLabel = UILabel()
        orderItemNameLabel.text = "Mingto Monster 60V/20Ah 60V/20Ah"
        orderItemNameLabel.numberOfLines = 0
        orderItemNameLabel.textAlignment = .left
        orderItemNameLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        orderItemNameLabel.textColor = .appColorTextDark
        orderItemNameLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        orderItemContainerView.addSubview(orderItemNameLabel)
        orderItemNameLabel.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.leading.equalTo(orderItemImageView.snp.trailing).offset(8)
            $0.trailing.equalTo(orderItemPriceLabel.snp.leading).offset(-15)
        }
        
        addSeparatorLine(below: orderItemContainerView)
        
        self.orderItemContainerView = orderItemContainerView
        self.orderItemImageView = orderItemImageView
        self.orderItemPriceLabel = orderItemPriceLabel
        self.orderItemNameLabel = orderItemNameLabel
    }
    
    private func makeStoreContainerView() {
        let storeContainerView = UIView()
        storeContainerView.backgroundColor = .appColorWhite
        
        contentView.addSubview(storeContainerView)
        storeContainerView.snp.makeConstraints {
            $0.top.equalTo(orderItemContainerView.snp.bottom).offset(34)
            $0.leading.trailing.equalToSuperview()
        }
        
        let storeLabel = UILabel()
        storeLabel.text = setLocale(name: "WAREHOUSE")
        storeLabel.textAlignment = .right
        storeLabel.font = UIFont.init(name: "Rubik-Regular", size: 16)
        storeLabel.textColor = .appColorTextDark
        
        storeContainerView.addSubview(storeLabel)
        storeLabel.snp.makeConstraints { make in
            make.leading.top.equalToSuperview()
        }
        
        let changeLabel = UILabel()
        changeLabel.text = setLocale(name: "TO_CHANGE")
        changeLabel.textAlignment = .right
        changeLabel.font = UIFont.init(name: "Rubik-Medium", size: 14)
        changeLabel.textColor = .purple
        
        storeContainerView.addSubview(changeLabel)
        changeLabel.snp.makeConstraints { make in
            make.trailing.centerY.equalToSuperview()
        }
        
        let storeAddressLabel = UILabel()
        storeAddressLabel.text = setLocale(name: "NOT_SELECTED")
        storeAddressLabel.textAlignment = .left
        storeAddressLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        storeAddressLabel.textColor = .appColorTextMiddle
        storeAddressLabel.numberOfLines = 0
        
        storeContainerView.addSubview(storeAddressLabel)
        storeAddressLabel.snp.makeConstraints { make in
            make.top.equalTo(storeLabel.snp.bottom).offset(4)
            make.leading.equalToSuperview()
            make.trailing.equalTo(changeLabel.snp.leading).offset(20)
            make.bottom.equalToSuperview().offset(-10)
        }
        
        addSeparatorLine(below: storeContainerView, offset: 0)
        
        self.storeContainerView = storeContainerView
        self.storeLabel = storeLabel
        self.storeAddressLabel = storeAddressLabel
        self.changeLabel = changeLabel
    }
    
    private func makeRentalContainerView() {
        let rentalContainerView = UIView()
        rentalContainerView.backgroundColor = .appColorWhite
        
        contentView.addSubview(rentalContainerView)
        rentalContainerView.snp.makeConstraints {
            $0.top.equalTo(storeContainerView.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview()
        }
        
        let rentalLabel = UILabel()
        rentalLabel.text = setLocale(name: "RENT_MOUNTS")
        rentalLabel.textAlignment = .left
        rentalLabel.font = UIFont.init(name: "Rubik-Regular", size: 12)
        rentalLabel.textColor = .appColorTextMiddle
        
        rentalContainerView.addSubview(rentalLabel)
        rentalLabel.snp.makeConstraints { make in
            make.leading.top.equalToSuperview()
        }
        
        let rentalMonthCountView = UIView()
        rentalMonthCountView.backgroundColor = .appColorWhiteTrans
        rentalMonthCountView.layer.cornerRadius = 12
        rentalMonthCountView.layer.borderColor = UIColor.appColorLightGrey.cgColor
        rentalMonthCountView.layer.borderWidth = 0.3
        rentalMonthCountView.clipsToBounds = true
        
        
        rentalContainerView.addSubview(rentalMonthCountView)
        rentalMonthCountView.snp.makeConstraints { make in
            make.top.equalTo(rentalLabel.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview().offset(-8)
        }
        
        let rentalMonthMinusImageView = UIImageView()
        rentalMonthMinusImageView.image = UIImage(resource: .verMinusIconBlack)
        rentalMonthMinusImageView.contentMode = .scaleAspectFit
        
        rentalMonthCountView.addSubview(rentalMonthMinusImageView)
        rentalMonthMinusImageView.snp.makeConstraints { make in
            make.top.leading.bottom.equalToSuperview().inset(13)
            make.size.equalTo(24)
        }
        
        let rentalMonthPlusImageView = UIImageView()
        rentalMonthPlusImageView.image = UIImage(resource: .verPlusIconBlack)
        rentalMonthPlusImageView.contentMode = .scaleAspectFit
        
        rentalMonthCountView.addSubview(rentalMonthPlusImageView)
        rentalMonthPlusImageView.snp.makeConstraints { make in
            make.top.trailing.bottom.equalToSuperview().inset(13)
            make.size.equalTo(24)
        }
        
        
        let rentalMonthLabel = UILabel()
        rentalMonthLabel.text = "1"
        rentalMonthLabel.textAlignment = .center
        rentalMonthLabel.font = UIFont.init(name: "Rubik-Medium", size: 14)
        rentalMonthLabel.textColor = .appColorTextDark
        
        rentalMonthCountView.addSubview(rentalMonthLabel)
        rentalMonthLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.trailing.lessThanOrEqualToSuperview().inset(50)
        }
        
        self.rentalContainerView = rentalContainerView
        self.rentalLabel = rentalLabel
        self.rentalMonthCountView = rentalMonthCountView
        self.rentalMonthMinusImageView = rentalMonthMinusImageView
        self.rentalMonthPlusImageView = rentalMonthPlusImageView
        self.rentalMonthLabel = rentalMonthLabel
    }
    
    private func makePayOverallLabels() {
        let payOverallLabels = makeTwoInfoLabels(leftText: setLocale(name: "TOTAL"),
                                                 leftFont: UIFont.init(name: "Rubik-Medium", size: 17),
                                                 rightText: "3 000 ₽",
                                                 rightFont: UIFont.init(name: "Rubik-Medium", size: 14),
                                                 rightTextAlingment: .right,
                                                 rightTextColor: .appColorTextDark,
                                                 topOffset: 16.0,
                                                 bottomOffset: 8.0)
        
        contentView.addSubview(payOverallLabels.0)
        payOverallLabels.0.snp.makeConstraints { make in
            make.top.equalTo(rentalContainerView.snp.bottom).offset(0)
            make.leading.trailing.equalToSuperview()
        }
        
        self.payOverallLabels = payOverallLabels
    }
    
    private func makePenaltyPayMethodTitleLabel() {
        let penaltyPayMethodTitleLabel = UILabel()
        penaltyPayMethodTitleLabel.text = setLocale(name: "PAYMENT_METHOD")
        penaltyPayMethodTitleLabel.textAlignment = .left
        penaltyPayMethodTitleLabel.font = UIFont.init(name: "Rubik-Regular", size: 12)
        penaltyPayMethodTitleLabel.textColor = .appColorTextMiddle
        
        contentView.addSubview(penaltyPayMethodTitleLabel)
        penaltyPayMethodTitleLabel.snp.makeConstraints { make in
            make.top.equalTo(payOverallLabels.0.snp.bottom).offset(20)
            make.leading.trailing.equalToSuperview()
        }
        
        self.penaltyPayMethodTitleLabel = penaltyPayMethodTitleLabel
    }
    
    private func makePenaltyPayMethodView() {
        let penaltyPayMethodView = makePanContainerView(text: "Картой онлайн")
        
        contentView.addSubview(penaltyPayMethodView.0)
        penaltyPayMethodView.0.snp.makeConstraints { make in
            make.top.equalTo(penaltyPayMethodTitleLabel.snp.bottom).offset(4)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(40)
        }
        
        self.penaltyPayMethodView = penaltyPayMethodView
    }
    
    private func makePenaltyPayProviderView() {
        let penaltyPayProviderView = makePanContainerView(text: "Русская карта")
        
        contentView.addSubview(penaltyPayProviderView.0)
        penaltyPayProviderView.0.snp.makeConstraints { make in
            make.top.equalTo(penaltyPayMethodView.0.snp.bottom).offset(10)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(40)
        }
        
        self.penaltyPayProviderView = penaltyPayProviderView
    }
    
    private func makePenaltyPayCardView() {
        let penaltyPayCardView = makePanContainerView(text: "MasterCard****4434", isRightArrow: true)
        
        contentView.addSubview(penaltyPayCardView.0)
        penaltyPayCardView.0.snp.makeConstraints { make in
            make.top.equalTo(penaltyPayProviderView.0.snp.bottom).offset(10)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(40)
            make.bottom.lessThanOrEqualToSuperview()
        }
        
        self.penaltyPayCardView = penaltyPayCardView
    }
    
    private func makeTwoInfoLabels(leftText: String,
                                   leftFont: UIFont? = UIFont.init(name: "Rubik-Regular", size: 14),
                                   rightText: String,
                                   rightFont: UIFont? = UIFont.init(name: "Rubik-Regular", size: 14),
                                   rightTextAlingment: NSTextAlignment? = .left,
                                   rightTextColor: UIColor? = UIColor.appColorTextMiddle,
                                   topOffset: CGFloat? = 0,
                                   bottomOffset: CGFloat? = 0) -> (UIView, UILabel, UILabel) {
        let containerStackView = UIStackView()
        containerStackView.backgroundColor = .clear
        containerStackView.spacing = 8
        containerStackView.axis = .horizontal
        containerStackView.distribution = .fill
        
        let leftStackView = UIStackView()
        leftStackView.backgroundColor = .clear
        leftStackView.spacing = 0
        leftStackView.axis = .vertical
        leftStackView.distribution = .fill
        
        let leftLabel = UILabel()
        leftLabel.font = leftFont!
        leftLabel.textColor = .appColorTextDark
        leftLabel.numberOfLines = 0
        leftLabel.textAlignment = .left
        leftLabel.text = leftText
        leftLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        leftStackView.addArrangedSubview(leftLabel)
        leftStackView.addArrangedSubview(UIView())
        containerStackView.addArrangedSubview(leftStackView)
        
        let rightStackView = UIStackView()
        rightStackView.backgroundColor = .clear
        rightStackView.spacing = 0
        rightStackView.axis = .vertical
        rightStackView.distribution = .fill
        
        let rightLabel = UILabel()
        rightLabel.font = rightFont!
        rightLabel.textColor = rightTextColor!
        rightLabel.numberOfLines = 0
        rightLabel.textAlignment = rightTextAlingment!
        rightLabel.text = rightText
        rightLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        rightStackView.addArrangedSubview(rightLabel)
        rightStackView.addArrangedSubview(UIView())
        containerStackView.addArrangedSubview(rightStackView)
        
        if rightTextAlingment! == .left {
            containerStackView.addArrangedSubview(UIView())
        }
        
        let containerView = UIView()
        containerView.addSubview(containerStackView)
        containerStackView.snp.makeConstraints {
            $0.top.equalToSuperview().inset(topOffset!)
            $0.bottom.equalToSuperview().inset(bottomOffset!)
            $0.leading.trailing.equalToSuperview()
        }
        
        return (containerView, leftLabel, rightLabel)
    }
    
    private func makePanContainerView(text: String, isRightArrow: Bool? = false) -> (UIView, UILabel) {
        let containerView = UIView()
        containerView.backgroundColor = .appColorWhiteTrans
        containerView.layer.cornerRadius = 12
        containerView.layer.borderColor = UIColor.appColorLightGrey.cgColor
        containerView.layer.borderWidth = 0.3
        containerView.clipsToBounds = true
        
        let titleLabel = UILabel()
        titleLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        titleLabel.textColor = .appColorTextDark
        titleLabel.numberOfLines = 0
        titleLabel.textAlignment = .left
        titleLabel.text = text
        
        containerView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(11.5)
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-55)
        }
        
        let arrowImageView = UIImageView()
        arrowImageView.image = isRightArrow! ? UIImage(resource: .arrowRightVel) : UIImage(resource: .arrowDownVel)
        arrowImageView.contentMode = .scaleAspectFit
        
        containerView.addSubview(arrowImageView)
        arrowImageView.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().offset(-16)
        }
        
        
        return (containerView, titleLabel)
    }
    
    private func addSeparatorLine(below siblingView: UIView, offset: CGFloat = 12) {
        let separator = UIView()
        separator.backgroundColor = .appColorLightGrey
        
        contentView.addSubview(separator)
        
        separator.snp.makeConstraints { make in
            make.top.equalTo(siblingView.snp.bottom).offset(offset)
            make.leading.equalTo(contentView)
            make.trailing.equalTo(contentView)
            make.height.equalTo(0.6)
        }
    }
}

struct RentalData {
    let key: String
    let type: String
    let disabled: Bool
    let id: Int?
    let name: String?
    let image: String?
    let price: String?
    let address: String?
    let value: Any?
    let valueInt: Int?
    let items: [PaymentItem]?
    
    // Инициализация через словарь
    init(dictionary: [String: Any]) {
        self.key = dictionary["key"] as? String ?? ""
        self.type = dictionary["type"] as? String ?? ""
        self.disabled = dictionary["disabled"] as? Bool ?? false
        self.id = dictionary["id"] as? Int
        self.name = dictionary["name"] as? String
        self.image = dictionary["image"] as? String
        self.price = dictionary["price"] as? String
        self.address = dictionary["address"] as? String
        self.value = dictionary["value"]
        self.valueInt = dictionary["value_int"] as? Int
        
        if let itemsArray = dictionary["items"] as? [[String: Any]] {
            self.items = itemsArray.map { PaymentItem(dictionary: $0) }
        } else {
            self.items = nil
        }
    }
    
    // Структура для элементов внутри "items"
    struct PaymentItem {
        let key: String
        let type: String
        let disabled: Bool
        let value: Int?
        let items: [CardItem]?
        
        // Инициализация через словарь
        init(dictionary: [String: Any]) {
            self.key = dictionary["key"] as? String ?? ""
            self.type = dictionary["type"] as? String ?? ""
            self.disabled = dictionary["disabled"] as? Bool ?? false
            self.value = dictionary["value"] as? Int ?? 0
            
            if let itemsArray = dictionary["items"] as? [[String: Any]] {
                self.items = itemsArray.map { CardItem(dictionary: $0) }
            } else {
                self.items = nil
            }
        }
        
        
        func createPaymentMethods() -> [VelosharingHistoryDetail.VelosharingPaymentData.PaymentMethod] {
            guard key == RentDataKeyTypes.method.rawValue, let items = items else {
                return []
            }
            
            return items.compactMap { cardItem in
                return VelosharingHistoryDetail.VelosharingPaymentData.PaymentMethod(
                    id: cardItem.id ?? 0,
                    name: cardItem.name ?? "",
                    key: cardItem.key ?? "",
                    selected: cardItem.id == self.value
                )
            }
        }
        
        func createProviderMethods() -> [VelosharingHistoryDetail.VelosharingPaymentData.PaymentProvider] {
            guard key == RentDataKeyTypes.provider.rawValue, let items = items else {
                return []
            }
            
            return items.compactMap { cardItem in
                return VelosharingHistoryDetail.VelosharingPaymentData.PaymentProvider(
                    id: cardItem.id ?? 0,
                    name: cardItem.name ?? "",
                    selected: cardItem.id == self.value
                )
            }
        }
        
        func createPaymentCards() -> [VelosharingHistoryDetail.VelosharingPaymentData.PaymentCard] {
            guard key == RentDataKeyTypes.card.rawValue, let items = items else {
                return []
            }
            
            return items.compactMap { cardItem in
                return VelosharingHistoryDetail.VelosharingPaymentData.PaymentCard(
                    id: cardItem.id ?? 0,
                    provider_id: cardItem.providerId ?? 0,
                    pan: cardItem.pan ?? "",
                    isDefault: cardItem.isDefault ?? false,
                    logo: cardItem.logo ?? ""
                )
            }
        }
    }
    
    // Структура для элементов внутри "items" в "card"
    struct CardItem {
        let id: Int?
        let name: String?
        let key: String?
        let providerId: Int?
        let pan: String?
        let isDefault: Bool?
        let logo: String?
        
        // Инициализация через словарь
        init(dictionary: [String: Any]) {
            self.id = dictionary["id"] as? Int
            self.name = dictionary["name"] as? String
            self.key = dictionary["key"] as? String
            self.providerId = dictionary["provider_id"] as? Int
            self.pan = dictionary["pan"] as? String
            self.isDefault = dictionary["default"] as? Bool
            self.logo = dictionary["logo"] as? String
        }
    }
    
}
/*
 VelosharingHistoryDetail.VelosharingPaymentData.PaymentMethod?,
 VelosharingHistoryDetail.VelosharingPaymentData.PaymentProvider?,
 VelosharingHistoryDetail.VelosharingPaymentData.PaymentCard?


 */
