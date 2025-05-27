//
//  WelcomeVC.swift
//  client
//
//  Created by Ualikhan Sabden on 25.01.2025.
//

import UIKit
import SnapKit
import ProgressHUD
import CoreLocation

enum WelcomeType {
    case def
    case change
    case city
}

class WelcomeVC: UIViewController {
    
    let ACTIVITY_NAME = "WelcomeVC"
    var IS_SHOWN = false
    
    let locationManager = CLLocationManager()
    
    var parentVC: LaunchViewController?
    var current_language_list: Array<[String: Any]>?
    var country_list: Array<[String: Any]>?
    var current_country: [String: Any]?
    var citiesList: [[String: Any]] = [[String: Any]]()
    
    var has_estate = false
    var go_to_estate = false
    
    var withBackButton: Bool
    
    var currentType: WelcomeType = .def
    var defaultCity: [String : Any]?
    var didSelectedCity: (([String: Any]) -> ())?
    var didSelectedCountry: (([String : Any]?)->())?
    var didSelectedAddress: (()->())?
    
    private weak var nBarView: NavBarView!
    private weak var titleLabel: UILabel!
    private weak var langView: UIView!
    private weak var currentLangLabel: UILabel!
    private weak var collectionView: UICollectionView!
    private weak var nextButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUIForView()
        hideKeyboardWhenTappedAround()
        
        ProgressHUD.colorSpinner(COLOR_APP_PURPLE)
        ProgressHUD.colorHUD(COLOR_APP_PURPLE_LIGHT)
        
        GloVar.shared.CUR_ACTIVITY = ACTIVITY_NAME
        
        // BROADCAST
        self.registerBroadcast()
        
        self.getSettingsFromServer()
        
        let country = Country()
        self.current_country = country.getCurrentCountry()
        
        // Проверяем разрешение на уведомления
        let is_authorized_notification = permissionNotificationIsAuthorized()
        if (!is_authorized_notification) {
            requestPermissionNotification(activity: self)
        }
        
        langView.addTapGesture { [weak self] in
            guard let self = self else { return }
            let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "SettingsLanguageVC") as! SettingsLanguageViewController
            vc.FROM_ACTIVITY = self.ACTIVITY_NAME
            self.present(
                vc,
                animated: true,
                completion: {
                    ProgressHUD.dismiss()
                }
            )
        }
        
        nextButton.addAction { [weak self] in
            if let current_country = self?.current_country, (current_country["iso"] as? String)?.count ?? 0 > 0  {
                self?.setCityNCountry()
            }
        }
    }
    
    init(type: WelcomeType, withBackButton: Bool? = false) {
        self.currentType = type
        self.withBackButton = withBackButton!
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        self.getCountryList()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        super.viewWillDisappear(animated)
    }
    
    private func checkBasket(index: Int? = nil) {
        let order = Order()
        if let index = index {
            if (self.current_country?["id"] as? Int ?? 989 != self.country_list?[index]["id"] as? Int ?? 989) {
                let alert = UIAlertController(
                    title: setLocale(name: "WARNING"),
                    message: setLocale(name: "ALERT_NO_EMPTY_BASKET"),
                    preferredStyle: .alert
                )
                let cancelAction = UIAlertAction(
                    title: setLocale(name: "CANCEL"),
                    style: .default,
                    handler: nil
                )
                let clearBasketAction = UIAlertAction(
                    title: setLocale(name: "CLEAR_BASKET"),
                    style: .default,
                    handler: { [weak self] _ in
                        order.clearBasket()
                        
                        
                        let profile = Profile()
                        let favorite = Favorite()
                        let favoriteEstate = FavoriteEstate()
                        
                        //profile.saveCabinetToken(token: "")
                        // Очищаем избранные
                        favorite.saveFavoriteList(favorite_list: Array<[String : Any]>())
                        favoriteEstate.saveFavoriteList(favorite_list: Array<[String : Any]>())
                        
                        self?.setCityNCountry(index: index)
                    }
                )
                alert.addAction(cancelAction)
                alert.addAction(clearBasketAction)
                self.present(alert, animated: true, completion: nil)
                
                return
            }
        }
    }
    private func setCityNCountry(index: Int? = nil) {
        let order = Order()
        let basket_order_list = order.getBasketOrderList()
        if basket_order_list.count > 0 {
            DispatchQueue.main.async {
                self.checkBasket(index: index)
                if (self.current_country?["id"] as? Int ?? 989 != self.country_list?[index ?? 0]["id"] as? Int ?? 989) {
                    return
                }
            }
        }
        
        switch self.currentType {
        case .city:
            
            if let index = index {
                let curCity = self.citiesList[index]
                self.didSelectedCity?(curCity)
            }
             
            self.dismiss(animated: true)
        case .def:
            let country = Country()
            
            if let index = index {
                self.current_country = self.country_list?[index] ?? [:]
                country.saveCurrentCountry(country: self.current_country ?? [:])
            } else {
                self.current_country = country.getCurrentCountry()
            }
             
            self.requestLocationPerm()
        case .change:
            if let index = index {
                let country = Country()
                self.current_country = self.country_list?[index] ?? [:]
                country.saveCurrentCountry(country: self.current_country ?? [:])
                self.didSelectedCountry?(self.current_country)
            }
             
            self.dismiss(animated: true)
            break
        }
    }
}

extension WelcomeVC {
    func registerBroadcast() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.closeActivity(notification:)),
            name: Notification.Name(rawValue: BROADCAST_CLOSE_ACTIVITY),
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.notificationResult(notification:)),
            name: Notification.Name(rawValue: NOTIFICATION_RESULT),
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.showNotification(notification:)),
            name: Notification.Name(rawValue: SHOW_NOTIFICATION),
            object: nil
        )
        
        // *******************************
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.resetLanguage(notification:)),
            name: Notification.Name(rawValue: BROADCAST_CHANGE_LANGUAGE),
            object: nil
        )
    }
    
    // Закрытие формы
    @objc func closeActivity(notification: NSNotification) {
        let answer: String = notification.userInfo?["answer"] as! String
        if answer == self.ACTIVITY_NAME {
            self.dismiss(animated: true, completion: nil)
        }
    }
    
    // Для обработки уведомлений
    @objc func notificationResult(notification: NSNotification) {
    }
    
    // Для показа уведомлений
    @objc func showNotification(notification: NSNotification) {
    }
    
    @objc func resetLanguage(notification: NSNotification) {
        setCurrentText()
    }
     
    
    func getPreferredLocale() -> Locale {
        guard let preferredIdentifier = Locale.preferredLanguages.first else {
            return Locale.current
        }
        return Locale(identifier: preferredIdentifier)
    }
    
    func getSettingsFromServer() {
        let settings = Settings()
        settings.getSettingsListFromServer(
            activity: self,
            params: "",
            success: {settings_data in
                GloVar.shared.SETTINGS = settings_data
                
                // Сохранение языка
                self.getLanguageListFromServer()
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func getLanguageListFromServer() {
        DispatchQueue.main.async {
            ProgressHUD.show()
        }
        let language = Language()
        language.getLanguageListFromServer(
            activity: self,
            params: "",
            success: {lang_data in
                language.saveLanguageList(language_list: array_to_json_str(from: lang_data)!)
                
                let language = Language()
                self.current_language_list = language.getSavedCurrentLanguageList()
                
                
                let cur_lang = language.getCurrentLanguage(default_language: DEFAULT_LOCALE)
                
                if cur_lang == "" {
                    for i in 0...lang_data.count - 1 {
                        if lang_data[i]["default"] as! Bool {
                                // Устанавливаем новый язык
                                let new_lang = lang_data[i]["url"] as! String
                                LanguageManager.setAppleLanguageTo(lang: new_lang)
                                GloVar.shared.setCurrentLocale(locale: new_lang)
                                // Возвращаем событие смены языка
                                let nc = NotificationCenter.default
                                let dataToSend = [
                                    "answer": new_lang
                                ]
                                nc.post(name: NSNotification.Name(BROADCAST_CHANGE_LANGUAGE), object: nil, userInfo: dataToSend)
                                
                                language.setCurrentLanguage(language_json: lang_data[i])
                            
                            self.getCountryList()
                                
                            
                            break
                        }
                    }
                } else {
                    var lang_found = false
                    if lang_data.count > 0 {
                        for i in 0...lang_data.count - 1 {
                            if lang_data[i]["url"] as! String == cur_lang {
                                // Устанавливаем новый язык
                                let new_lang = lang_data[i]["url"] as! String
                                LanguageManager.setAppleLanguageTo(lang: new_lang)
                                GloVar.shared.setCurrentLocale(locale: new_lang)
                                // Возвращаем событие смены языка
                                let nc = NotificationCenter.default
                                let dataToSend = [
                                    "answer": new_lang
                                ]
                                nc.post(name: NSNotification.Name(BROADCAST_CHANGE_LANGUAGE), object: nil, userInfo: dataToSend)
                                
                                language.setCurrentLanguage(language_json: lang_data[i])
                                
                                
                                self.getCountryList()
                                
                                lang_found = true
                                break
                            }
                        }
                        
                        if lang_found == false {
                            for i in 0...lang_data.count - 1 {
                                if lang_data[i]["default"] as! Bool {
                                    // Устанавливаем новый язык
                                    let new_lang = lang_data[i]["url"] as! String
                                    LanguageManager.setAppleLanguageTo(lang: new_lang)
                                    GloVar.shared.setCurrentLocale(locale: new_lang)
                                    // Возвращаем событие смены языка
                                    let nc = NotificationCenter.default
                                    let dataToSend = [
                                        "answer": new_lang
                                    ]
                                    nc.post(name: NSNotification.Name(BROADCAST_CHANGE_LANGUAGE), object: nil, userInfo: dataToSend)
                                    
                                    language.setCurrentLanguage(language_json: lang_data[i])
                                    
                                    self.getCountryList()
                                    
                                    break
                                }
                            }
                        }
                    }
                }
                
            },
            error: {error in
                DispatchQueue.main.async {
                    self.showErrorAlert(error: error)
                    ProgressHUD.dismiss()
                }
            }
        )
    }
    
    func getCountryList() {
        if currentType == .def || currentType == .change {
            let country = Country()
            country.getCountryListFromServer(
                activity: self,
                params: "",
                success: { country_data in
                    
                    // Сохраняем список стран
                    self.country_list = country_data
                    country.saveCountryList(country_list: array_to_json_str(from: country_data)!)
                    // Не активирована ни одна страна
                    if country_data.count == 0 {
                        // Показ уведомления об ошибке
                        DispatchQueue.main.async {
                            self.showErrorAlert(error: setLocale(name: "NO_ACTIVE_COUNTRY"))
                            ProgressHUD.dismiss()
                        }
                        return
                    }
                    
                    if self.current_country?["iso"] == nil {
                        let country = Country()
                        self.current_country = country.getCountryByUrl(url: DEFAULT_COUNTRY_URL)
                    } else {
                        self.current_country = country.getCountryByCode(country_code: self.current_country?["iso"] as? String ?? DEFAULT_LOCALE)
                    }
                    DispatchQueue.main.async {
                        self.collectionView.reloadData()
                        ProgressHUD.dismiss()
                        
                        
                        self.sendDevice()
                    }
                    
                    
                },
                error: { error in
                    DispatchQueue.main.async {
                        self.showErrorAlert(error: error)
                        ProgressHUD.dismiss()
                    }
                }
            )
        }
    }
     
    func sendDevice() {
        var send = false
        if GloVar.shared.getPref(key: PREF_DEVICE_ID_IS_NEW, def: "") == "1" {
            send = true
        } else {
            if GloVar.shared.getPref(key: PREF_DEVICE_CABINET_ID, def: "") != GloVar.shared.getPref(key: PREF_CABINET_TOKEN, def: "") {
                send = true
            }
        }
        if send {
            
            let device = Device()
            let device_id = device.getDeviceId()
            let geo = Geo()
            if device_id != "" {
                var params = [String: Any]()
                params["device_id"] = device_id as Any
                params["country"] = geo.getDefaultDeliveryAddress()["country"] as? String
                params["city"] = geo.getDefaultDeliveryAddress()["city"] as? String
                device.sendDeviceToServer(
                    activity: self,
                    params: params,
                    success: { result in
                        GloVar.shared.setPref(key: PREF_DEVICE_CABINET_ID, value: GloVar.shared.getPref(key: PREF_CABINET_TOKEN, def: ""))
                    },
                    error: { error in
                        self.showErrorAlert(error: error)
                    }
                )
            }
        } else {
            GloVar.shared.setPref(key: PREF_DEVICE_CABINET_ID, value: GloVar.shared.getPref(key: PREF_CABINET_TOKEN, def: ""))
        }
    }
    
    
    func setCurrentText() {
        DispatchQueue.main.async(execute: {
            self.nBarView.titleText = self.currentType == WelcomeType.city ? setLocale(name: "SELECT_CITY") : setLocale(name: "SELECT_COUNTRY")
            self.titleLabel.text = self.currentType == WelcomeType.city ? setLocale(name: "CITIES_WHERE_WE_WORK") : setLocale(name: "COUNTRY_WHERE_WE_WORK")
            
            self.nextButton.setTitle(setLocale(name: "ONWARDS"), for: .normal)
            
            do {
                let language = Language()
                let lang_str = language.getCurrentLanguageJson(default_language: DEFAULT_LOCALE)
                let current_language = try? json_str_to_object(string: lang_str)
                
                self.currentLangLabel.text = setLocale(name: "LANGUAGE_LABEL").replacingOccurrences(of: "{language}", with: current_language?["name"] as? String ?? "Русский")
            }
        })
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

extension WelcomeVC {
    func requestLocationPerm() {
        let vc = WelcomeMapVC()
        vc.modalPresentationStyle = .overFullScreen
        vc.FROM_ACTIVITY = "WelcomeVC"
        vc.OLD_COUNTRY = self.current_country
        vc.didSelectedAddress = { [weak self]  in
            self?.didSelectedAddress?()
        }
        self.present(
            vc,
            animated: true,
            completion: {
                ProgressHUD.dismiss()
            }
        )
    }
}

extension WelcomeVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        switch currentType {
        case .city:
            return citiesList.count
        default:
            return country_list?.count ?? 0
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        setCityNCountry(index: indexPath.item)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "WelcomeCountryCell", for: indexPath) as! WelcomeCountryCell
        switch currentType {
        case .city:
            if citiesList.count > indexPath.item {
                cell.configure(citiesList[indexPath.item], defaultCity ?? [:], type: currentType)
            }
            return cell
        default:
            if let country_list = country_list, country_list.count > indexPath.item {
                cell.configure(country_list[indexPath.item], current_country ?? [:], type: currentType)
            }
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return .init(width: collectionView.frame.width, height: 48)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
}



extension WelcomeVC {
    
    private func setupUIForView() {
        view.backgroundColor = .appColorWhite
        makeNavBarView()
        makeLangView()
        makeTitleLabel()
        makeCollectionView()
        makeNextButton()
    }
    
    private func makeNavBarView() {
        let nBarView = NavBarView(
            title: currentType == WelcomeType.city ? setLocale(name: "SELECT_CITY") : setLocale(name: "SELECT_COUNTRY"),
            leftImage: withBackButton ? .iconArrowLeftBlackMini : nil,
            rightImage: nil)
        
        view.addSubview(nBarView)
        
        nBarView.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(56)
        }
        
        nBarView.left = { [weak self] in
            guard let self = self else { return }
            if withBackButton {
                self.dismiss(animated: true)
            }
        }
        
        self.nBarView = nBarView
    }
    
    private func makeLangView() {
        let langView = UIView()
        langView.backgroundColor = .appColorBack
        langView.layer.borderColor = UIColor.appColorGrey.cgColor
        langView.layer.borderWidth = 1
        langView.rounded(radius: 12)
        
        langView.isHidden = currentType == WelcomeType.city
        
        let langImageView = UIImageView()
        langImageView.image = .iconLangBlack
        langImageView.contentMode = .scaleAspectFit
        
        langView.addSubview(langImageView)
        langImageView.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(16)
            $0.top.bottom.equalToSuperview().inset(8)
            $0.size.equalTo(24)
        }
        
        let arrowImageView = UIImageView()
        arrowImageView.image = .arrowRightVel
        arrowImageView.contentMode = .scaleAspectFit
        
        langView.addSubview(arrowImageView)
        arrowImageView.snp.makeConstraints {
            $0.trailing.equalToSuperview().offset(-16)
            $0.top.bottom.equalToSuperview().inset(8)
            $0.size.equalTo(24)
        }
        
        
        let langLabel = UILabel()
        langLabel.font = UIFont.init(name: "Rubik-Regular", size: 16)
        langLabel.textColor = .black
        langLabel.textAlignment = .left
        langLabel.text = setLocale(name: "LANGUAGE_LABEL").replacingOccurrences(of: "{language}", with: "Русский")
        
        langView.addSubview(langLabel)
        langLabel.snp.makeConstraints {
            $0.centerY.equalToSuperview()
            $0.leading.equalTo(langImageView.snp.trailing).offset(8)
            $0.trailing.equalTo(arrowImageView.snp.leading).offset(-8)
        }
        
        view.addSubview(langView)
        langView.snp.makeConstraints {
            $0.top.equalTo(nBarView.snp.bottom).offset(8)
            $0.leading.trailing.equalToSuperview().inset(20)
        }
        
        
        self.langView = langView
        self.currentLangLabel = langLabel
    }
    
    private func makeTitleLabel() {
        let titleLabel = UILabel()
        titleLabel.font = UIFont.init(name: "Rubik-Regular", size: 16)
        titleLabel.textColor = .appColorTextMiddle
        titleLabel.numberOfLines = 0
        titleLabel.text = currentType == WelcomeType.city ? setLocale(name: "CITIES_WHERE_WE_WORK") : setLocale(name: "COUNTRY_WHERE_WE_WORK")
        
        view.addSubview(titleLabel)
        titleLabel.snp.makeConstraints {
            if currentType == WelcomeType.city {
                $0.top.equalTo(nBarView.snp.bottom).offset(16)
            } else {
                $0.top.equalTo(langView.snp.bottom).offset(22)
            }
            $0.leading.trailing.equalToSuperview().inset(20)
        }
        
        self.titleLabel = titleLabel
    }
    
    private func makeCollectionView() {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        
        collectionView.backgroundColor = .appColorWhite
        collectionView.register(WelcomeCountryCell.self, forCellWithReuseIdentifier: "WelcomeCountryCell")
        
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.contentInset = .init(top: 0, left: 0, bottom: 20, right: 0)
        
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview()
            if currentType != .city {
                $0.bottom.equalTo(view.safeAreaLayoutGuide).offset(67)
            } else {
                $0.bottom.equalTo(view.safeAreaLayoutGuide)
            }
        }
        
        self.collectionView = collectionView
    }
    
    private func makeNextButton() {
        let nextButton = UIButton()
        nextButton.setTitleColor(UIColor.appColorWhite, for: .normal)
        nextButton.setTitle(setLocale(name: "ONWARDS"), for: .normal)
        nextButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 16)
        nextButton.backgroundColor = .appColorPurple
        nextButton.clipsToBounds = true
        nextButton.layer.cornerRadius = 12
        
        view.addSubview(nextButton)
        nextButton.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(8)
            $0.top.equalTo(collectionView.snp.bottom).inset(8)
            $0.height.equalTo(51)
        }
        
        self.nextButton = nextButton
    }
    
}



class WelcomeCountryCell: UICollectionViewCell {
    
    private weak var containerView: UIView!
    private weak var flagImageView: UIImageView!
    private weak var nameLabel: UILabel!
    private weak var rightCheckMarkImageView: UIImageView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUIForView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    func configure(_ data: [String: Any]?, _ current_country: [String: Any], type: WelcomeType) {
        self.nameLabel.text = data?["name"] as? String
        
        if type == .city {
            self.rightCheckMarkImageView.image = ((current_country["id"] as? Int ?? 1) == (data?["id"] as? Int ?? 2)) ? UIImage(resource: .iconCheckedPurple) : nil
            
            self.flagImageView.isHidden = true
        } else {
            self.rightCheckMarkImageView.image = ((current_country["iso"] as? String ?? "") == (data?["iso"] as? String ?? "1")) ? UIImage(resource: .iconCheckedPurple) : nil
            
            
            //self.flagImageView.kf.setImage(with: URL(string: (data?["flag"] as? String ?? "")))
            
            self.flagImageView.isHidden = false
        }
        
    }
}

extension WelcomeCountryCell {
    
    private func setupUIForView() {
        contentView.backgroundColor = .appColorWhite
        makeContainerView()
        makeRightImageView()
    }
    
    private func makeContainerView() {
        let containerView = UIView()
        containerView.backgroundColor = .appColorWhite
        
        contentView.addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(10)
            make.leading.trailing.equalToSuperview().inset(20)
            make.bottom.equalToSuperview().inset(16)
        }
        
        let flagImageView = UIImageView()
        flagImageView.contentMode = .scaleAspectFit
        flagImageView.clipsToBounds = true
         
        flagImageView.snp.makeConstraints { make in
            make.size.equalTo(24)
        }
        
        let nameLabel = UILabel()
        nameLabel.font = UIFont.init(name: "Rubik-Medium", size: 16)
        nameLabel.textColor = .appColorTextDark
        nameLabel.textAlignment = .left
        nameLabel.numberOfLines = 1
        

        
        let stackView = UIStackView(arrangedSubviews: [flagImageView, nameLabel, UIView()])
        stackView.spacing = 8
        stackView.alignment = .leading
        stackView.distribution = .fill
        
        containerView.addSubview(stackView)
        stackView.snp.makeConstraints { make in
            make.top.leading.bottom.equalToSuperview()
            make.trailing.equalToSuperview().offset(30)
        }
        
        self.containerView = containerView
        self.flagImageView = flagImageView
        self.nameLabel = nameLabel
    }
    
    private func makeRightImageView() {
        let rightCheckMarkImageView = UIImageView()
        rightCheckMarkImageView.contentMode = .scaleAspectFit
        rightCheckMarkImageView.backgroundColor = .clear
        containerView.addSubview(rightCheckMarkImageView)
        rightCheckMarkImageView.snp.makeConstraints {
            $0.trailing.equalToSuperview()
            $0.centerY.equalTo(nameLabel.snp.centerY)
            $0.size.equalTo(24)
        }
        
        self.rightCheckMarkImageView = rightCheckMarkImageView
    }
}

import SwiftUI
@available(iOS 13.0, *)
struct WelcomeVC_Previews: PreviewProvider {
    @preconcurrency
    static var previews: some View {
        WelcomeVC(type: .change).toPreview()
    }
}
