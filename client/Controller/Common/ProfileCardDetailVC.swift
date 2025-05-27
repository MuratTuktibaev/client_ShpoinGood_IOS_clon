//
//  ProfileCardDetailVC.swift
//  client
//
//  Created by Ualikhan Sabden on 06.09.2024.
//

import UIKit
import SnapKit

class ProfileCardDetailVC: UIViewController {
    
    private var cardList: CardsList!
    private let profile = Profile()
    
    private weak var nBarView: NavBarView!
    
    private weak var cardNumberTitleLabel: UILabel!
    private weak var cardNumberTextField: UITextField!
    
    private weak var dateTitleLabel: UILabel!
    private weak var dateTextField: UITextField!
    
    
    private weak var setMainTitleLabel: UILabel!
    private weak var setMainSwitchButton: UISwitch!
    
    private weak var descLabel: UILabel!
    
    private weak var saveButton: UIButton!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationController?.navigationBar.isHidden = true
        
        setupUIForView()
        setupData()
        saveButton.addAction { [weak self] in guard let self = self else { return }
            self.saveAction()
        }
    }
    
    init(cardList: CardsList) {
        self.cardList = cardList
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    private func showConfirmDelete() {
        let alert = UIAlertController(
            title: setLocale(name: "WARNING"),
            message: setLocale(name: "DELETE_CARD_ASK"),
            preferredStyle: .alert
        )
        let cancelAction = UIAlertAction(
            title: setLocale(name: "CANCEL"),
            style: .default,
            handler: nil
        )
        
        let okAction = UIAlertAction(title: "OK", style: .default) { [weak self] _ in guard let self = self else { return }
            self.deleteAction()
        }
        
        alert.addAction(cancelAction)
        alert.addAction(okAction)
        self.present(alert, animated: true, completion: nil)
    }
    
    private func deleteAction() {
        profile.postProfileCardDeleteFromServer(activity: self,
                                                id: cardList.id,
                                                params: "") { [weak self] _ in  guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.navigationController?.popViewController(animated: true)
            }
            
        } error: { [weak self] err in guard let self = self else { return }
            DispatchQueue.main.async { [weak self] in guard let self = self else { return }
                self.showErrorAlert(error: err)
            }
        }
        
    }
    
    private func saveAction() {
        let params: [String: Any] = ["default": setMainSwitchButton.isOn]
        
        profile.postProfileCardChangeFromServer(activity: self,
                                                id: cardList.id,
                                                params: params) { [weak self] _ in  guard let self = self else { return }
            DispatchQueue.main.async {
                self.navigationController?.popViewController(animated: true)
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
}


//MARK: - UI
extension ProfileCardDetailVC {
    
    private func setupUIForView() {
        view.backgroundColor = .appColorWhite
        makeNavBarView()
        makeCardNumberTitleLabel()
        makeCardNumberTextField()
        makeDateTitleLabel()
        makeDateTextField()
        makeSetMainTitleLabel()
        makeSetMainSwitchButton()
        makeDescLabel()
        makeSaveButton()
    }
    
    private func setupData() {
        cardNumberTextField.text = cardList.pan
        dateTextField.text = cardList.exp
        setMainSwitchButton.isOn = cardList.defaultFlag
    }
    
    private func makeNavBarView() {
        let nBarView = NavBarView(
            title: setLocale(name: "CHANGE_CARD"),
            leftImage: .iconArrowLeftBlackMini,
            rightImage: .basketDeleteIcon)
        
        view.addSubview(nBarView)
        
        nBarView.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(56)
        }
        nBarView.left = { [weak self] in
            self?.dismiss(animated: true)
        }
        
        nBarView.right = { [weak self] in
            self?.showConfirmDelete()
        }
        
        self.nBarView = nBarView
    }
    
    private func makeCardNumberTitleLabel() {
        let cardNumberTitleLabel = UILabel()
        cardNumberTitleLabel.font = UIFont.init(name: "Rubik-Regular", size: 12)
        cardNumberTitleLabel.textColor = UIColor.appColorTextDark
        cardNumberTitleLabel.text = setLocale(name: "CARD_NUMBER")
        cardNumberTitleLabel.textAlignment = .left
        
        view.addSubview(cardNumberTitleLabel)
        cardNumberTitleLabel.snp.makeConstraints { make in
            make.top.equalTo(nBarView.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        self.cardNumberTitleLabel = cardNumberTitleLabel
    }
    
    private func makeCardNumberTextField() {
        let cardNumberTextField = UITextField()
        cardNumberTextField.backgroundColor = UIColor.appColorBack
        cardNumberTextField.layer.cornerRadius = 12
        cardNumberTextField.layer.borderColor = UIColor.appColorGrey.cgColor
        cardNumberTextField.layer.borderWidth = 0.5
        cardNumberTextField.clipsToBounds = true
        
        cardNumberTextField.placeholder = setLocale(name: "ENTER_VALUE")
        cardNumberTextField.font = UIFont.init(name: "Rubik-Regular", size: 16)
        cardNumberTextField.setLeftPaddingPoints(16)
        
        cardNumberTextField.isEnabled = false
        
        view.addSubview(cardNumberTextField)
        cardNumberTextField.snp.makeConstraints {
            $0.top.equalTo(cardNumberTitleLabel.snp.bottom).offset(8)
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.height.equalTo(40)
        }
        
        self.cardNumberTextField = cardNumberTextField
    }
    
    private func makeDateTitleLabel() {
        let dateTitleLabel = UILabel()
        dateTitleLabel.font = UIFont.init(name: "Rubik-Regular", size: 12)
        dateTitleLabel.textColor = UIColor.appColorTextDark
        dateTitleLabel.text = setLocale(name: "ACTIVE_PERIOD")
        dateTitleLabel.textAlignment = .left
        
        view.addSubview(dateTitleLabel)
        dateTitleLabel.snp.makeConstraints { make in
            make.top.equalTo(cardNumberTextField.snp.bottom).offset(24)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        self.cardNumberTitleLabel = dateTitleLabel
    }
    
    private func makeDateTextField() {
        let dateTextField = UITextField()
        dateTextField.backgroundColor = UIColor.appColorBack
        dateTextField.layer.cornerRadius = 12
        dateTextField.layer.borderColor = UIColor.appColorGrey.cgColor
        dateTextField.layer.borderWidth = 0.5
        dateTextField.clipsToBounds = true
        
        dateTextField.placeholder = setLocale(name: "ENTER_VALUE")
        dateTextField.font = UIFont.init(name: "Rubik-Regular", size: 16)
        dateTextField.setLeftPaddingPoints(16)
        
        dateTextField.isEnabled = false
        
        view.addSubview(dateTextField)
        dateTextField.snp.makeConstraints {
            $0.top.equalTo(cardNumberTitleLabel.snp.bottom).offset(8)
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.height.equalTo(40)
        }
        
        self.dateTextField = dateTextField
    }
    
    private func makeSetMainTitleLabel() {
        let dateTitleLabel = UILabel()
        dateTitleLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        dateTitleLabel.textColor = UIColor.appColorTextDark
        dateTitleLabel.text = setLocale(name: "SET_CARD_DEFAULT")
        dateTitleLabel.textAlignment = .left
        
        view.addSubview(dateTitleLabel)
        dateTitleLabel.snp.makeConstraints { make in
            make.top.equalTo(dateTextField.snp.bottom).offset(22)
            make.leading.equalToSuperview().inset(20)
        }
        
        self.dateTitleLabel = dateTitleLabel
    }
    
    private func makeSetMainSwitchButton() {
        let setMainSwitchButton = UISwitch()
        setMainSwitchButton.isOn = true
        setMainSwitchButton.onTintColor = UIColor.appColorPurple
        
        view.addSubview(setMainSwitchButton)
        setMainSwitchButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(20)
            make.centerY.equalTo(dateTitleLabel.snp.centerY)
        }
        
        self.setMainSwitchButton = setMainSwitchButton
    }
    
    private func makeDescLabel() {
        let descLabel = UILabel()
        descLabel.font = UIFont.init(name: "Rubik-Regular", size: 12)
        descLabel.textColor = UIColor.appColorTextMiddle
        descLabel.text = setLocale(name: "SAVE_CARD_DESC")
        descLabel.textAlignment = .left
        descLabel.numberOfLines = 0
        
        view.addSubview(descLabel)
        descLabel.snp.makeConstraints { make in
            make.top.equalTo(setMainSwitchButton.snp.bottom).offset(5)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        self.descLabel = descLabel
    }
    
    private func makeSaveButton() {
        let saveButton = UIButton()
        saveButton.setTitleColor(UIColor.appColorWhite, for: .normal)
        saveButton.setTitle(setLocale(name: "SAVE"), for: .normal)
        saveButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 16)
        saveButton.backgroundColor = .appColorPurple
        saveButton.clipsToBounds = true
        saveButton.layer.cornerRadius = 12
        
        view.addSubview(saveButton)
        saveButton.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(16)
            $0.height.equalTo(50)
        }
        
        self.saveButton = saveButton
    }
    
}
