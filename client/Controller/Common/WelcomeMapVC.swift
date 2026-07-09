//
//  WelcomeMapVC.swift
//  client
//
//  Created by Ualikhan Sabden on 01.02.2025.
//

import UIKit
import GoogleMaps
import CoreLocation
import SnapKit
import ProgressHUD

class WelcomeMapVC: UIViewController {
    
    let ACTIVITY_NAME = "MapAddressVC"
    var IS_SHOWN = false
    var locationManager: CLLocationManager?
    var MY_ZOOM: Float = MAP_DEFAULT_ZOOM

    var find_address = [String: Any]()
    
    var can_get = true
    var firstAppear = true
    
    var FROM_ACTIVITY = ""
    var OLD_COUNTRY: [String: Any]?
    var mapTypeHybrid: Bool = false
    
    var defaultCity: [String: Any]?
    var citiesList: [[String: Any]] = [[String: Any]]()
    var current_language_list: Array<[String: Any]>?
    var country_list = Array<[String: Any]>()
    var didSelectedAddress: (()->())?
    
    private var idleWorkItem: DispatchWorkItem?
    private let delay: TimeInterval = 0.5
    private var lastRequestTime: Date?
    private var isRequestPending = false
    
    
    private var addressRequestWorkItem: DispatchWorkItem?
    
    private var camera: GMSCameraPosition?
    private weak var mapView: GMSMapView!
    
    private weak var closeButton: UIButton!
    //private weak var countryButton: UIButton!
    private weak var layerButton: UIButton!
    private weak var zoomInButton: UIButton!
    private weak var zoomOutButton: UIButton!
    private weak var locationButton: UIButton!
    
    private weak var cityLabel: UILabel!
    private weak var bottomContainerView: UIView!
    private weak var addressTitleLabel: UILabel!
    private weak var addressTextField: UITextField!
    private weak var wrongAddressLabel: UILabel!
    private weak var acceptButton: UIButton!
    
    private var isAlreadyPresentedCurrentLoc: Bool = false
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUIForView()
        setupSignals()
        
        GloVar.shared.CUR_ACTIVITY = ACTIVITY_NAME
    
        // Скрываем клавиатуру при нажатии на любое место
        self.hideKeyboardWhenTappedAround()

        // BROADCAST
        self.registerBroadcast()
        
        self.locationManager = CLLocationManager()
        // This method can cause UI unresponsiveness if invoked on the main thread
        if CLLocationManager.locationServicesEnabled() {
            self.isAlreadyPresentedCurrentLoc = false
            self.locationManager!.delegate = self
            self.locationManager!.desiredAccuracy = kCLLocationAccuracyBest
            //self.locationManager!.startUpdatingLocation()
        }
        
        GloVar.shared.MY_LAT = locationManager?.location?.coordinate.latitude ?? 0.0
        GloVar.shared.MY_LNG = locationManager?.location?.coordinate.longitude ?? 0.0
        
        let country = Country()
        self.country_list = country.getSavedCountryList()
        getLanguageListFromServer()
        
        sendDevice()
        
    }
    
    deinit {
            self.locationManager = nil
            addressRequestWorkItem?.cancel()
            idleWorkItem?.cancel()
            NotificationCenter.default.removeObserver(self)
        }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.navigationBar.isHidden = true
    }
    
    private func setupSignals() {
        closeButton.addAction { [weak self] in
            self?.dismiss(animated: true)
        }
        
//        countryButton.addAction { [weak self] in
//            let vc = WelcomeVC(type: .change, withBackButton: true)
//            vc.citiesList = self?.citiesList ?? [[:]]
//            vc.modalPresentationStyle = .overFullScreen
//            vc.didSelectedCountry = { [weak self] selectedCountry in
//                DispatchQueue.main.async {
//                    self?.isAlreadyPresentedCurrentLoc = false
//                    self?.OLD_COUNTRY = selectedCountry
//                    self?.getLanguageListFromServer()
//                }
//            }
//            
//            self?.present(vc, animated: true)
//        }
        
        cityLabel.addTapGesture { [weak self] in
            let vc = WelcomeVC(type: .city, withBackButton: true)
            vc.citiesList = self?.citiesList ?? [[:]]
            vc.defaultCity = self?.defaultCity ?? [:]
            vc.modalPresentationStyle = .overFullScreen
            vc.didSelectedCity = { [weak self] selectedCity in
                DispatchQueue.main.async {
                    self?.isAlreadyPresentedCurrentLoc = false
                    self?.defaultCity = selectedCity
                    let geo = Geo()
                    geo.saveCurrentCity(city: selectedCity)
                    self?.setMapOnPosition(lat: Double(selectedCity["lat"] as? String ?? "0.0")!, lng: Double(selectedCity["lng"] as? String ?? "0.0")!, zoom: 12)
                }
            }
            self?.present(vc, animated: true)
        }
        
        layerButton.addAction { [weak self] in
            if self?.mapTypeHybrid ?? false {
                self?.mapView.mapType = .normal
                self?.mapTypeHybrid = false
            } else {
                self?.mapView.mapType = .hybrid
                self?.mapTypeHybrid = true
            }
        }
        
        zoomInButton.addAction { [weak self] in
            guard let self = self else { return }
            if self.mapView.camera.zoom < MAP_MAX_ZOOM {
                let zoom = self.mapView.camera.zoom + 1
                self.mapView.animate(toZoom: zoom)
            }
        }
        
        zoomOutButton.addAction { [weak self] in
            guard let self = self else { return }
            if self.mapView.camera.zoom > MAP_MIN_ZOOM {
                let zoom = self.mapView.camera.zoom - 1
                self.mapView.animate(toZoom: zoom)
            }
        }
        
        addressTextField.addTapGesture { [weak self] in
            guard let self = self else { return }
            let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "SearchAddressVC") as! SearchAddressViewController
            vc.parentVC = self
            vc.current_country = self.find_address
            vc.FROM_ACTIVITY = self.FROM_ACTIVITY
            vc.OLD_COUNTRY = self.OLD_COUNTRY
            
            vc.didSelectedAddress = { [weak self] selectedAddress in
                DispatchQueue.main.async {
                    self?.setMapOnPosition(lat: Double(selectedAddress["lat"] as? String ?? "0.0")!, lng: Double(selectedAddress["lng"] as? String ?? "0.0")!, zoom: MAP_MAX_ZOOM)
                }
            }
            
            vc.modalPresentationStyle = .overFullScreen
            self.present(vc, animated: true)
        }
        
        locationButton.addAction { [weak self] in
            switch CLLocationManager.authorizationStatus() {
            case .restricted, .denied:
                let alert = UIAlertController(
                    title: setLocale(name: "WARNING"),
                    message: setLocale(name: "NO_LOCATION_ACCESS"),
                    preferredStyle: .alert
                )
                let cancelAction = UIAlertAction(
                    title: setLocale(name: "CANCEL"),
                    style: .cancel,
                    handler: { _ in
                        alert.dismiss(animated: true)
                    }
                )
                let settingsAction = UIAlertAction(
                    title: setLocale(name: "SETTINGS"),
                    style: .default,
                    handler: { _ in
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url, options: [:], completionHandler: nil)
                        }
                    }
                )
                alert.addAction(cancelAction)
                alert.addAction(settingsAction)
                self?.present(
                    alert,
                    animated: true
                )
                break
            case .authorizedAlways, .authorizedWhenInUse:
                //Мурат добавляю если нет широты и долготы
                // Если нет широты и долготы — получаем текущее местоположение
                if GloVar.shared.MY_LAT == 0.0 && GloVar.shared.MY_LNG == 0.0 {
                    GloVar.shared.MY_LAT = self?.locationManager?.location?.coordinate.latitude ?? 0.0
                    GloVar.shared.MY_LNG = self?.locationManager?.location?.coordinate.longitude ?? 0.0
                }

                
                guard
            
                    let self = self,
                    GloVar.shared.MY_LAT > 0.0,
                    GloVar.shared.MY_LNG > 0.0
                else { return }
                
                self.isAlreadyPresentedCurrentLoc = false
                
                    self.setMapOnPosition(
                        lat: GloVar.shared.MY_LAT,
                        lng: GloVar.shared.MY_LNG,
                        zoom: self.MY_ZOOM
                    )
                break
            case .notDetermined:
                self?.locationManager?.requestAlwaysAuthorization()
            @unknown default:
                print("Location services are not enabled")
            }
           
        }
        
        acceptButton.addAction { [weak self] in
            self?.continueAddress()
            
        }
    }
    
    func continueAddress() {
        ProgressHUD.animate()
        let country = Country()
        country.getCountryListFromServer(
            activity: self,
            params: "",
            success: { [self] country_data in
                
                // Сохраняем список стран
                self.country_list = country_data
                
                if self.find_address.keys.contains("kind") &&
                    self.find_address["kind"] as! String == "house" {
                    
                    var country_index = -1
                    for i in 0...self.country_list.count - 1 {
                        if self.find_address["country_iso"] is NSNull {
                            
                        } else if self.find_address["country_iso"] is String {
                            if self.find_address["country_iso"] as! String == self.country_list[i]["iso"] as! String {
                                country_index = i
                                break
                            }
                        } else if self.find_address["country_iso"] is String {
                            if self.find_address["country_iso"] as! String == String(self.country_list[i]["iso"] as! String) {
                                country_index = i
                                break
                            }
                        }
                    }
                    
                    if country_index > -1 {
                        let order = Order()
                        let basket_order_list = order.getBasketOrderList()
                        if basket_order_list.count > 0 {
                            var params = [String: Any]()
                            params["point_id"] = String(basket_order_list.first?["id"] as? Int ?? 0)
                            params["lat"] = String(self.find_address["lat"] as? String ?? "0.0")
                            params["lng"] = String(self.find_address["lng"] as? String ?? "0.0")
                            
                            let point = Point()
                            point.getPointItemZoneServer(activity: self,
                                                         params: params) { result in
                                DispatchQueue.main.async {
                                    if result["zone_status"] as? String == "in" {
                                        self.confirmAddress(country_index: country_index)
                                    } else {
                                        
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
                                                self?.confirmAddress(country_index: country_index)
                                            }
                                        )
                                        alert.addAction(cancelAction)
                                        alert.addAction(clearBasketAction)
                                        self.present(alert, animated: true, completion: nil)
                                        
                                    }
                                }
                                
                                
                                
                            } error: { error in
                                self.showErrorAlert(error: error)
                            }
                            
                            
                            
                            
                        } else {
                            self.confirmAddress(country_index: country_index)
                        }
                    } else {
                        self.showErrorAlert(error: setLocale(name: "ALERT_SELECT_OTHER_ADDRESS"))
                    }
                } else {
                    self.showErrorAlert(error: setLocale(name: "ALERT_SELECT_OTHER_ADDRESS"))
                }
            },
            error: { error in
                self.showErrorAlert(error: error)
                ProgressHUD.dismiss()
            }
        )
    }

    private func confirmAddress(country_index: Int) {
        let country = Country()
        country.saveCurrentCountry(country: self.country_list[country_index])
        let geo = Geo()
        geo.saveDefaultDeliveryAddress(address: self.find_address)
        
        if self.FROM_ACTIVITY == "ProfileMyAddressEditVC" {
            let nc = NotificationCenter.default
            nc.post(name: NSNotification.Name(BROADCAST_REFRESH_PROFILE_NEW_ADDRESS_FIELD), object: nil, userInfo: nil)
            
            self.backFunction()
            return
             
        }
        
//        if (
//            self.FROM_ACTIVITY == "WelcomeVC" ||
//            self.FROM_ACTIVITY == "MainPageVC"
//        ) {
            
            // Проверка количества разделов
            let section = Section()
            section.getSectionListFromServer(
                activity: self,
                params: "",
                success: { section_data in
                    
//                    GloVar.shared.setPref(key: PREF_ESTATE_CURRENT_COUNTRY_JSON, value: "")
//                    GloVar.shared.setPref(key: PREF_ESTATE_CURRENT_COUNTRY_URL, value: "")
                    
                    let nc = NotificationCenter.default
                    nc.post(name: NSNotification.Name(BROADCAST_OPEN_MAIN_PAGE), object: nil, userInfo: nil)
                    DispatchQueue.main.async {
                        if (self.FROM_ACTIVITY == "MainPageVC"){
                            self.dismiss(animated: true)
                        }
                        self.didSelectedAddress?()
                    }
                },
                error: { error in
                    self.showErrorAlert(error: error)
                }
            )
//        }
        
        
    }
    
    func setMapOnPosition(lat: Double, lng: Double, zoom: Float) {
        DispatchQueue.main.async {
            let fakePinOffset: CGFloat = 0 // тот же, что и в adjustCameraPosition
            
            let desiredCoordinate = CLLocationCoordinate2D(latitude: (lat != 0.0) ? lat : 52.2794, longitude: (lng != 0) ? lng : 76.95741)
 
            let baseCamera = GMSCameraPosition.camera(
                withLatitude: lat,
                longitude: lng,
                zoom: zoom
            )
            self.mapView.moveCamera(GMSCameraUpdate.setCamera(baseCamera))
 
            DispatchQueue.main.async {
                let screenPoint = self.mapView.projection.point(for: desiredCoordinate)
 
                let adjustedScreenPoint = CGPoint(
                    x: screenPoint.x,
                    y: screenPoint.y - fakePinOffset
                )
 
                let adjustedCoordinate = self.mapView.projection.coordinate(for: adjustedScreenPoint)
 
                let finalCamera = GMSCameraPosition.camera(
                    withLatitude: adjustedCoordinate.latitude,
                    longitude: adjustedCoordinate.longitude,
                    zoom: zoom
                )

                self.camera = finalCamera
                self.mapView.animate(to: finalCamera)
 
                if let defaultCity = self.defaultCity {
                    let dlat = Double(defaultCity["lat"] as? String ?? "0.0")!
                    let dlng = Double(defaultCity["lng"] as? String ?? "0.0")!
                    if dlat == lat && dlng == lng {
                        self.cityLabel.text = defaultCity["name"] as? String
                    }
                }
            }
        }
    }

    
    func setData() {
        DispatchQueue.main.async {
//            self.countryButton.downloaded(from: self.OLD_COUNTRY?["flag"] as? String ?? "", contentMode: .scaleAspectFit, no_photo: "")
//            self.countryButton.imageEdgeInsets = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
            
            self.setMapOnPosition(lat: self.OLD_COUNTRY?["lat"] as? Double ?? 0.0, lng: self.OLD_COUNTRY?["lng"] as? Double ?? 0.0, zoom: self.MY_ZOOM)
        }
        
        
    }
    
    
    func backFunction() {
        ProgressHUD.animate()
        
        let current_country = self.OLD_COUNTRY!
        
        let country = Country()
        country.getCountryListByUrlFromServer(
            activity: self,
            url: current_country["domain_api"] as! String + country.COUNTRY_REQUEST_PATH,
            params: "",
            success: { country_data in
                DispatchQueue.main.async(execute: {
                    
                    if country_data.count > 0 {
                        for i in 0...country_data.count - 1 {
                            if current_country["iso"] as! String == country_data[i]["iso"] as! String {
                                
                                country.saveCurrentCountry(country: country_data[i])
                                
                                let settings = Settings()
                                settings.getSettingsListFromServer(
                                    activity: self,
                                    params: "",
                                    success: {settings_data in
                                        GloVar.shared.SETTINGS = settings_data
                                        
                                        let language = Language()
                                        language.getLanguageListFromServer(
                                            activity: self,
                                            params: "",
                                            success: {lang_data in
                                                language.saveLanguageList(language_list: array_to_json_str(from: lang_data)!)
                                                
                                                let cur_lang = language.getCurrentLanguage(default_language: "")
                                                
                                                if cur_lang == "" {
                                                    // Установка языка страны по умолчанию
                                                    if lang_data.count > 0 {
                                                        for i in 0...lang_data.count - 1 {
                                                            if lang_data[i]["default"] as! Bool {
                                                                
                                                                language.setCurrentLanguage(language_json: lang_data[i])
                                                                
                                                                break
                                                            }
                                                        }
                                                    }
                                                } else {
                                                    
                                                    var lang_found = false
                                                    
                                                    if lang_data.count > 0 {
                                                        for i in 0...lang_data.count - 1 {
                                                            if lang_data[i]["url"] as! String == cur_lang {
                                                                
                                                                lang_found = true
                                                                
                                                                language.setCurrentLanguage(language_json: lang_data[i])
                                                                
                                                                break
                                                            }
                                                        }
                                                        
                                                        if lang_found == false {
                                                            for i in 0...lang_data.count - 1 {
                                                                if lang_data[i]["default"] as! Bool {
                                                                    
                                                                    language.setCurrentLanguage(language_json: lang_data[i])
                                                                    
                                                                    break
                                                                }
                                                            }
                                                        }
                                                    }
                                                }
                                                
                                                // Проверка количества разделов
                                                let section = Section()
                                                section.getSectionListFromServer(
                                                    activity: self,
                                                    params: "",
                                                    success: { section_data in
                                                        DispatchQueue.main.async(execute: {
                                                            
                                                            self.performSegueToReturnBack()

                                                            ProgressHUD.dismiss()
                                                        })
                                                    },
                                                    error: { error in
                                                        self.showErrorAlert(error: error)
                                                        ProgressHUD.dismiss()
                                                    }
                                                )
                                            },
                                            error: {error in
                                                self.showErrorAlert(error: error)
                                                ProgressHUD.dismiss()
                                            }
                                        )
                                    },
                                    error: {error in
                                        self.showErrorAlert(error: error)
                                        ProgressHUD.dismiss()
                                    }
                                )
                                
                                break
                            }
                        }
                    }
                })
            },
            error: { error in
                self.showErrorAlert(error: error)
                ProgressHUD.dismiss()
            }
        )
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

extension WelcomeMapVC {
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
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateAddress(notification:)),
            name: Notification.Name(rawValue: "AddressUpdated"),
            object: nil
        )
    }

    @objc func updateAddress(notification: NSNotification) {
        DispatchQueue.main.async {
            let geo = Geo()
            self.find_address = geo.getDefaultDeliveryAddress()
            
            self.defaultCity = self.find_address
            let lat = Double(self.find_address["lat"] as? String ?? "0.0")
            let lng = Double(self.find_address["lng"] as? String ?? "0.0")
            
            geo.saveCurrentCity(city: self.find_address)
            
            self.setMapOnPosition(lat: lat!, lng: lng!, zoom: self.MY_ZOOM)
        }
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
        /*
        let state: UIApplication.State = UIApplication.shared.applicationState
        if state != .active {
            self.dismiss(animated: true, completion: nil)
        }
        */
    }

    // Для показа уведомлений
    @objc func showNotification(notification: NSNotification) {
        /*
        let answer: String = notification.userInfo?["answer"] as! String
        let text: String = notification.userInfo?["text"] as! String
        
        let notif = try! JSONSerialization.jsonObject(
            with: answer.data(using: .utf8)!,
            options: []
            ) as! [String : Any]
        
        if self.IS_SHOWN {
            GloVar.shared.showNotificatonOnActiveApp(activity: self, text: text, notif: notif)
        }
         */
    }
    
    @objc func resetLanguage(notification: NSNotification) {
        DispatchQueue.main.async() {
            
            // Устанавливает тексты заново с текущим языком
            self.setCurrentText()
            
        }
    }
    
    
    func setCurrentText() {
        self.addressTitleLabel.text = setLocale(name: "WHERE_DELIVERY")
        self.addressTextField.placeholder = setLocale(name: "WHERE_DELIVERY")
        self.acceptButton.setTitle(setLocale(name: "YES_THIS_IS_MY_ADDRESS"), for: .normal)
    }
    
    func getAddressByCoordinates(coord: CLLocationCoordinate2D, isUserLocation: Bool? = false) {
            if let lastTime = lastRequestTime, Date().timeIntervalSince(lastTime) < 2.0 {
                return
            }
            
            // Cancel previous if still pending
            if isRequestPending {
                // Отменяем предыдущий запрос
                addressRequestWorkItem?.cancel()
            }
            
            let timeoutWork = DispatchWorkItem {
                self.isRequestPending = false
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 5, execute: timeoutWork)
            
            // Создаем новый work item
            let requestWorkItem = DispatchWorkItem { [weak self] in
                guard let self = self else { return }
                self.isRequestPending = true
                self.lastRequestTime = Date()
                
                let geo = Geo()
                let params: [String: Any] = [
                    "lat": String(coord.latitude),
                    "lng": String(coord.longitude)
                ]
                
                geo.getAddressByCoordinatesFromServer(
                    activity: self,
                    params: params,
                    success: { [weak self] data in
                        guard let self = self else { return }
                        timeoutWork.cancel()
                        self.isRequestPending = false
                        
                        DispatchQueue.main.async {
                            if isUserLocation! {
                                if let city_id = data?["city_id"] as? Int {
                                    let geo = Geo()
                                    let cityID = geo.getSavedCurrentCity()["id"] as? Int ?? 0
                                    
                                    if cityID == city_id {
                                        if !self.isAlreadyPresentedCurrentLoc {
                                            self.setMapOnPosition(lat: coord.latitude, lng: coord.longitude, zoom: MAP_MAX_ZOOM)
                                            self.isAlreadyPresentedCurrentLoc = true
                                        }
                                    }
                                }
                            } else {
                                if let _ = data?["city_id"] as? Int {
                                    self.find_address = data ?? [:]
                                    self.cityLabel.text = data?["city"] as? String
                                    self.addressTextField.text = data?["short"] as? String ?? data?["address"] as? String
                                    self.addressTextField.isHidden = false
                                    self.wrongAddressLabel.isHidden = true
                                    if data?["kind"] as? String == "house" {
                                        self.acceptButton.isEnabled = true
                                        self.acceptButton.backgroundColor = .appColorPurple
                                    } else {
                                        self.acceptButton.isEnabled = false
                                        self.acceptButton.backgroundColor = .appColorGrey
                                    }
                                } else {
                                    self.addressTextField.isHidden = true
                                    self.wrongAddressLabel.isHidden = false
                                    if data?["kind"] as? String == "house" {
                                        self.acceptButton.isEnabled = true
                                        self.acceptButton.backgroundColor = .appColorPurple
                                    } else {
                                        self.acceptButton.isEnabled = false
                                        self.acceptButton.backgroundColor = .appColorGrey
                                    }
                                }
                            }
                           
                        }
                    },
                    error: { [weak self] error in
                        timeoutWork.cancel()
                        self?.isRequestPending = false
                        // Обработка ошибки
                    }
                )
            }
            
            addressRequestWorkItem = requestWorkItem
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: requestWorkItem)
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
                    }
                )
            }
        } else {
            GloVar.shared.setPref(key: PREF_DEVICE_CABINET_ID, value: GloVar.shared.getPref(key: PREF_CABINET_TOKEN, def: ""))
        }
    }
    
    func refreshCityList() {
        let city = City()
        self.citiesList.removeAll()
        var params = [String: Any]()
        params["name"] = ""
        params["page_size"] = "1000"
        params["page"] = "1"
        city.getActiveCitiesFromServer(
            activity: self,
            params: params,
            success: { city_data in
                let city_list = city_data["items"] as! Array<[String: Any]>
                
                if city_list.count > 0 {
                    for i in 0...city_list.count - 1 {
                        let item = city_list[i]
                        if item["default"] as? Bool ?? false {
                            DispatchQueue.main.async(execute: {
                                let lat = Double(item["lat"] as? String ?? "0.0")
                                let lng = Double(item["lng"] as? String ?? "0.0")
                                self.defaultCity = item
                                
                                let geo = Geo()
                                geo.saveCurrentCity(city: item)
                                
                                self.setMapOnPosition(lat: lat!, lng: lng!, zoom: 11)
                            })
                        }
                        self.citiesList.append(item)
                    }
                }
                
                
                
                DispatchQueue.main.async(execute: {
                    if !self.find_address.isEmpty && self.firstAppear {
                        self.firstAppear = false
                        self.setMapOnPosition(lat: Double(self.find_address["lat"] as? String ?? "0.0")!, lng: Double(self.find_address["lng"] as? String ?? "0.0")!, zoom: 11)
                    }
                    ProgressHUD.dismiss()
                })
            },
            error: {error in
                DispatchQueue.main.async(execute: {
                    ProgressHUD.dismiss()
                })
            }
        )
    }
    
    func getLanguageListFromServer() {
        let language = Language()
        language.getLanguageListFromServer(
            activity: self,
            params: "",
            success: {lang_data in
                language.saveLanguageList(language_list: array_to_json_str(from: lang_data)!)
                
                let language = Language()
                self.current_language_list = language.getSavedCurrentLanguageList()
                
//                if self.current_language_list?.count == 0 {
//
//                    let cur_lang = language.getCurrentLanguage(default_language: self.getPreferredLocale().languageCode ?? "")
//
//                }
                
                
                let cur_lang = language.getCurrentLanguage(default_language: "")
                
                if cur_lang == "" {
                    for i in 0...lang_data.count - 1 {
                        if lang_data[i]["default"] as! Bool {
                            DispatchQueue.main.async {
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
                                
                                // Обновляем список стран на нужном языке
                                self.setData()
                                self.refreshCityList()
                                
                                
                            }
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
                                
                                
                                self.setData()
                                self.refreshCityList()
                                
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
                                     
                                    self.setData()
                                    self.refreshCityList()
                                    
                                    break
                                }
                            }
                        }
                    }
                }
                    
                
            },
            error: { _ in
//                self.showErrorAlert(error: error)
            }
        )
    }
    
//    // если юзер в том же городе то показываем текушубю локацию
//    func getAddressByCoordinatesForUserLoc(coord: CLLocationCoordinate2D) {
//        // Отменяем предыдущий запрос
//        addressRequestWorkItem?.cancel()
//        
//        // Создаем новый work item
//        let requestWorkItem = DispatchWorkItem { [weak self] in
//            guard let self = self else { return }
//            
//            let geo = Geo()
//            let params: [String: Any] = [
//                "lat": String(coord.latitude),
//                "lng": String(coord.longitude)
//            ]
//            
//            geo.getAddressByCoordinatesFromServer(
//                activity: self,
//                params: params,
//                success: { [weak self] data in
//                    guard let self = self else { return }
//                    
//                    DispatchQueue.main.async {
//                        if let city_id = data?["city_id"] as? Int {
//                            let geo = Geo()
//                            let cityID = geo.getSavedCurrentCity()["id"] as? Int ?? 0
//                            
//                            if cityID == city_id {
//                                if !self.isAlreadyPresentedCurrentLoc {
//                                    self.setMapOnPosition(lat: coord.latitude, lng: coord.longitude, zoom: MAP_MAX_ZOOM)
//                                    self.isAlreadyPresentedCurrentLoc = true
//                                }
//                            }
//                            
//                        }
//                        
//                       
//                    }
//                },
//                error: { error in
//                    // Обработка ошибки
//                }
//            )
//        }
//        
//        // Сохраняем ссылку на текущий work item
//        addressRequestWorkItem = requestWorkItem
//        
//        // Запускаем с задержкой 4 секунды
//        DispatchQueue.main.asyncAfter(
//            deadline: .now() + 0.3,
//            execute: requestWorkItem
//        )
//    }
}


extension WelcomeMapVC: GMSMapViewDelegate, CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let location = locations.first {
            GloVar.shared.MY_LAT = location.coordinate.latitude
            GloVar.shared.MY_LNG = location.coordinate.longitude
            getAddressByCoordinates(coord: CLLocationCoordinate2D(latitude: location.coordinate.latitude, longitude: location.coordinate.longitude), isUserLocation: true)
            
        }
    }
    
    func mapView(_ mapView: GMSMapView, idleAt position: GMSCameraPosition) {
        delayedAddressFetch(from: mapView)
    }
    
    func delayedAddressFetch(from mapView: GMSMapView) {
        idleWorkItem?.cancel()
        
        let workItem = DispatchWorkItem { [weak self, weak mapView] in
            guard let self = self, let mapView = mapView else { return }
            let newCenter = self.adjustCameraPosition(for: mapView)
            self.getAddressByCoordinates(coord: newCenter)
        }
        
        idleWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: workItem)
    }
    
    func adjustCameraPosition(for mapView: GMSMapView) -> CLLocationCoordinate2D {
        let fakePinOffset: CGFloat = 0
        let centerPoint = CGPoint(x: mapView.frame.size.width / 2, y: mapView.frame.size.height / 2 + fakePinOffset)
        return mapView.projection.coordinate(for: centerPoint)
    }
}


extension WelcomeMapVC {
    private func setupUIForView() {
        view.backgroundColor = .appColorGrey
        makeBottomContainer()
        makeMapView()
        makeCloseButton()
        makeCountryButton()
        makeLayersButton()
        makeZoomButtons()
        makeCityLabel()
        makeLocationButton()
    }
    
    private func makeMapView() {
        let lat = self.OLD_COUNTRY?["lat"] as? Double ?? 0.0
        let lng = self.OLD_COUNTRY?["lng"] as? Double ?? 0.0
        
        self.camera = GMSCameraPosition.camera(withLatitude: (lat != 0.0) ? lat : 52.2794, longitude: (lng != 0) ? lng : 76.95741, zoom: 10)
        let mapView = GMSMapView(frame: .zero, camera: camera!)
        mapView.isMyLocationEnabled = true
        mapView.delegate = self
        
        view.addSubview(mapView)
        mapView.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.bottom.equalTo(bottomContainerView.snp.top)
        }
        
        let imageView = UIImageView()
        imageView.image = .marker
        imageView.contentMode = .scaleAspectFit
        
        mapView.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.size.equalTo(48)
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(-2)
        }
        
        self.mapView = mapView
    }
    
    private func makeCloseButton() {
        let closeButton = makeButton(image: .iconCloseBlack)
        view.addSubview(closeButton)
        closeButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).inset(10)
            make.leading.equalToSuperview().inset(20)
            make.size.equalTo(48)
        }
        self.closeButton = closeButton
    }
    
    private func makeCountryButton() {
//        let countryButton = makeButton(image: UIImage())
//        view.addSubview(countryButton)
//        countryButton.snp.makeConstraints { make in
//            make.top.equalTo(view.safeAreaLayoutGuide).inset(10)
//            make.trailing.equalToSuperview().inset(20)
//            make.size.equalTo(48)
//        }
//        self.countryButton = countryButton
    }
    
    private func makeLayersButton() {
        let layerButton = makeButton(image: .iconLayersBlack)
        view.addSubview(layerButton)
        layerButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(16)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.size.equalTo(48)
        }
        self.layerButton = layerButton
    }
    
    private func makeZoomButtons() {
        let backView = UIView()
        backView.backgroundColor = .appColorWhite
        backView.rounded(radius: 24)
        backView.layer.masksToBounds = true
        
        view.addSubview(backView)
        backView.snp.makeConstraints { make in
            make.centerY.equalToSuperview().offset(-100)
            make.trailing.equalToSuperview().offset(-20)
        }
        
        let zoomInButton = makeButton(image: .verPlusIconBlack)
        backView.addSubview(zoomInButton)
        zoomInButton.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.size.equalTo(48)
        }
        
        self.zoomInButton = zoomInButton
        
        let zoomOutButton = makeButton(image: .verMinusIconBlack)
        backView.addSubview(zoomOutButton)
        zoomOutButton.snp.makeConstraints { make in
            make.top.equalTo(zoomInButton.snp.bottom).offset(16)
            make.bottom.leading.trailing.equalToSuperview()
            make.size.equalTo(48)
        }
        
        self.zoomOutButton = zoomOutButton
    }
    
    private func makeBottomContainer() {
        let bottomContainerView = UIView()
        bottomContainerView.backgroundColor = .appColorWhite
        bottomContainerView.rounded(radius: 22)
        bottomContainerView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        
        view.addSubview(bottomContainerView)
        bottomContainerView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview().offset(50)
        }
        
        let addressTitleLabel = UILabel()
        addressTitleLabel.font = UIFont.init(name: "Rubik-Medium", size: 20)
        addressTitleLabel.textColor = .appColorTextDark
        addressTitleLabel.text = setLocale(name: "WHERE_DELIVERY")
        addressTitleLabel.textAlignment = .left
        addressTitleLabel.numberOfLines = 1
        
        bottomContainerView.addSubview(addressTitleLabel)
        addressTitleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(24)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        let sepLine = UIView()
        sepLine.backgroundColor = .appColorLightGrey
        bottomContainerView.addSubview(sepLine)
        sepLine.snp.makeConstraints { make in
            make.top.equalTo(addressTitleLabel.snp.bottom).offset(4)
            make.leading.trailing.equalToSuperview().inset(20)
            make.height.equalTo(0.6)
        }
        
        let addressTextField = UITextField()
        addressTextField.font = UIFont.init(name: "Rubik-Medium", size: 14)
        addressTextField.textColor = .appColorBlack
        addressTextField.setLeftPaddingPoints(48)
        addressTextField.placeholder = setLocale(name: "WHERE_DELIVERY")
        addressTextField.layer.borderColor = UIColor.appColorGrey.cgColor
        addressTextField.layer.borderWidth = 0.5
        addressTextField.rounded(radius: 12)
        addressTextField.clipsToBounds = true
        let searchImage = UIImageView(image: UIImage(resource: .searchViewIcon))
        searchImage.contentMode = .center
        let searchView = UIView(frame: CGRect(x: 0, y: 0, width: 48, height: 24))
        searchView.addSubview(searchImage)
        searchImage.frame = CGRect(x: 16, y: 0, width: 24, height: 24)
        addressTextField.leftView = searchView
        addressTextField.leftViewMode = .always
//        addressTextField.isEnabled = false
        
        bottomContainerView.addSubview(addressTextField)
        addressTextField.snp.makeConstraints { make in
            make.top.equalTo(sepLine.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(20)
            make.height.equalTo(44)
        }
        
        let wrongAddressLabel = UILabel()
        wrongAddressLabel.font = UIFont.init(name: "Rubik-Regular", size: 14)
        wrongAddressLabel.textColor = .appColorTextDark
        wrongAddressLabel.text = setLocale(name: "OOPS")
        wrongAddressLabel.textAlignment = .left
        wrongAddressLabel.numberOfLines = 0
        
        
        bottomContainerView.addSubview(wrongAddressLabel)
        wrongAddressLabel.snp.makeConstraints { make in
            make.top.equalTo(sepLine.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        let acceptButton = UIButton(type: .system)
        acceptButton.setTitle(setLocale(name: "YES_THIS_IS_MY_ADDRESS"), for: .normal)
        acceptButton.setTitleColor(.appColorWhite,
                                   for: .normal)
        acceptButton.backgroundColor = UIColor.appColorPurple
        acceptButton.rounded(radius: 12)
        
        bottomContainerView.addSubview(acceptButton)
        acceptButton.snp.makeConstraints { make in
            make.top.equalTo(addressTextField.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(20)
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(10)
            make.height.equalTo(51)
        }
        
        self.bottomContainerView = bottomContainerView
        self.addressTitleLabel = addressTitleLabel
        self.addressTextField = addressTextField
        self.wrongAddressLabel = wrongAddressLabel
        self.acceptButton = acceptButton
    }
    
    private func makeCityLabel() {
        let cityLabel = UILabel()
        cityLabel.font = UIFont.init(name: "Rubik-Regular", size: 16)
        cityLabel.textColor = .appColorTextDark
        cityLabel.text = ""
        cityLabel.textAlignment = .center
        cityLabel.numberOfLines = 1
        cityLabel.backgroundColor = .appColorWhite
        cityLabel.rounded(radius: 24)
        
        view.addSubview(cityLabel)
        cityLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(20)
            make.bottom.equalTo(bottomContainerView.snp.top).offset(-16)
            make.height.equalTo(48)
        }
        
        self.cityLabel = cityLabel
    }
    
    private func makeLocationButton() {
        let locationButton = makeButton(title: setLocale(name: "WHERE_I_AM"), image: .iconLocationBlack)
        
        view.addSubview(locationButton)
        locationButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(20)
            make.bottom.equalTo(cityLabel.snp.top).offset(-16)
            make.height.equalTo(48)
        }
        
        self.locationButton = locationButton
    }
    
    private func makeButton(title: String? = nil, image: UIImage, maskedCorners: CACornerMask? = [.layerMaxXMaxYCorner, .layerMinXMaxYCorner, .layerMinXMinYCorner, .layerMaxXMinYCorner]) -> UIButton {
        let button = UIButton(type: .system)
        button.setImage(image.withRenderingMode(.alwaysOriginal), for: .normal)
        button.backgroundColor = .appColorWhite
        button.clipsToBounds = true
        button.layer.cornerRadius = 24
        button.layer.masksToBounds = true
        button.contentHorizontalAlignment = .center
        button.contentVerticalAlignment = .center
        button.layer.maskedCorners = maskedCorners!
        
        if let title = title, !title.isEmpty {
            button.setTitle(title, for: .normal)
            button.setTitleColor(.appColorTextDark, for: .normal)
            button.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 16)
             
            button.semanticContentAttribute = .forceLeftToRight
            button.imageEdgeInsets = .init(top: 0, left: -8, bottom: 0, right: 8)
            button.titleEdgeInsets = .init(top: 0, left: 8, bottom: 0, right: -8)
            button.contentEdgeInsets = .init(top: 8, left: 16, bottom: 8, right: 16)
        } else {
            button.contentHorizontalAlignment = .center
            button.contentVerticalAlignment = .center
            button.contentEdgeInsets = .zero
        }
        
        return button
    }
}

extension UIView {
    
    func rounded(radius: CGFloat = 0) {
        if radius == 0 {
            self.layer.cornerRadius = self.bounds.height / 2
        } else {
            self.layer.cornerRadius = radius
        }
        self.clipsToBounds = true
    }
}

import SwiftUI
@available(iOS 13.0, *)
struct WelcomeMapVC_Previews: PreviewProvider {
    @preconcurrency
    static var previews: some View {
        WelcomeMapVC().toPreview()
    }
}
