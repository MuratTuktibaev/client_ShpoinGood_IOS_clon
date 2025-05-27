//
//  ProfileSavingCardsVC.swift
//  client
//
//  Created by Ualikhan Sabden on 05.09.2024.
//

import UIKit
import SnapKit

struct CardsData {
    var name: String = ""
    var payment_url: String = ""
    var payment_success: String = ""
    var payment_failure: String = ""
    var payment_instructions: String = ""
    
    init(dict: [String: Any]) {
        self.name = dict["name"] as? String ?? ""
        self.payment_url = dict["payment_url"] as? String ?? ""
        self.payment_success = dict["payment_success"] as? String ?? ""
        self.payment_failure = dict["payment_failure"] as? String ?? ""
        self.payment_instructions = dict["payment_instructions"] as? String ?? ""
    }
}

struct CardsList {
    var id: Int = 0
    var vendor_id: String = ""
    var pan: String = ""
    var exp: String = ""
    var defaultFlag: Bool = false
    var logo: String = ""
    
    init(dict: [String: Any]) {
        self.id = dict["id"] as? Int ?? 0
        self.vendor_id = dict["vendor_id"] as? String ?? ""
        self.pan = dict["pan"] as? String ?? ""
        self.exp = dict["exp"] as? String ?? ""
        self.defaultFlag = dict["default"] as? Bool ?? false
        self.logo = dict["logo"] as? String ?? ""
    }
}

class ProfileSavingCardsVC: UIViewController {
    
    private weak var nBarView: NavBarView!
    private weak var collectionView: UICollectionView!
    
    private weak var addNewButton: UIButton!
    let profile = Profile()
    
    var newCardsData = [CardsData]()
    var cardsList = [CardsList]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationController?.navigationBar.isHidden = true
        
        setupUIForView()
        
        addNewButton.addAction { [weak self] in
            guard
            let self = self else { return }
            self.profile.postProfileCardAddFromServer(activity: self, params: "") { res in
                self.newCardsData = res.map { CardsData(dict: $0) }
                DispatchQueue.main.async { [weak self] in guard let self = self else { return }
                    self.showAddCardsBottomSheetVC(self.newCardsData)
                }
            } error: { [weak self] err in guard let self = self else { return }
                DispatchQueue.main.async { [weak self] in guard let self = self else { return }
                    self.showErrorAlert(error: err)
                }
            }

        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        profile.getProfileCardsFromServer(activity: self,
                                          params: "") { [weak self] res in
            guard let self = self else { return }
            self.cardsList = res.map { CardsList(dict: $0) }
            
            DispatchQueue.main.async { [weak self] in guard let self = self else { return }
                self.collectionView.reloadData()
            }
        } error: { [weak self] err in guard let self = self else { return }
            DispatchQueue.main.async { [weak self] in guard let self = self else { return }
                self.showErrorAlert(error: err)
            }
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
    
    func showCardDetailPage(_ cardsList: CardsList) {
        let vc = ProfileCardDetailVC(cardList: cardsList)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func showAddCardsBottomSheetVC(_ cardsData: [CardsData]) {
        let vc = AddCardsBottomSheetVC(cardsData)
        self.presentPanModal(vc)
    }
}

extension ProfileSavingCardsVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return cardsList.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ProfileSavingCardsCell", for: indexPath) as! ProfileSavingCardsCell
        cell.configure(cardsList[indexPath.item])
        cell.editHandler = { [weak self] cardList in guard let self = self else { return }
            self.showCardDetailPage(cardList)
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let cardList = cardsList[indexPath.item]
        showCardDetailPage(cardList)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return .init(width: collectionView.frame.width - 40, height: 65)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }

}

//UI
extension ProfileSavingCardsVC {
    private func setupUIForView() {
        view.backgroundColor = .appColorWhite
        makeNavBarView()
        makeAddNewButton()
        makeCollectionView()
    }
    
    private func makeNavBarView() {
        let nBarView = NavBarView(
            title: setLocale(name: "SAVED_CARDS"),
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
    
    private func makeAddNewButton() {
        let addNewButton = UIButton()
        addNewButton.setTitleColor(UIColor.appColorWhite, for: .normal)
        addNewButton.setTitle(setLocale(name: "NEW_CARD"), for: .normal)
        addNewButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 16)
        addNewButton.backgroundColor = .appColorPurple
        addNewButton.clipsToBounds = true
        addNewButton.layer.cornerRadius = 12
        
        view.addSubview(addNewButton)
        addNewButton.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(16)
            $0.height.equalTo(50)
        }
        
        self.addNewButton = addNewButton
    }
    
    private func makeCollectionView() {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        
        collectionView.backgroundColor = .appColorWhite
        collectionView.register(ProfileSavingCardsCell.self, forCellWithReuseIdentifier: "ProfileSavingCardsCell")
        
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.contentInset = .init(top: 0, left: 20, bottom: 30, right: 20)
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints {
            $0.top.equalTo(nBarView.snp.bottom)
            $0.leading.trailing.equalToSuperview()
            $0.bottom.equalTo(addNewButton.snp.top).inset(-25)
        }
        
        self.collectionView = collectionView
        
        
    }
}


class ProfileSavingCardsCell: UICollectionViewCell {
    private weak var leftSelectedImageView: UIImageView!
    private weak var cardImageView: UIImageView!
    private weak var nameLabel: UILabel!
    private weak var dateLabel: UILabel!
    private weak var editButton: UIButton!
    private weak var separatorLine: UIView!
    
    var cardList: CardsList?
    var editHandler: ((CardsList) -> ())?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        makeUI()
        editButton.addAction { [weak self] in 
            guard 
                let self = self,
                let cardList = self.cardList
            else { return }
            self.editHandler?(cardList)
        }
    }
    
    func configure(_ cardsList: CardsList) {
        cardList = cardsList
        leftSelectedImageView.isHidden = !cardsList.defaultFlag
        cardImageView.downloaded(from: cardsList.logo, contentMode: .scaleAspectFit, no_photo: "")
        nameLabel.text = cardsList.pan
        dateLabel.text = cardsList.exp
    }
    
    func configure(_ paymentCard: VelosharingHistoryDetail.VelosharingPaymentData.PaymentCard) {
        nameLabel.text = paymentCard.pan
        leftSelectedImageView.isHidden = !paymentCard.isDefault
        cardImageView.downloaded(from: paymentCard.logo, contentMode: .scaleAspectFit, no_photo: "")
        dateLabel.isHidden = true
        editButton.isHidden = true
    }
    
    
    func makeUI() {
        makeLeftSelectedImageView()
        makeCardImageView()
        makeNameLabel()
        makeDateLabel()
        makeEditButton()
        makeSeparatorLine()
    }
    
    private func makeLeftSelectedImageView() {
        let leftSelectedImageView = UIImageView()
        leftSelectedImageView.contentMode = .scaleAspectFit
        leftSelectedImageView.backgroundColor = .clear
        leftSelectedImageView.image = UIImage(resource: .mark)
        contentView.addSubview(leftSelectedImageView)
        leftSelectedImageView.snp.makeConstraints {
            $0.left.centerY.equalToSuperview()
            $0.size.equalTo(24)
        }
        
        self.leftSelectedImageView = leftSelectedImageView
    }
    
    private func makeCardImageView() {
        let cardImageView = UIImageView()
        cardImageView.contentMode = .scaleAspectFit
        cardImageView.backgroundColor = .clear
        cardImageView.image = UIImage(resource: .mark)
        
        contentView.addSubview(cardImageView)
        cardImageView.snp.makeConstraints {
            $0.left.equalTo(leftSelectedImageView.snp.right).offset(16)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(24)
        }
        
        self.cardImageView = cardImageView
    }
    
    private func makeNameLabel() {
        let nameLabel = UILabel()
        nameLabel.font = UIFont.init(name: "Rubik", size: 14)
        nameLabel.textColor = UIColor.appColorTextDark
        nameLabel.text = "MasterCard****4434"
        nameLabel.textAlignment = .left
        
        contentView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { make in
            make.left.equalTo(cardImageView.snp.right).offset(8)
            make.top.equalTo(contentView.snp.top).offset(16)
        }
        
        self.nameLabel = nameLabel
    }
    
    private func makeDateLabel() {
        let dateLabel = UILabel()
        dateLabel.font = UIFont.init(name: "Rubik", size: 12)
        dateLabel.textColor = UIColor.appColorTextMiddle
        dateLabel.text = "01/31"
        dateLabel.textAlignment = .left
        
        contentView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { make in
            make.left.equalTo(nameLabel.snp.left)
            make.top.equalTo(nameLabel.snp.bottom).offset(2)
            make.bottom.equalToSuperview().inset(18.5)
        }
        
        self.dateLabel = dateLabel
    }
    
    private func makeEditButton() {
        let editButton = UIButton()
        editButton.setBackgroundImage(UIImage(resource: .iconEdit), for: .normal)
        editButton.backgroundColor = .clear
        
        contentView.addSubview(editButton)
        editButton.snp.makeConstraints {
            $0.right.centerY.equalToSuperview()
            $0.size.equalTo(24)
        }
        self.editButton = editButton
    }
    
    private func makeSeparatorLine() {
        let separatorLine = UIView()
        separatorLine.backgroundColor = .appColorLightGrey
        
        contentView.addSubview(separatorLine)
        separatorLine.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(0.5)
        }
        
        self.separatorLine = separatorLine
    }
    
    
    
    
    
    deinit { }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
