//
//  TechnicalSupportVC.swift
//  client
//
//  Created by Ualikhan Sabden on 02.06.2025.
//

import UIKit
import SnapKit

class TechnicalSupportVC: UIViewController {
    
    private weak var containerView: UIView!
    private weak var callButton: UIButton!
    private weak var closeButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        makeUIForView()
        
        view.addTapGesture { [weak self] in
            self?.dismiss(animated: true)
        }
        
        callButton.addAction {
            if let phoneURL = URL(string: "tel://88000044008"),
               UIApplication.shared.canOpenURL(phoneURL) {
                UIApplication.shared.open(phoneURL, options: [:], completionHandler: nil)
            } else {
                print("Can't make a phone call on this device")
            }
        }
        
        closeButton.addAction { [weak self] in
            self?.dismiss(animated: true)
        }
    }
    
}

//UI
extension TechnicalSupportVC {
    
    private func makeUIForView() {
        view.backgroundColor = .appColorBlack.withAlphaComponent(0.5)
        
        let containerView = UIView()
        containerView.backgroundColor = .appColorWhite
        containerView.rounded(radius: 12)
        
        view.addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(10)
        }
        
        self.containerView = containerView
        
        
        let nowTechLabel = UILabel()
        nowTechLabel.text = "Сейчас в YaBerry ведутся технические работы"
        nowTechLabel.textAlignment = .center
        nowTechLabel.font = UIFont.init(name: "Rubik-Medium", size: 20)
        nowTechLabel.textColor = .appColorBlack
        nowTechLabel.numberOfLines = 0
        
        containerView.addSubview(nowTechLabel)
        nowTechLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(36)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        let callLabel = UILabel()
        callLabel.text = "Если у вас что-то не работает, звоните по номеру 8 (800) 004-40-08"
        callLabel.textAlignment = .center
        callLabel.font = UIFont.init(name: "Rubik-Regular", size: 16)
        callLabel.textColor = .appColorBlack
        callLabel.numberOfLines = 0
        
        containerView.addSubview(callLabel)
        callLabel.snp.makeConstraints { make in
            make.top.equalTo(nowTechLabel.snp.bottom).offset(10)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        let callButton = UIButton()
        callButton.setTitleColor(UIColor.appColorWhite, for: .normal)
        callButton.setTitle(setLocale(name: "CALL"), for: .normal)
        callButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 16)
        callButton.backgroundColor = .appColorPurple
        callButton.clipsToBounds = true
        callButton.layer.cornerRadius = 12
        
        containerView.addSubview(callButton)
        callButton.snp.makeConstraints { make in
            make.top.equalTo(callLabel.snp.bottom).offset(24)
            make.leading.trailing.equalToSuperview().inset(20)
            make.height.equalTo(51)
        }
        
        self.callButton = callButton
        
        
        let closeButton = UIButton()
        closeButton.setTitleColor(UIColor.appColorPurple, for: .normal)
        closeButton.setTitle(setLocale(name: "CANCEL"), for: .normal)
        closeButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 16)
        closeButton.backgroundColor = .appColorWhite
        closeButton.clipsToBounds = true
        closeButton.layer.cornerRadius = 12
        closeButton.layer.cornerRadius = 12
        closeButton.layer.borderColor = UIColor.appColorPurple.cgColor
        closeButton.layer.borderWidth = 1
        
        
        containerView.addSubview(closeButton)
        closeButton.snp.makeConstraints { make in
            make.top.equalTo(callButton.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview().inset(20)
            make.bottom.equalToSuperview().inset(36)
            make.height.equalTo(51)
        }
        
        self.closeButton = closeButton
    }
    
}
