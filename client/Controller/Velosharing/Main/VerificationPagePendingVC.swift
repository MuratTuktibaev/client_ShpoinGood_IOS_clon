//
//  VerificationPagePendingVC.swift
//  client
//
//  Created by Ualikhan Sabden on 12.10.2024.
//

import UIKit
import SnapKit

struct VerifcationStatusData {
    var verification: String
    var can_cancel: Bool
    var can_verified: Bool
    
    init(_ dict: [String: Any]) {
        self.verification = dict["verification"] as? String ?? ""
        self.can_cancel = dict["can_cancel"] as? Bool ?? false
        self.can_verified = dict["can_verified"] as? Bool ?? false
    }
    
    func getImage() -> UIImage {
        switch verification {
        case "passed":
            return UIImage(resource: .verPendingSuccess)
        default:
            return UIImage(resource: .verPendingWait)
        }
    }
    
    func getImageSize() -> CGSize {
        switch verification {
        case "passed":
            return .init(width: 290.0, height: 185.0)
        default:
            return .init(width: 290.0, height: 290.0)
        }
    }
    
    func getText() -> String {
        switch verification {
        case "passed":
            return setLocale(name: "IDENTITY_VERIFICATION_SUCCESS")
        default:
            return setLocale(name: "CHECKING_DETAILS_WAIT")
        }
    }
    
}


class VerificationPagePendingVC: UIViewController {
    
    private weak var nBarView: NavBarView!
    private weak var welcomeImageView: UIImageView!
    private weak var welcomeLabel: UILabel!
    
    private weak var continueButton: UIButton!
    private weak var cancelButton: UIButton!
    var data: VerifcationStatusData
    
    init(data: [String: Any]) {
        self.data = VerifcationStatusData(data)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUIForView()
        cancelButton.addAction { [weak self] in
            self?.dismiss(animated: true)
        }
        
        continueButton.addAction { [weak self] in
            self?.disableVerification()
        }
    }
    
    private func disableVerification() {
        let alert = UIAlertController(
            title: setLocale(name: "WARNING"),
            message: setLocale(name: "IDENTITY_VERIFICATION_OFF_DESC"),
            preferredStyle: .alert
        )
        let okAction = UIAlertAction(
            title: "OK",
            style: .default) { [weak self] _ in
                self?.postDisableVerification()
            }
        let cancelAction = UIAlertAction(
            title: setLocale(name: "TO_CANCEL"),
            style: .default,
            handler: nil
        )
        alert.addAction(okAction)
        alert.addAction(cancelAction)
        self.present(alert, animated: true, completion: nil)
    }
    
    private func postDisableVerification() {
        
        let verification = VelosharingVerification()
        verification.postCancelFromServer(activity: self,
                                          params: "") {  [weak self] detail in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.dismiss(animated: true)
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
    
}

//UI
extension VerificationPagePendingVC {
    private func setupUIForView() {
        view.backgroundColor = .appColorWhite
        makeNavBarView()
        
        makeCancelButton()
        makeContinueButton()
        
        makeWelcomeImageView()
        makeWelcomeLabel()
    }
    
    private func makeNavBarView() {
        let nBarView = NavBarView(
            title: setLocale(name: "IDENTITY_VERIFICATION"),
            leftImage: .iconArrowLeftBlackMini,
            rightImage: nil)
        
        view.addSubview(nBarView)
        
        nBarView.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(56)
        }
        
        nBarView.left = { [weak self] in
            guard let self = self else { return }
            self.dismiss(animated: true)
        }
        
        self.nBarView = nBarView
    }
    
    private func makeCancelButton() {
        let cancelButton = UIButton()
        cancelButton.setTitleColor(UIColor.appColorTextMiddle, for: .normal)
        cancelButton.setTitle(setLocale(name: "BACK"), for: .normal)
        cancelButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 16)
        cancelButton.backgroundColor = .clear
        cancelButton.clipsToBounds = true
        cancelButton.layer.cornerRadius = 12
        cancelButton.layer.borderColor = UIColor.appColorPurple.cgColor
        cancelButton.layer.borderWidth = 1
        
        view.addSubview(cancelButton)
        cancelButton.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(16)
            $0.height.equalTo(51)
        }
        
        self.cancelButton = cancelButton
    }
    
    private func makeContinueButton() {
        let continueButton = UIButton()
        continueButton.setTitleColor(UIColor.appColorWhite, for: .normal)
        
        continueButton.setTitle(setLocale(name: "IDENTITY_VERIFICATION_OFF"), for: .normal)
            
        continueButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 16)
        continueButton.backgroundColor = .appColorPurple
        continueButton.clipsToBounds = true
        continueButton.layer.cornerRadius = 12
        
        if data.verification == "passed" {
            continueButton.isHidden = false
        } else {
            continueButton.isHidden = true
        }
        
        view.addSubview(continueButton)
        continueButton.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalTo(cancelButton.snp.top).offset(-8)
            $0.height.equalTo(51)
        }
        
        self.continueButton = continueButton
    }
    
    private func makeWelcomeImageView() {
        let welcomeImageView = UIImageView()
        welcomeImageView.contentMode = .scaleAspectFit
        welcomeImageView.image = data.getImage()
        
        view.addSubview(welcomeImageView)
        
        welcomeImageView.snp.makeConstraints {
            $0.top.equalTo(nBarView.snp.bottom).offset(140)
            $0.centerX.equalToSuperview()
            $0.size.equalTo(data.getImageSize())
        }
        
        self.welcomeImageView = welcomeImageView
    }
    
    private func makeWelcomeLabel() {
        let welcomeLabel = UILabel()
        welcomeLabel.font = UIFont.init(name: "Rubik-Medium", size: 16)
        welcomeLabel.textColor = .appColorTextDark
        welcomeLabel.numberOfLines = 0
        welcomeLabel.textAlignment = .center
        welcomeLabel.text = data.getText()
        
        view.addSubview(welcomeLabel)
        
        welcomeLabel.snp.makeConstraints {
            $0.top.equalTo(welcomeImageView.snp.bottom).offset(25)
            $0.leading.trailing.equalToSuperview().inset(20)
        }
        
        self.welcomeLabel = welcomeLabel
    }
}
