//
//  VelosharingHistoryDetailVC.swift
//  client
//
//  Created by Ualikhan Sabden on 09.10.2024.
//

import UIKit
import SnapKit

class VelosharingHistoryDetailVC: UIViewController {
    
    let ACTIVITY_NAME = "VelosharingHistoryDetailVC"
    private weak var nBarView: NavBarView!
    
    private weak var scrollView: UIScrollView!
    private weak var contentView: UIView!
    
    private weak var bottomButtonView: UIView!
    private weak var bottomButton: UIButton!
    
    private weak var orderIDLabel: UILabel!
    private weak var orderDateLabel: UILabel!
    
    private weak var orderStatusLabel: UILabel!
    private weak var orderStatusDescLabel: UILabel!
    
    private weak var penaltyContainerView: UIView!
    private weak var foundDefectsView: UIView!
    private weak var foundDefectsLabel: UILabel!
    private var penaltyPriceLabels: (UIView, UILabel, UILabel)!
    private weak var penaltyPayMethodTitleLabel: UILabel!
    private var penaltyPayMethodView: (UIView, UILabel)!
    private var penaltyPayProviderView: (UIView, UILabel)!
    private var penaltyPayCardView: (UIView, UILabel)!
    private var penaltyPayButtonView: (UIView, UILabel, UILabel)!
    
    private weak var orderItemContainerView: UIView!
    private weak var orderItemImageView: UIImageView!
    private weak var orderItemNameLabel: UILabel!
    private weak var orderItemPriceLabel: UILabel!
    
    private weak var orderInfoLabel: UILabel!
    private weak var orderInfoStackView: UIStackView!
    
    private var orderNameLabels: (UIView, UILabel, UILabel)!
    private var orderPhoneLabels: (UIView, UILabel, UILabel)!
    private var orderEmailLabels: (UIView, UILabel, UILabel)!
    private var orderRentDateLabels: (UIView, UILabel, UILabel)!
    private var orderStockLabels: (UIView, UILabel, UILabel)!
    
    private weak var openMapView: UIView!
    
    private weak var payInfoLabel: UILabel!
    private weak var payInfoStackView: UIStackView!
    private var payTypeLabels: (UIView, UILabel, UILabel)!
    private var paySumLabels: (UIView, UILabel, UILabel)!
    private var payOverallLabels: (UIView, UILabel, UILabel)!
    
    var id: Int
    var detailInfo: VelosharingHistoryDetail?
    var requestParams: [String: Any] = [String: Any]()
    
    init(id: Int) {
        self.id = id
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUIForView()
        getData()
        setupSignals()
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
            if let nav = self.navigationController {
                self.navigationController?.popToRootViewController(animated: true)
            } else {
                self.dismiss(animated: true)
            }
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.isNavigationBarHidden = true
    }
    
    private func setupSignals() {
        penaltyPayMethodView.0.isUserInteractionEnabled = true
        penaltyPayProviderView.0.isUserInteractionEnabled = true
        penaltyPayCardView.0.isUserInteractionEnabled = true
        penaltyPayButtonView.0.isUserInteractionEnabled = true
        
        let tapGesturePenaltyPayMethodView = UITapGestureRecognizer(target: self, action: #selector(handleTapPenaltyViews))
        let tapGesturePenaltyPayProviderView = UITapGestureRecognizer(target: self, action: #selector(handleTapPenaltyViews))
        let tapGesturePenaltyPayCardView = UITapGestureRecognizer(target: self, action: #selector(handleTapPenaltyViews))
        let tapGesturePenaltyPayButtonView = UITapGestureRecognizer(target: self, action: #selector(handleTapPenaltyViews))
        
        penaltyPayMethodView.0.addGestureRecognizer(tapGesturePenaltyPayMethodView)
        penaltyPayProviderView.0.addGestureRecognizer(tapGesturePenaltyPayProviderView)
        penaltyPayCardView.0.addGestureRecognizer(tapGesturePenaltyPayCardView)
        penaltyPayButtonView.0.addGestureRecognizer(tapGesturePenaltyPayButtonView)
        
        let tapGestureOpenMapView = UITapGestureRecognizer(target: self, action: #selector(handleOpenMap))
        openMapView.isUserInteractionEnabled = true
        openMapView.addGestureRecognizer(tapGestureOpenMapView)
        
        bottomButton.addAction { [weak self] in
            guard let self = self else { return }
            
            if let can_renew = self.detailInfo?.buttons.can_renew, can_renew {
                let vc = VelosharingRentPageVC(detailProduct: VelosharingDetail(dictionary: self.detailInfo?.toDictionary() ?? [:]))
                vc.isRenew = true
                let store = detailInfo?.store
                vc.storeData = store
                
                vc.modalPresentationStyle = .overFullScreen
                self.present(vc, animated: true)
            }
            
            if let can_cancel = self.detailInfo?.buttons.can_cancel, can_cancel {
                let reasonPanVC = VelosharingCancelWithReasonVC()
                reasonPanVC.didNeedCancel = { [weak self] reason in
                    self?.cancelReasonText = reason
                    self?.sendCancelRequest()
                }
                self.presentPanModal(reasonPanVC)
            }
        }
        
    }
    
    var cancelReasonText: String = ""

    private func sendCancelRequest() {
        let velosharing = Velosharing()
        var params: [String: Any] = ["reason": cancelReasonText]
        velosharing.postVelosharingOrderCancelFromServer(activity: self,
                                                         id: id,
                                                         params: params) { [weak self] detail in
               guard let self = self else { return }
               
               DispatchQueue.main.async {
                   self.getData()
               }
           } error: { [weak self] error in
               guard let self = self else { return }
               self.showErrorAlert(error: error)
           }
    }
    
    @objc func handleOpenMap() {
        
        if let velosharingItemMapVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "VelosharingItemMapVC") as? VelosharingItemMapVC {
            velosharingItemMapVC.store = self.detailInfo?.store
            velosharingItemMapVC.modalPresentationStyle = .fullScreen
            self.present(velosharingItemMapVC, animated: true)
        }
        
    }
    
    @objc func handleTapPenaltyViews(_ tapGesture: UITapGestureRecognizer) {
        guard let tappedView = tapGesture.view, let detailInfo = self.detailInfo else { return }
        switch tappedView {
        case penaltyPayMethodView.0:
            let vc = VelosharingHistoryPenaltyPanVC(detailInfo, type: .method)
            vc.didSelectCell = { [weak self] method, _, _ in
                guard let method = method, let self = self else { return }
                self.penaltyPayMethodView.1.text = method.name
            }
            
            self.presentPanModal(vc)
            break
        case penaltyPayProviderView.0:
            let vc = VelosharingHistoryPenaltyPanVC(detailInfo, type: .provider)
            vc.didSelectCell = { [weak self] _, provider, _ in
                guard let provider = provider, let self = self else { return }
                self.penaltyPayProviderView.1.text = provider.name
            }
            self.presentPanModal(vc)
            break
        case penaltyPayCardView.0:
            let vc = VelosharingHistoryPenaltyPanVC(detailInfo, type: .card)
            vc.didSelectCell = { [weak self] _, _, card in
                guard let card = card, let self = self else { return }
                self.penaltyPayCardView.1.text = card.pan
                self.requestParams["card"] = card.id
            }
            self.presentPanModal(vc)
        case penaltyPayButtonView.0:
            if !requestParams.isEmpty {
                payPenalty()
            }
            break
        default:
            break
        }
    }
}

extension VelosharingHistoryDetailVC {
    private func payPenalty() {
        let velosharing = Velosharing()
        velosharing.postVelosharingOrderPenaltyPayFromServer(activity: self,
                                                             id: id,
                                                             params: requestParams) { [weak self] detail in
               guard let self = self else { return }
               
               DispatchQueue.main.async {
                   self.getData()
               }
           } error: { [weak self] error in
               guard let self = self else { return }
               self.showErrorAlert(error: error)
           }
    }
    
    private func getData() {
        let velosharing = Velosharing()
        velosharing.getVelosharingHistoryDetailFromServer(activity: self,
                                                          id: String(id),
                                                          params: "") { [weak self] detail in
            guard let self = self else { return }
            self.detailInfo = VelosharingHistoryDetail(dictionary: detail)
            
            DispatchQueue.main.async {
                self.setData()
            }
        } error: { [weak self] error in
            guard let self = self else { return }
            self.showErrorAlert(error: error)
        }
        
    }
    
    func showErrorAlert(error: String) {
        DispatchQueue.main.async(execute: {
            let alert = UIAlertController(
                title: setLocale(name: "WARNING"),
                message: error,
                preferredStyle: .alert
            )
            let okAction = UIAlertAction(
                title: "OK",
                style: .default,
                handler: nil
            )
            alert.addAction(okAction)
            self.present(alert, animated: true, completion: nil)
        })
    }
    
    private func setData() {
        guard let detailInfo = detailInfo else {
            self.navigationController?.popViewController(animated: true)
            return
        }
        
        nBarView.titleText = detailInfo.velosharing.name
        orderIDLabel.text = setLocale(name: "VELOSHARING") + " #\(detailInfo.id)"
        orderDateLabel.text = setLocale(name: "RENT_FROM") + " " + detailInfo.date_from + " " + setLocale(name: "RENT_TO") + " " + detailInfo.date_to
        
        orderStatusLabel.text = detailInfo.status.name
        orderStatusDescLabel.text = detailInfo.status.desc
        
        if detailInfo.buttons.can_penalty {
            penaltyContainerView.isHidden = false
            foundDefectsLabel.text = detailInfo.penalty.desc
            penaltyPriceLabels.2.text = detailInfo.penalty.price
            
            penaltyPayMethodView.1.text = detailInfo.payment.method.first(where: { $0.selected == true })?.name
            penaltyPayProviderView.1.text = detailInfo.payment.provider.first(where: { $0.selected == true })?.name
            penaltyPayCardView.1.text = detailInfo.payment.cards.first(where: { $0.isDefault == true })?.pan
            
            self.requestParams["card"] = detailInfo.payment.cards.first(where: { $0.isDefault == true })?.id
            penaltyPayButtonView.2.text = detailInfo.buttons.can_penalty_label
        } else {
            penaltyContainerView.isHidden = true
            penaltyContainerView.snp.remakeConstraints { make in
                make.top.equalTo(orderStatusDescLabel.snp.bottom).offset(0)
                make.height.equalTo(0)
            }
        }
        
        orderItemImageView.downloaded(from: detailInfo.velosharing.image, contentMode: .scaleAspectFit, no_photo: "no_photo_offer.png")
        orderItemNameLabel.text = detailInfo.velosharing.name
        orderItemPriceLabel.text = detailInfo.velosharing.price
        
        orderInfoLabel.text = setLocale(name: "INFORMATION")
        orderNameLabels.1.text = setLocale(name: "NAME") + ":"
        orderNameLabels.2.text = detailInfo.name
        
        orderPhoneLabels.1.text = setLocale(name: "PHONE_NUMBER") + ":"
        orderPhoneLabels.2.text = detailInfo.phone
        
        orderEmailLabels.1.text = setLocale(name: "EMAIL") + ":"
        orderEmailLabels.2.text = detailInfo.email
        
        orderRentDateLabels.1.text = setLocale(name: "RENT_DATE").replacingOccurrences(of: "{date}", with: "")
        orderRentDateLabels.2.text = setLocale(name: "RENT_FROM") + " " + detailInfo.date_from + " " + setLocale(name: "RENT_TO") + " " + detailInfo.date_to
        
        orderStockLabels.1.text = setLocale(name: "WAREHOUSE") + ":"
        orderStockLabels.2.text = detailInfo.store.name + "\n" + detailInfo.store.address
        
        payInfoLabel.text = setLocale(name: "PAYMENT")
        payTypeLabels.1.text = setLocale(name: "PAYMENT_METHOD")
        payTypeLabels.2.text = detailInfo.payment.method.first?.name ?? ""
        
        paySumLabels.1.text = detailInfo.payment.price
        paySumLabels.2.text = detailInfo.payment.cost
        
        payOverallLabels.1.text = setLocale(name: "TOTAL")
        payOverallLabels.2.text = detailInfo.payment.cost
        
        if detailInfo.buttons.can_cancel {
            bottomButtonView.isHidden = false
            bottomButton.setTitle(setLocale(name: "TO_CANCEL"), for: .normal)
        }
        
        if detailInfo.buttons.can_renew {
            bottomButtonView.isHidden = false
            bottomButton.setTitle(setLocale(name: "EXTEND_LEASE"), for: .normal)
        }
        
        
        if bottomButtonView.isHidden == true {
            scrollView.snp.remakeConstraints {
                $0.top.equalTo(nBarView.snp.bottom)
                $0.leading.trailing.equalToSuperview()
                $0.bottom.equalTo(view.safeAreaLayoutGuide).offset(-16)
            }
        }
    }
}

//UI
extension VelosharingHistoryDetailVC {
    
    private func setupUIForView() {
        view.backgroundColor = .appColorWhite
        makeNavBarView()
        makeBottomButton()
        makeScrollView()
        
        makeOrderIDLabel()
        makeOrderDateLabel()
        makeOrderStatusLabel()
        makeOrderStatusDescLabel()
        
        
        makePenaltyContainerView()
        makeFoundDefectsView()
        makeFoundDefectsLabel()
        makePenaltyPriceLabels()
        makePenaltyPayMethodTitleLabel()
        makePenaltyPayMethodView()
        makePenaltyPayProviderView()
        makePenaltyPayCardView()
        makePenaltyPayButtonView()
        
        makeOrderItemContainerView()
        makeOrderInfoLabel()
        makeOrderInfoStackView()
        makeOrderNameLabels()
        makeOrderPhoneLabels()
        makeOrderEmailLabels()
        makeOrderRentDateLabels()
        makeOrderStockLabels()
        
        makeOpenMapView()
        
        
        makePayInfoLabel()
        makePayInfoStackView()
        makePayTypeLabels()
        makePaySumLabels()
        makePayOverallLabels()
    }
    
    private func makeNavBarView() {
        let nBarView = NavBarView(
            title: "Mingto Monster 60V/20Ah",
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
    
    private func makeBottomButton() {
        let backView = UIView()
        backView.backgroundColor = .appColorWhite
        
        view.addSubview(backView)
        backView.snp.makeConstraints {
            $0.leading.trailing.bottom.equalToSuperview()
        }
        
        let bottomButton = UIButton()
        bottomButton.setTitleColor(UIColor.appColorWhite, for: .normal)
        bottomButton.setTitle(setLocale(name: "TO_CANCEL"), for: .normal)
        bottomButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 16)
        bottomButton.backgroundColor = .appColorPurple
        bottomButton.clipsToBounds = true
        bottomButton.layer.cornerRadius = 12
        
        backView.isHidden = true
        
        backView.addSubview(bottomButton)
        bottomButton.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalTo(backView.safeAreaLayoutGuide).inset(8)
            $0.top.equalToSuperview().inset(8)
            $0.height.equalTo(51)
        }
        self.bottomButtonView = backView
        
        self.bottomButton = bottomButton
    }
    
    private func makeScrollView() {
        let scrollView = UIScrollView()
        let contentView = UIView()
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        scrollView.snp.makeConstraints {
            $0.top.equalTo(nBarView.snp.bottom)
            $0.leading.trailing.equalToSuperview()
            $0.bottom.equalTo(bottomButton.snp.top).offset(-16)
        }
        
        contentView.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.top.bottom.equalToSuperview()
            $0.width.equalTo(UIScreen.main.bounds.width - 40)
        }

        self.scrollView = scrollView
        self.contentView = contentView
    }
    
    private func makeOrderIDLabel() {
        let orderIDLabel = UILabel()
        orderIDLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        orderIDLabel.textColor = .appColorTextDark
        orderIDLabel.numberOfLines = 0
        orderIDLabel.text = "Велошейринг #3181"
        
        contentView.addSubview(orderIDLabel)
        orderIDLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(8)
            $0.leading.trailing.equalToSuperview()
        }
        
        self.orderIDLabel = orderIDLabel
    }
    
    private func makeOrderDateLabel() {
        let orderDateLabel = UILabel()
        orderDateLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        orderDateLabel.textColor = .appColorTextDark
        orderDateLabel.numberOfLines = 0
        orderDateLabel.text = "от 28.05.2022  до 28.05.2022"
        
        contentView.addSubview(orderDateLabel)
        orderDateLabel.snp.makeConstraints {
            $0.top.equalTo(orderIDLabel.snp.bottom).offset(4)
            $0.leading.trailing.equalToSuperview()
        }
        
        self.orderDateLabel = orderDateLabel
    }
    
    private func makeOrderStatusLabel() {
        let orderStatusLabel = UILabel()
        orderStatusLabel.font = UIFont.init(name: "Rubik-Medium", size: 20)
        orderStatusLabel.textColor = .appColorTextDark
        orderStatusLabel.numberOfLines = 0
        orderStatusLabel.text = "Подтвержден"
        
        contentView.addSubview(orderStatusLabel)
        orderStatusLabel.snp.makeConstraints {
            $0.top.equalTo(orderDateLabel.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview()
        }
        
        self.orderStatusLabel = orderStatusLabel
    }
    
    private func makeOrderStatusDescLabel() {
        let orderStatusDescLabel = UILabel()
        orderStatusDescLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        orderStatusDescLabel.textColor = .appColorTextMiddle
        orderStatusDescLabel.numberOfLines = 0
        orderStatusDescLabel.text = "Велосипед ждет на складе"
        
        contentView.addSubview(orderStatusDescLabel)
        orderStatusDescLabel.snp.makeConstraints {
            $0.top.equalTo(orderStatusLabel.snp.bottom).offset(4)
            $0.leading.trailing.equalToSuperview()
        }
        
        addSeparatorLine(below: orderStatusDescLabel, offset: 18)
        
        self.orderStatusDescLabel = orderStatusDescLabel
    }
    
    private func makePenaltyContainerView() {
        let penaltyContainerView = UIView()
        penaltyContainerView.backgroundColor = .appColorWhite
        
        contentView.addSubview(penaltyContainerView)
        penaltyContainerView.snp.makeConstraints {
            $0.top.equalTo(orderStatusDescLabel.snp.bottom).offset(34)
            $0.leading.trailing.equalToSuperview()
        }
        
        penaltyContainerView.isHidden = true
        
        self.penaltyContainerView = penaltyContainerView
        
    }
    
    private func makeFoundDefectsView() {
        let foundDefectsView = UIView()
        foundDefectsView.backgroundColor = .appColorRedLight
        foundDefectsView.layer.cornerRadius = 12
        foundDefectsView.layer.borderColor = UIColor.appColorRed.cgColor
        foundDefectsView.layer.borderWidth = 1
        foundDefectsView.clipsToBounds = true
        
        penaltyContainerView.addSubview(foundDefectsView)
        foundDefectsView.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
        }
        
        self.foundDefectsView = foundDefectsView
        
    }
    
    private func makeFoundDefectsLabel() {
        let foundDefectsLabel = UILabel()
        foundDefectsLabel.text = "Mingto Monster 60V/20Ah 60V/20Ah"
        foundDefectsLabel.numberOfLines = 0
        foundDefectsLabel.textAlignment = .left
        foundDefectsLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        foundDefectsLabel.textColor = .appColorTextDark
        foundDefectsLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        foundDefectsLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        foundDefectsView.addSubview(foundDefectsLabel)
        foundDefectsLabel.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(12)
        }
        
        self.foundDefectsLabel = foundDefectsLabel
    }
    
    private func makePenaltyPriceLabels() {
        let penaltyPriceLabels = makeTwoInfoLabels(leftText: setLocale(name: "DEDUCTION_FOR_REPAIRS"),
                                              leftFont: UIFont.init(name: "Rubik-Regular", size: 14),
                                              rightText: "0",
                                              rightFont: UIFont.init(name: "Rubik-Medium", size: 16),
                                              rightTextAlingment: .right,
                                              rightTextColor: .appColorTextDark,
                                              topOffset: 8.0,
                                              bottomOffset: 10.0)
        
        penaltyContainerView.addSubview(penaltyPriceLabels.0)
        penaltyPriceLabels.0.snp.makeConstraints {
            $0.top.equalTo(foundDefectsView.snp.bottom).offset(17)
            $0.leading.trailing.equalToSuperview()
        }
        
        addSeparatorLine(below: penaltyPriceLabels.0, offset: 4.0, changeRoot: penaltyContainerView)
        
        
        self.penaltyPriceLabels = penaltyPriceLabels
    }
    
    //TODO: - SET Locale
    private func makePenaltyPayMethodTitleLabel() {
        let penaltyPayMethodTitleLabel = UILabel()
        penaltyPayMethodTitleLabel.font = UIFont.init(name: "Rubik-Regular", size: 12)
        penaltyPayMethodTitleLabel.textColor = .appColorTextMiddle
        penaltyPayMethodTitleLabel.numberOfLines = 0
        penaltyPayMethodTitleLabel.text = setLocale(name: "PAYMENT_METHOD")
        
        penaltyContainerView.addSubview(penaltyPayMethodTitleLabel)
        penaltyPayMethodTitleLabel.snp.makeConstraints {
            $0.top.equalTo(penaltyPriceLabels.0.snp.bottom).offset(26)
            $0.leading.trailing.equalToSuperview()
        }
        
        self.penaltyPayMethodTitleLabel = penaltyPayMethodTitleLabel
    }
    //TODO: -
    
    private func makePenaltyPayMethodView() {
        let penaltyPayMethodView = makePanContainerView(text: "Картой онлайн")
        
        penaltyContainerView.addSubview(penaltyPayMethodView.0)
        penaltyPayMethodView.0.snp.makeConstraints { make in
            make.top.equalTo(penaltyPayMethodTitleLabel.snp.bottom).offset(4)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(40)
        }
        
        self.penaltyPayMethodView = penaltyPayMethodView
    }
    
    private func makePenaltyPayProviderView() {
        let penaltyPayProviderView = makePanContainerView(text: "Русская карта")
        
        penaltyContainerView.addSubview(penaltyPayProviderView.0)
        penaltyPayProviderView.0.snp.makeConstraints { make in
            make.top.equalTo(penaltyPayMethodView.0.snp.bottom).offset(10)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(40)
        }
        
        self.penaltyPayProviderView = penaltyPayProviderView
    }
    
    private func makePenaltyPayCardView() {
        let penaltyPayCardView = makePanContainerView(text: "MasterCard****4434", isRightArrow: true)
        
        penaltyContainerView.addSubview(penaltyPayCardView.0)
        penaltyPayCardView.0.snp.makeConstraints { make in
            make.top.equalTo(penaltyPayProviderView.0.snp.bottom).offset(10)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(40)
        }
        
        self.penaltyPayCardView = penaltyPayCardView
    }
    
    private func makePenaltyPayButtonView() {
        let containerView = UIView()
        containerView.backgroundColor = .appColorPurple
        containerView.layer.cornerRadius = 12
        containerView.clipsToBounds = true
        
        
        let titleLabel = UILabel()
        titleLabel.font = UIFont.init(name: "Rubik-Regular", size: 16)
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 1
        titleLabel.textAlignment = .center
        //TODO: - Locale
        titleLabel.text = setLocale(name: "TO_PAY")
        
        containerView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(12)
            make.leading.trailing.equalToSuperview()
        }
        
        let subtitleLabel = UILabel()
        subtitleLabel.font = UIFont.init(name: "Rubik-Regular", size: 12)
        subtitleLabel.textColor = .white
        subtitleLabel.numberOfLines = 1
        subtitleLabel.textAlignment = .center
        //TODO: - Locale
        subtitleLabel.text = "Оплатить до: 12.07.2023г 15:00"
        
        containerView.addSubview(subtitleLabel)
        subtitleLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(4)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview().offset(-12)
        }
        
        penaltyContainerView.addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.top.equalTo(penaltyPayCardView.0.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview().offset(-8)
        }
        
        addSeparatorLine(below: containerView, changeRoot: penaltyContainerView)
        
        
        self.penaltyPayButtonView = (containerView, titleLabel, subtitleLabel)
    }

    //TODO: -
    
    private func makeOrderItemContainerView() {
        let orderItemContainerView = UIView()
        orderItemContainerView.backgroundColor = .appColorWhite
        
        contentView.addSubview(orderItemContainerView)
        orderItemContainerView.snp.makeConstraints {
            $0.top.equalTo(penaltyContainerView.snp.bottom).offset(34)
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
    
    private func makeOrderInfoLabel() {
        let orderInfoLabel = UILabel()
        orderInfoLabel.font = UIFont.init(name: "Rubik-Medium", size: 16)
        orderInfoLabel.textColor = .appColorTextDark
        orderInfoLabel.numberOfLines = 0
        orderInfoLabel.text = "Информация"
        
        contentView.addSubview(orderInfoLabel)
        orderInfoLabel.snp.makeConstraints {
            $0.top.equalTo(orderItemContainerView.snp.bottom).offset(24)
            $0.leading.trailing.equalToSuperview()
        }
        
        self.orderInfoLabel = orderInfoLabel
    }
    
    private func makeOrderInfoStackView() {
        let orderInfoStackView = UIStackView()
        orderInfoStackView.spacing = 8
        orderInfoStackView.axis = .vertical
        orderInfoStackView.distribution = .equalSpacing
        
        contentView.addSubview(orderInfoStackView)
        orderInfoStackView.snp.makeConstraints {
            $0.top.equalTo(orderInfoLabel.snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview()
        }
        
        self.orderInfoStackView = orderInfoStackView
    }
    
    private func makeOrderNameLabels() {
        let orderNameLabels = makeTwoInfoLabels(leftText: "Имя:", rightText: "Иван")
        
        orderInfoStackView.addArrangedSubview(orderNameLabels.0)
        
        self.orderNameLabels = orderNameLabels
    }
    
    private func makeOrderPhoneLabels() {
        let orderPhoneLabels = makeTwoInfoLabels(leftText: "Номер телефона:", rightText: "+ 7 900 0000000")
        
        orderInfoStackView.addArrangedSubview(orderPhoneLabels.0)
        
        self.orderPhoneLabels = orderPhoneLabels
    }
    
    private func makeOrderEmailLabels() {
        let orderEmailLabels = makeTwoInfoLabels(leftText: "Email:", rightText: "aaaa@mail.ru")
        
        orderInfoStackView.addArrangedSubview(orderEmailLabels.0)
        
        self.orderEmailLabels = orderEmailLabels
    }
    
    private func makeOrderRentDateLabels() {
        let orderRentDateLabels = makeTwoInfoLabels(leftText: "Дата аренды:", rightText: "28.05.2022  до 28.05.2022")
        
        orderInfoStackView.addArrangedSubview(orderRentDateLabels.0)
        
        self.orderRentDateLabels = orderRentDateLabels
    }
    
    private func makeOrderStockLabels() {
        let orderStockLabels = makeTwoInfoLabels(leftText: "Склад:", rightText: "Склад на Кольцовской\nг. Воронеж, ул. Ленина, д 54")
        
        orderInfoStackView.addArrangedSubview(orderStockLabels.0)
        
        self.orderStockLabels = orderStockLabels
    }
    
    private func makeOpenMapView() {
        let openMapView = UIView()
        openMapView.backgroundColor = .appColorWhite
        
        contentView.addSubview(openMapView)
        openMapView.snp.makeConstraints { make in
            make.top.equalTo(orderInfoStackView.snp.bottom).offset(10)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(24)
        }
        
        let titleLabel = UILabel()
        titleLabel.text = setLocale(name: "TO_OPEN_CARD")
        titleLabel.textAlignment = .left
        titleLabel.font = UIFont.init(name: "Rubik-Medium", size: 16)
        titleLabel.textColor = .appColorPurple
        titleLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        openMapView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.leading.centerY.equalToSuperview()
        }
        
        let mapImageView = UIImageView()
        mapImageView.image = UIImage(resource: .miniMapIcon)
        mapImageView.contentMode = .scaleAspectFit
        
        openMapView.addSubview(mapImageView)
        mapImageView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.leading.equalTo(titleLabel.snp.trailing).offset(4)
            make.size.equalTo(24)
        }
        
        addSeparatorLine(below: openMapView)
        
        self.openMapView = openMapView
    }
    
    private func makePayInfoLabel() {
        let payInfoLabel = UILabel()
        payInfoLabel.font = UIFont.init(name: "Rubik-Medium", size: 16)
        payInfoLabel.textColor = .appColorTextDark
        payInfoLabel.numberOfLines = 0
        payInfoLabel.text = "Оплата"
        
        contentView.addSubview(payInfoLabel)
        payInfoLabel.snp.makeConstraints {
            $0.top.equalTo(openMapView.snp.bottom).offset(24)
            $0.leading.trailing.equalToSuperview()
        }
        
        self.payInfoLabel = payInfoLabel
    }
    
    private func makePayInfoStackView() {
        let payInfoStackView = UIStackView()
        payInfoStackView.spacing = 0
        payInfoStackView.axis = .vertical
        payInfoStackView.distribution = .equalSpacing
        
        contentView.addSubview(payInfoStackView)
        payInfoStackView.snp.makeConstraints {
            $0.top.equalTo(payInfoLabel.snp.bottom).offset(8)
            $0.leading.trailing.equalToSuperview()
            $0.bottom.equalToSuperview()
        }
        
        self.payInfoStackView = payInfoStackView
    }
    
    private func makePayTypeLabels() {
        let payTypeLabels = makeTwoInfoLabels(leftText: "Тип оплаты",
                                              leftFont: UIFont.init(name: "Rubik-Regular", size: 14),
                                              rightText: "Онлайн",
                                              rightFont: UIFont.init(name: "Rubik-Medium", size: 16),
                                              rightTextAlingment: .right,
                                              rightTextColor: .appColorTextDark,
                                              topOffset: 16.0,
                                              bottomOffset: 8.0)
        
        payInfoStackView.addArrangedSubview(payTypeLabels.0)
        
        self.payTypeLabels = payTypeLabels
    }
    
    private func makePaySumLabels() {
        let paySumLabels = makeTwoInfoLabels(leftText: "3 000 ₽ x 1 месяц",
                                              leftFont: UIFont.init(name: "Rubik-Regular", size: 14),
                                              rightText: "3 000 ₽",
                                              rightFont: UIFont.init(name: "Rubik-Medium", size: 16),
                                              rightTextAlingment: .right,
                                              rightTextColor: .appColorTextDark,
                                              topOffset: 16.0,
                                              bottomOffset: 8.0)
        
        payInfoStackView.addArrangedSubview(paySumLabels.0)
        
        self.paySumLabels = paySumLabels
    }
    
    private func makePayOverallLabels() {
        let payOverallLabels = makeTwoInfoLabels(leftText: setLocale(name: "TOTAL"),
                                              leftFont: UIFont.init(name: "Rubik-Medium", size: 20),
                                              rightText: "3 000 ₽",
                                              rightFont: UIFont.init(name: "Rubik-Medium", size: 16),
                                              rightTextAlingment: .right,
                                              rightTextColor: .appColorTextDark,
                                              topOffset: 16.0,
                                              bottomOffset: 8.0)
        
        payInfoStackView.addArrangedSubview(payOverallLabels.0)
        
        self.payOverallLabels = payOverallLabels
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
    
    private func addSeparatorLine(below siblingView: UIView, offset: CGFloat = 12, changeRoot: UIView? = nil) {
        let separator = UIView()
        separator.backgroundColor = .appColorLightGrey
        
        if let changeRoot = changeRoot {
            changeRoot.addSubview(separator)
            
            separator.snp.makeConstraints { make in
                make.top.equalTo(siblingView.snp.bottom).offset(offset)
                make.leading.equalTo(changeRoot)
                make.trailing.equalTo(changeRoot)
                make.height.equalTo(0.6)
            }
        } else {
            contentView.addSubview(separator)
            
            separator.snp.makeConstraints { make in
                make.top.equalTo(siblingView.snp.bottom).offset(offset)
                make.leading.equalTo(contentView)
                make.trailing.equalTo(contentView)
                make.height.equalTo(0.6)
            }
        }
    }
}
