//
//  MainPageRegisterBonusVC.swift
//  client
//
//  Created by Ualikhan Sabden on 17.05.2025.
//

import UIKit
import SnapKit

class MainPageRegisterBonusVC: UIViewController {
    
    private weak var imageView: UIImageView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        makeUIForView()
        
        view.addTapGesture { [weak self] in
            self?.dismiss(animated: true)
        }
    }
    
}

//UI
extension MainPageRegisterBonusVC {
    
    private func makeUIForView() {
        view.backgroundColor = .appColorBlack.withAlphaComponent(0.5)
        
        let imageView = UIImageView()
        imageView.image = .imageMainPageBonusModal
        
        let country = Country()
        let current_country = country.getCurrentCountry()
        let language = Language()
        let cur_lang = language.getCurrentLanguage(default_language: DEFAULT_LOCALE)
        
        if let currentCountryISO = current_country["iso"] as? String {
            if currentCountryISO == "tr" || cur_lang == "tr" {
                imageView.image = .imageMainPageBonusModalTurkey
            } else {
                imageView.image = .imageMainPageBonusModal
            }
        }
        
        imageView.contentMode = .scaleAspectFit
        
        view.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(10)
        }
        
        self.imageView = imageView
    }
    
}
