//
//  VelosharingItemDetailVC.swift
//  client
//
//  Created by Ualikhan Sabden on 22.09.2024.
//


import UIKit
import ProgressHUD
import SnapKit

class VelosharingItemDetailVC: UIViewController {
    
    let ACTIVITY_NAME = "VelosharingItemDetailVC"
    
    private weak var nBarView: NavBarView!
    
    private weak var scrollView: UIScrollView!
    private weak var contentView: UIView!
    
    private weak var itemImageView: UIImageView!
    private weak var itemNameLabel: UILabel!
    private weak var itemPriceLabel: UILabel!
    private weak var eBikeView: UIView!
    private weak var stockContainer: UIView!
    private weak var stockLabel: UILabel!
    private weak var descriptionTitleLabel: UILabel!
    private weak var descriptionLabel: UILabel!
    private weak var generalInfoTitleLabel: UILabel!
    private weak var generalInfoTableView: UITableView!
    private weak var rentButton: UIButton!
    
    private var product: VelosharingProduct
    private var detailProduct: VelosharingDetail?
    
    init(product: VelosharingProduct) {
        self.product = product
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUIForView()
        getData()
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleSelectMap))
        stockContainer.addGestureRecognizer(tapGesture)
        rentButton.addAction { [weak self] in
            ProgressHUD.show()
            
            guard let self = self else { return }
            let profile = Profile()
            let cabinet_token = profile.getCabinetToken()
            if cabinet_token == "" {
                DispatchQueue.main.async(execute: {
                    let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "GuestVC") as! GuestViewController
                    self.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
                return
            }
            profile.getProfilePersonalDataFromServer(
                activity: self,
                params: "",
                success: { personal_data in
                    if let velosharingData = personal_data["velosharing"] as? [String: Any], let verification = velosharingData["verification"] as? String {
                        switch verification {
                        case "passed":
                            DispatchQueue.main.async {
                                guard let detailProduct = self.detailProduct else { return }
                                let vc = VelosharingRentPageVC(detailProduct: detailProduct)
                                vc.modalPresentationStyle = .overFullScreen 
                                self.present(vc, animated: true)
                            }
                            break
                        case "pending":
                            self.showErrorAlert(error: setLocale(name: "VERIFICATION_PENDING_TEXT"))
                            return
                        case "failed":
                            DispatchQueue.main.async {
                                let vc = VerificationPageVC()
                                vc.modalPresentationStyle = .fullScreen
                                self.present(vc, animated: true)
                            }
                            
                            NotificationCenter.default.addObserver(self, selector: #selector(self.handleOpenProfilePersonalPage), name: NSNotification.Name(BROADCAST_OPEN_PROFILE_PERSONAL_PAGE), object: nil)
                            return
                        default:
                            DispatchQueue.main.async {
                                let vc = VerificationPageVC()
                                vc.modalPresentationStyle = .fullScreen
                                self.present(vc, animated: true)
                            }
                            
                            NotificationCenter.default.addObserver(self, selector: #selector(self.handleOpenProfilePersonalPage), name: NSNotification.Name(BROADCAST_OPEN_PROFILE_PERSONAL_PAGE), object: nil)
                            return
                        }
                    }
                }, error: {error in
                    DispatchQueue.main.async(execute: {
                        self.showErrorAlert(error: error)
                    })
                }
            )
            
            
        }
        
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
    
    @objc func handleOpenProfilePersonalPage() {
        DispatchQueue.main.async(execute: {
            let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "ProfilePersonalDataVC") as! ProfilePersonalDataViewController
            vc.modalPresentationStyle = .overFullScreen
            self.present(
                vc,
                animated: true
            )
        })
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.isNavigationBarHidden = true
    }
    
    
    @objc private func handleSelectMap() {
        if let velosharingItemMapVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "VelosharingItemMapVC") as? VelosharingItemMapVC {
            velosharingItemMapVC.id = self.product.id
            velosharingItemMapVC.modalPresentationStyle = .fullScreen
            self.present(velosharingItemMapVC, animated: true)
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
    
}
extension VelosharingItemDetailVC {
    private func getData() {
        let velosharing = Velosharing()
        velosharing.getVelosharingProductDetailFromServer(activity: self,
                                                          id: String(product.id),
                                                          params: "") { [weak self] detail in
            guard let self = self else { return }
            self.detailProduct = VelosharingDetail(dictionary: detail)
            
            DispatchQueue.main.async {
                self.setupData()
            }
        } error: { [weak self] error in
            guard let self = self else { return }
            self.showErrorAlert(error: error)
        }

    }
    
    private func setupData() {
        guard let product = detailProduct else { return }
        itemNameLabel.text = product.name
        itemPriceLabel.text = product.price
        
        descriptionLabel.text = product.desc
        generalInfoTableView.isHidden = product.params.count == 0
        
        let fullText = setLocale(name: "IN_WAREHOUSES_YOUR_CITY").replacingOccurrences(of: "{number}", with:  String(product.quantity))
        let attributedString = NSMutableAttributedString(string: fullText)
        
        // Диапазон числа 23
        let range = (fullText as NSString).range(of:  String(product.quantity))
        
        // Применяем атрибуты к числу 23
        attributedString.addAttributes([
            NSAttributedString.Key.foregroundColor: UIColor.appColorGreen,  // Цвет числа
            NSAttributedString.Key.font: UIFont.init(name: "Rubik-Regular", size: 14)!  // Шрифт
        ], range: range)
        
        stockLabel.attributedText = attributedString
        
        eBikeView.isHidden = (product.tag.name == "")
        
        itemImageView.downloaded(from: product.images.first ?? "", contentMode: .scaleAspectFit, no_photo: "no_photo_offer.png")
        
        generalInfoTableView.reloadData()
    }
    
}
//UI
extension VelosharingItemDetailVC {
    
    private func setupUIForView() {
        view.backgroundColor = .appColorWhite
        makeNavBarView()
        makeRentButton()
        makeScrollView()
        makeItemImageView()
        makeItemNameLabel()
        makeItemPriceLabel()
        makeEBikeView()
        makeStockLabel()
        makeDescriptionTitleLabel()
        makeDescriptionLabel()
        makeGeneralInfoTitleLabel()
        makeGeneralInfoTableView()
    }
    
    private func makeNavBarView() {
        let nBarView = NavBarView(
            title: "",
            leftImage: .iconArrowLeftBlackMini,
            rightImage: .shareIconBlack)
        
        view.addSubview(nBarView)
        
        nBarView.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(56)
        }
        nBarView.left = { [weak self] in
            self?.navigationController?.dismiss(animated: true)
        }
        
        nBarView.right = { [weak self] in
            if let shareLink = self?.detailProduct?.share_link {
                let items = [shareLink]
                let activity = UIActivityViewController(activityItems: items, applicationActivities: nil)
                self?.present(activity, animated: true, completion: nil)
            }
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
        rentButton.setTitle(setLocale(name: "TO_A_RENT"), for: .normal)
        rentButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 14)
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
    
    private func makeItemImageView() {
        let itemImageView = UIImageView()
        itemImageView.contentMode = .scaleAspectFit
//        itemImageView.image = .checkmark
        contentView.addSubview(itemImageView)
        
        itemImageView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(16)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(300)
        }
        
        self.itemImageView = itemImageView
    }
    
    private func makeItemNameLabel() {
        let itemNameLabel = UILabel()
        itemNameLabel.font = UIFont.init(name: "Rubik-Medium", size: 20)
        itemNameLabel.textColor = .appColorTextDark
        itemNameLabel.numberOfLines = 2
        itemNameLabel.text = "Горный велосипед Stels Navigator 920 md 29"
        contentView.addSubview(itemNameLabel)
        
        itemNameLabel.snp.makeConstraints {
            $0.top.equalTo(itemImageView.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview()
        }
        
        addSeparatorLine(below: itemNameLabel)
        
        self.itemNameLabel = itemNameLabel
        
    }
    
    private func makeItemPriceLabel() {
        let itemPriceLabel = UILabel()
        itemPriceLabel.font = UIFont.init(name: "Rubik-Medium", size: 16)
        itemPriceLabel.textColor = .appColorTextDark
        itemPriceLabel.text = "3 000 ₽/мес."
        contentView.addSubview(itemPriceLabel)
        
        itemPriceLabel.snp.makeConstraints {
            $0.top.equalTo(itemNameLabel.snp.bottom).offset(24)
            $0.leading.trailing.equalToSuperview()
        }
        
        
        self.itemPriceLabel = itemPriceLabel
    }
    
    private func makeEBikeView() {
        let eBikeView = UIView()
        eBikeView.backgroundColor = .appColorOrange
        eBikeView.layer.cornerRadius = 12
        
        contentView.addSubview(eBikeView)
        eBikeView.snp.makeConstraints {
            $0.top.bottom.equalTo(itemPriceLabel)
            $0.trailing.equalToSuperview()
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
    
    private func makeStockLabel() {
        let stockContainer = UIView()
        stockContainer.backgroundColor = .appColorBack
        stockContainer.layer.cornerRadius = 12
        stockContainer.layer.borderWidth = 0.4
        stockContainer.layer.borderColor = UIColor.appColorLightGrey.cgColor
        stockContainer.isUserInteractionEnabled = true
        view.addSubview(stockContainer)
        
        stockContainer.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.top.equalTo(itemPriceLabel.snp.bottom).offset(16)
        }
        
        self.stockContainer = stockContainer
        
        // Замена {number} на "23" в строке
        let fullText = setLocale(name: "IN_WAREHOUSES_YOUR_CITY").replacingOccurrences(of: "{number}", with: "23")
        let attributedString = NSMutableAttributedString(string: fullText)
        
        // Диапазон числа 23
        let range = (fullText as NSString).range(of: "23")
        
        // Применяем атрибуты к числу 23
        attributedString.addAttributes([
            NSAttributedString.Key.foregroundColor: UIColor.appColorGreen,  // Цвет числа
            NSAttributedString.Key.font: UIFont.init(name: "Rubik-Regular", size: 14)!  // Шрифт
        ], range: range)
        
        let stockLabel = UILabel()
        stockLabel.textColor = .appColorTextDark
        stockLabel.attributedText = attributedString
        stockLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        
        stockContainer.addSubview(stockLabel)
        
        stockLabel.snp.makeConstraints {
            $0.top.bottom.equalToSuperview().inset(12)
            $0.leading.equalToSuperview().offset(12)
            $0.trailing.equalToSuperview().offset(-44)
            $0.centerY.equalTo(stockContainer)
        }
        
        // Добавляем стрелку справа
        let stockIcon = UIImageView()
        stockIcon.image = .iconArrowLeftBlack.withHorizontallyFlippedOrientation()
        stockIcon.contentMode = .scaleAspectFit
        
        stockContainer.addSubview(stockIcon)
        
        stockIcon.snp.makeConstraints {
            $0.trailing.equalTo(stockContainer).inset(12)
            $0.centerY.equalTo(stockContainer)
            $0.width.height.equalTo(16)
        }
        
        self.stockLabel = stockLabel
        
    }
    
    private func makeDescriptionTitleLabel() {
        let descriptionTitleLabel = UILabel()
        descriptionTitleLabel.font = UIFont.init(name: "Rubik-Medium", size: 16)
        descriptionTitleLabel.textColor = .appColorTextDark
        descriptionTitleLabel.text = setLocale(name: "DESCRIPTION")
        
        contentView.addSubview(descriptionTitleLabel)
        
        descriptionTitleLabel.snp.makeConstraints {
            $0.top.equalTo(stockLabel.snp.bottom).offset(28)
            $0.leading.trailing.equalToSuperview()
        }
        
        self.descriptionTitleLabel = descriptionTitleLabel
    }
    
    private func makeDescriptionLabel() {
        let descriptionLabel = UILabel()
        descriptionLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        descriptionLabel.textColor = .appColorTextMiddle
        descriptionLabel.text = "Что мы о них знаем? Они хрустящие. Они бодряще острые. Они сочные и ароматные. Они просто легендарные! Они - это острые куриные Крылышки от Kfc. Закажите 3, 5 или 8 Острых Крылышек от Kfc в невероятно вкусной, острой, хрустящей панировке от Полковника Сандерса с добавлением 11 трав и специй."
        descriptionLabel.numberOfLines = 0
        
        contentView.addSubview(descriptionLabel)
        
        descriptionLabel.snp.makeConstraints {
            $0.top.equalTo(descriptionTitleLabel.snp.bottom).offset(8)
            $0.leading.trailing.equalToSuperview()
        }
        
        self.descriptionLabel = descriptionLabel
    }
    
    private func makeGeneralInfoTitleLabel() {
        let generalInfoTitleLabel = UILabel()
        generalInfoTitleLabel.font = UIFont.init(name: "Rubik-Medium", size: 16)
        generalInfoTitleLabel.textColor = .appColorTextDark
        generalInfoTitleLabel.text = setLocale(name: "GENERAL_INFORMATION")
        
        contentView.addSubview(generalInfoTitleLabel)
        
        generalInfoTitleLabel.snp.makeConstraints {
            $0.top.equalTo(descriptionLabel.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview()
        }
        
//        addSeparatorLine(below: generalInfoTitleLabel, offset: 8)
        
        self.generalInfoTitleLabel = generalInfoTitleLabel
    }
    
    private func makeGeneralInfoTableView() {
        let generalInfoTableView = UITableView(frame: .zero, style: .plain)
        
        generalInfoTableView.register(VelosharingDetailGeneralInfoCell.self, forCellReuseIdentifier: "VelosharingDetailGeneralInfoCell")
        generalInfoTableView.isScrollEnabled = false
        generalInfoTableView.separatorStyle = .none
        generalInfoTableView.rowHeight = UITableView.automaticDimension
        generalInfoTableView.estimatedRowHeight = 30
        
        generalInfoTableView.dataSource = self
        generalInfoTableView.delegate = self
        
        contentView.addSubview(generalInfoTableView)
        let height: CGFloat = 4 * 30 + 4
        generalInfoTableView.snp.makeConstraints {
            $0.top.equalTo(generalInfoTitleLabel.snp.bottom).offset(10)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(height)
            $0.bottom.equalToSuperview().offset(-16)
        }
        addSeparatorLine(below: generalInfoTableView, offset: 0)
        self.generalInfoTableView = generalInfoTableView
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

extension VelosharingItemDetailVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return detailProduct?.params.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "VelosharingDetailGeneralInfoCell", for: indexPath) as! VelosharingDetailGeneralInfoCell
        if let params = detailProduct?.params, params.count > 0 {
            cell.configure(params[indexPath.item])
        }
        cell.selectionStyle = .none
        return cell
    }
    
    
}


class VelosharingDetailGeneralInfoCell: UITableViewCell {
    weak var nameLabel: UILabel!
    weak var descLabel: UILabel!
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUIForView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    func configure(_ params: VelosharingDetailParams) {
        self.nameLabel.text = params.name
        self.descLabel.text = params.value
    }
}

extension VelosharingDetailGeneralInfoCell {
    func setupUIForView() {
        selectionStyle = .none
        makeSeparatorLine()
        makeNameLabel()
        makeDescLabel()
    }
    private func makeSeparatorLine() {
        let separatorLine = UIView()
        separatorLine.backgroundColor = .appColorLightGrey
        
        contentView.addSubview(separatorLine)
        
        separatorLine.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(0.6)
        }
    }
    private func makeNameLabel() {
        let nameLabel = UILabel()
        nameLabel.font = UIFont.init(name: "Rubik-Regular", size: 12)
        nameLabel.textColor = UIColor.appColorTextDark
        nameLabel.text = "Подшипники:"
        nameLabel.textAlignment = .left
        nameLabel.numberOfLines = 1
        
        contentView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(8)
            make.trailing.equalTo(contentView.center.x).offset(40)
            make.leading.equalToSuperview()
        }
        
        self.nameLabel = nameLabel
    }
    
    private func makeDescLabel() {
        let descLabel = UILabel()
        descLabel.font = UIFont.init(name: "Rubik-Regular", size: 12)
        descLabel.textColor = UIColor.appColorTextMiddle
        descLabel.text = "Подшипники"
        descLabel.textAlignment = .left
        descLabel.numberOfLines = 1
        
        contentView.addSubview(descLabel)
        descLabel.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(8)
            make.leading.equalTo(contentView.center.x).inset(100)
            make.trailing.equalToSuperview()
        }
        
        self.descLabel = descLabel
    }
    
}

//import SwiftUI
//@available(iOS 13.0, *)
//struct VelosharingItemDetailVC_Previews: PreviewProvider {
//    @preconcurrency
//    static var previews: some View {
//        VelosharingItemDetailVC().toPreview()
//    }
//}

