//
//  BecomePartnerVC.swift
//  client
//
//  Created by Ualikhan Sabden on 10.07.2024.
//

import UIKit
import SnapKit

class BecomePartnerVC: UIViewController {
    
    private weak var nBarView: NavBarView!
    
    private weak var imageView: UIImageView!
    private weak var titleLabel: UILabel!
    private weak var subTitleLabel: UILabel!
    private weak var emailTextField: UITextField!
    
    private weak var sendButton: UIButton!
    
    private weak var successView: UIView!
    private weak var successTitleLabel: UILabel!
    private weak var successSubTitleLabel: UILabel!
    private weak var nextButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUIForView()
        
        sendButton.addAction { [weak self] in
            self?.sendEmail()
        }
        
        nextButton.addAction { [weak self] in
            self?.dismiss(animated: true)
        }
    }
    
    private func sendEmail() {
        guard let email = emailTextField.text, email.count > 0, email.isValidEmail else {
            if !(emailTextField.text ?? "").isValidEmail {
                showErrorAlert(error: setLocale(name: "INVALID_EMAIL"))
            } else {
                showErrorAlert(error: setLocale(name: "EMPTY_EMAIL"))
            }
            return
        }
        
        let autoPartner = AutoPartner()
        var params = [String: Any]()
        params["email"] = email
        
        autoPartner.getAutoPartnerFromServer(activity: self,
                                             params: params) { [weak self] success in
            DispatchQueue.main.async {
                self?.successView.isHidden = false
            }
        } error: { [weak self] error_text in
            DispatchQueue.main.async {
                self?.showErrorAlert(error: error_text)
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
extension BecomePartnerVC {
    
    private func setupUIForView() {
        view.backgroundColor = .appColorWhite
        makeNavBarView()
        makeImageView()
        makeTitleLabel()
        makeSubTitleLabel()
        makeEmailTextField()
        makeSendButton()
        
        makeSuccessView()
        makeSuccessTitleLabel()
        makeSuccessSubTitleLabel()
        makeNextButton()
    }
    
    private func makeNavBarView() {
        let nBarView = NavBarView(
            title: setLocale(name: "BECOME_PARTNER"),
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
    
    private func makeImageView() {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.masksToBounds = true
        imageView.image = UIImage(resource: .becamePartner)
        
        view.addSubview(imageView)
        imageView.snp.makeConstraints {
            $0.top.equalTo(nBarView.snp.bottom).offset(58)
            $0.leading.trailing.equalToSuperview().inset(27)
            $0.size.equalTo(view.frame.width - 27 * 2)
        }
        
        self.imageView = imageView
    }
    
    private func makeTitleLabel() {
        let titleLabel = UILabel()
        titleLabel.font = UIFont.init(name: "Rubik-Medium", size: 16)
        titleLabel.textColor = UIColor.appColorTextDark
        titleLabel.text = setLocale(name: "BE_PARTNER_TITLE")
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        
        view.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(imageView.snp.bottom).offset(50)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        self.titleLabel = titleLabel
    }
    
    private func makeSubTitleLabel() {
        let subTitleLabel = UILabel()
        subTitleLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        subTitleLabel.textColor = UIColor.appColorTextMiddle
        subTitleLabel.text = setLocale(name: "BE_PARTNER_DESC")
        subTitleLabel.textAlignment = .center
        subTitleLabel.numberOfLines = 0
        
        view.addSubview(subTitleLabel)
        subTitleLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        self.subTitleLabel = subTitleLabel
    }
    
    private func makeEmailTextField() {
        let emailTextField = UITextField()
        emailTextField.backgroundColor = UIColor.appColorBack
        emailTextField.layer.cornerRadius = 12
        emailTextField.layer.borderColor = UIColor.appColorGrey.cgColor
        emailTextField.layer.borderWidth = 0.5
        emailTextField.clipsToBounds = true
        
        emailTextField.placeholder = setLocale(name: "YOUR_EMAIL")
        emailTextField.font =  UIFont.init(name: "Rubik-Regular", size: 16)
        emailTextField.setLeftPaddingPoints(16)
        
        view.addSubview(emailTextField)
        emailTextField.snp.makeConstraints {
            $0.top.equalTo(subTitleLabel.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.height.equalTo(40)
        }
        
        self.emailTextField = emailTextField
    }
    
    private func makeSendButton() {
        let sendButton = UIButton()
        sendButton.setTitleColor(UIColor.appColorWhite, for: .normal)
        sendButton.setTitle(setLocale(name: "SEND_DATA_FOR_ENTER"), for: .normal)
        sendButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 16)
        sendButton.backgroundColor = .appColorPurple
        sendButton.clipsToBounds = true
        sendButton.layer.cornerRadius = 12
        
        view.addSubview(sendButton)
        sendButton.snp.makeConstraints {
            $0.top.greaterThanOrEqualTo(emailTextField.snp.bottom).offset(30)
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(16)
            $0.height.equalTo(50)
        }
        
        self.sendButton = sendButton
    }
    
    
    
    private func makeSuccessView() {
        let successView = UIView()
        successView.backgroundColor = .appColorWhite
        successView.translatesAutoresizingMaskIntoConstraints = false
        successView.isHidden = true
        view.addSubview(successView)
        successView.snp.makeConstraints { make in
            make.top.equalTo(nBarView.snp.bottom)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        self.successView = successView
    }
    
    private func makeSuccessTitleLabel() {
        let successTitleLabel = UILabel()
        successTitleLabel.font = UIFont.init(name: "Rubik-Medium", size: 20)
        successTitleLabel.textColor = UIColor.appColorTextDark
        successTitleLabel.text = setLocale(name: "SUCCESSFULLY")
        successTitleLabel.textAlignment = .center
        successTitleLabel.numberOfLines = 0
        successView.addSubview(successTitleLabel)
        successTitleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(230)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        self.successTitleLabel = successTitleLabel
    }
    
    private func makeSuccessSubTitleLabel() {
        let successSubTitleLabel = UILabel()
        successSubTitleLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        successSubTitleLabel.textColor = UIColor.appColorTextMiddle
        successSubTitleLabel.text = setLocale(name: "SUCCESSFULLY_DESC")
        successSubTitleLabel.textAlignment = .center
        successSubTitleLabel.numberOfLines = 0
        
        successView.addSubview(successSubTitleLabel)
        successSubTitleLabel.snp.makeConstraints { make in
            make.top.equalTo(successTitleLabel.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        self.successSubTitleLabel = successSubTitleLabel
    }
    
    private func makeNextButton() {
        let nextButton = UIButton()
        nextButton.setTitleColor(UIColor.appColorWhite, for: .normal)
        nextButton.setTitle(setLocale(name: "EXCELLENT"), for: .normal)
        nextButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 16)
        nextButton.backgroundColor = .appColorPurple
        nextButton.clipsToBounds = true
        nextButton.layer.cornerRadius = 12
        
        successView.addSubview(nextButton)
        nextButton.snp.makeConstraints {
            $0.top.greaterThanOrEqualTo(successTitleLabel.snp.bottom).offset(30)
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(16)
            $0.height.equalTo(50)
        }
        
        self.nextButton = nextButton
    }
    
}

extension String {
    var isValidEmail: Bool {
        let dataDetector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
        let firstMatch = dataDetector?.firstMatch(in: self, options: NSRegularExpression.MatchingOptions.reportCompletion, range: NSRange(location: 0, length: count))
        return (firstMatch?.range.location != NSNotFound && firstMatch?.url?.scheme == "mailto")
    }
}
