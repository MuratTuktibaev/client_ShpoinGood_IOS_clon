//
//  MapAddressViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 27.06.2022.
//

import Foundation
import UIKit
import AVFoundation
import RippleEffect
import GoogleMaps
//import GoogleMapsUtils
import CoreLocation
import ProgressHUD

// Schema -> Edit Schema -> Run -> Diagnostics -> Metal [x] Api Validation (убрать)

class MapAddressViewControllerOLD: UIViewController, CLLocationManagerDelegate, GMSMapViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "MapAddressVC"
    
    var IS_SHOWN = false

    var camera: GMSCameraPosition?
    var mapView: GMSMapView?
    @IBOutlet weak var map: UIView!
    
    var locationManager: CLLocationManager?
    var MY_ZOOM: Float = MAP_DEFAULT_ZOOM
    let marker = GMSMarker()
    
    var edit_mode = false
    
    var country_list = Array<[String: Any]>()

    @IBOutlet weak var findAddressTextLabel: UILabel!
    @IBOutlet weak var findAddressLabel: UILabel!
    @IBOutlet weak var mapPencilTextLabel: UILabel!
    var find_address = [String: Any]()
    
    var can_get = true
    
    var FROM_ACTIVITY = ""
    var OLD_COUNTRY: [String: Any]?
    
    @IBOutlet weak var markerButtonTop: NSLayoutConstraint!
    @IBOutlet weak var markerTop: NSLayoutConstraint!
    
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (НАЧАЛО)
    // ******************************************
    override func viewDidLoad() {
        super.viewDidLoad()
        
        GloVar.shared.CUR_ACTIVITY = ACTIVITY_NAME
    
        // Скрываем клавиатуру при нажатии на любое место
        self.hideKeyboardWhenTappedAround()

        // BROADCAST
        self.registerBroadcast()
        
        // Устанавливаем надписи элементов
        DispatchQueue.main.async(execute: {
            self.findAddressLabel.text = ""
            self.setCurrentText()
        })
        
        // Кнопка типа карты
        DispatchQueue.main.async(execute: {
            self.changeMapTypeButton.cornerRadius = 20
            self.changeMapTypeButton.maskEnabled = true
            self.changeMapTypeButton.clipsToBounds = true
            
            self.otherAddressButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
            self.otherAddressButton.layer.borderWidth = 0.5
        })
        
        GloVar.shared.MY_LAT = 0.0
        GloVar.shared.MY_LNG = 0.0
        
        let country = Country()
        self.country_list = country.getSavedCountryList()

        // Карта
        self.initMap()
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
        if GloVar.shared.go_to_main_from_basket {
            self.backFunction()
            return
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        super.viewWillDisappear(animated)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        // GloVar.shared.FOREGROUND_VC = nil
//        DispatchQueue.main.async(execute: {
//            self.locationManager!.stopUpdatingLocation()
//            self.locationManager!.stopMonitoringSignificantLocationChanges()
//            self.locationManager!.stopUpdatingHeading()
//            if #available(iOS 15.0, *) {
//                self.locationManager!.stopMonitoringLocationPushes()
//            }
//            self.locationManager!.stopMonitoringVisits()
//            self.locationManager!.delegate = nil
//            self.locationManager = nil
//            self.camera = nil
//            self.marker.icon = nil
//            self.marker.map?.delegate = nil
//            self.marker.map = nil
//            self.marker.position = CLLocationCoordinate2D()
//            self.marker.title = nil
//            self.marker.snippet = nil
//            self.mapView!.delegate = nil
//            self.mapView!.clear()
//            self.mapView!.selectedMarker = nil
//            self.mapView!.removeFromSuperview()
//            self.mapView = nil
//            self.map.removeFromSuperview()
//            self.map = nil
//            self.find_address = [String: Any]()
//            self.country_list = Array<[String: Any]>()
//        })
        
        super.viewDidDisappear(animated)
    }
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // BROADCAST (НАЧАЛО)
    // ******************************************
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
            
            ProgressHUD.dismiss()
        }
    }
    // ******************************************
    // BROADCAST (КОНЕЦ)
    // ******************************************

    // ******************************************
    // КНОПКИ (НАЧАЛО)
    // ******************************************
    @IBOutlet weak var backButton: MKButton!
    @IBAction func backButton_Click(_ sender: Any) {
        GloVar.shared.delay(backButton.rippleDuration) {
            self.backFunction()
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

    @IBOutlet weak var showMyPositionButton: MKButton!
    @IBAction func showMyPosition_Click(_ sender: Any) {
        GloVar.shared.delay(showMyPositionButton.rippleDuration) {
            self.setMyPosition()
        }
    }

    @IBOutlet weak var changeMapTypeButton: MKButton!
    var mapTypeHybrid: Bool = false
    @IBAction func changeMapTypeButton_Click(_ sender: Any) {
        GloVar.shared.delay(changeMapTypeButton.rippleDuration) {
            if self.mapTypeHybrid {
                self.mapView!.mapType = .normal
                self.mapTypeHybrid = false
            } else {
                self.mapView!.mapType = .hybrid
                self.mapTypeHybrid = true
            }
        }
    }

    @IBOutlet weak var mapZoomPlusButton: MKButton!
    @IBAction func mapZoomPlusButton_Click(_ sender: Any) {
        GloVar.shared.delay(mapZoomPlusButton.rippleDuration) {
            if self.camera!.zoom < MAP_MAX_ZOOM {
                self.setMapOnPosition(
                    lat: self.mapView!.camera.target.latitude,
                    lng: self.mapView!.camera.target.longitude,
                    zoom: self.mapView!.camera.zoom + 1
                )
            }
        }
    }

    @IBOutlet weak var mapZoomMinusButton: MKButton!
    @IBAction func mapZoomMinusButton_Click(_ sender: Any) {
        GloVar.shared.delay(mapZoomMinusButton.rippleDuration) {
            if self.camera!.zoom > MAP_MIN_ZOOM {
                self.setMapOnPosition(
                    lat: self.mapView!.camera.target.latitude,
                    lng: self.mapView!.camera.target.longitude,
                    zoom: self.mapView!.camera.zoom - 1
                )
            }
        }
    }

    @IBOutlet weak var showAddressButton: UIButton!
    @IBAction func showAddressButton_Click(_ sender: Any) {
        DispatchQueue.main.async(execute: {
            if self.find_address.keys.contains("address") {
                self.marker.title = setLocale(name: "YOUR_LOCATION")
                self.marker.snippet = self.find_address["address"] as? String
                self.mapView!.selectedMarker = self.marker
            }
        })
    }

    @IBOutlet weak var editAddressButton: MKButton!
    @IBAction func editAddressButton_Click(_ sender: Any) {
        GloVar.shared.delay(editAddressButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "SearchCityVC") as! SearchCityViewController
                vc.parentVC = self
                vc.FROM_ACTIVITY = self.FROM_ACTIVITY
                vc.OLD_COUNTRY = self.OLD_COUNTRY
                
                // Устанавливаем контейнер анимации
                let animationContainerView = UIView(frame: self.view.bounds)
                animationContainerView.frame = self.view.bounds
                self.view.addSubview(animationContainerView)
                UIView.transition(
                    with: animationContainerView,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        animationContainerView.addSubview(vc.view)
                        vc.view.alpha = 1
                    },
                    completion: { _ in
                        ProgressHUD.dismiss()
                    }
                )
            })
        }
    }

    @IBOutlet weak var confirmAddressButton: MKButton!
    @IBAction func confirmAddressButton_Click(_ sender: Any) {
        GloVar.shared.delay(confirmAddressButton.rippleDuration) {
            let profile = Profile()
            let favorite = Favorite()
            let favoriteEstate = FavoriteEstate()
            let country = Country()
            var country_changed = false
            let saved_country = country.getCurrentCountry()
            if self.find_address["country_iso"] is NSNull {
                if saved_country["iso"] is NSNull {
                    country_changed = false
                } else {
                    country_changed = true
                }
            } else {
                if saved_country["iso"] is NSNull {
                    country_changed = false
                } else {
                    if self.find_address["country_iso"] != nil {
                        if saved_country["iso"] as! String != self.find_address["country_iso"] as! String {
                            country_changed = true
                        }
                    } else {
                        country_changed = false
                    }
                }
            }
            
            if (
                profile.getCabinetToken() == "" ||
                country_changed == false
            ) {
                if country_changed {
                    // Очищаем избранные
                    favorite.saveFavoriteList(favorite_list: Array<[String : Any]>())
                    favoriteEstate.saveFavoriteList(favorite_list: Array<[String : Any]>())
                }
                self.continueAddress()
            } else {
                DispatchQueue.main.async(execute: {
                    let alert_text = setLocale(name: "ALERT_NO_COUNTRY_ADDRESS") // "ALERT_CHANGE_COUNTRY_AUTH"
                    let alert = UIAlertController(
                        title: setLocale(name: "WARNING"),
                        message: alert_text,
                        preferredStyle: .alert
                    )
                    /*
                    let continueAction = UIAlertAction(
                        title: setLocale(name: "TO_CONTINUE"),
                        style: .default,
                        handler: { _ in
                            // Выходим из кабинета
                            profile.saveCabinetToken(token: "")
                            self.sendDevice()
                            
                            // Очищаем избранные
                            favorite.saveFavoriteList(favorite_list: Array<[String : Any]>())
                            
                            self.continueAddress()

                            alert.dismiss(animated: true)
                        }
                    )
                    */
                    let cancelAction = UIAlertAction(
                        title: setLocale(name: "CANCEL"),
                        style: .cancel,
                        handler: { _ in
                            alert.dismiss(animated: true)
                        }
                    )
                    //alert.addAction(continueAction)
                    alert.addAction(cancelAction)
                    
                    DispatchQueue.main.async(execute: {
                        self.present(alert, animated: true, completion: nil)
                    })
                    
                    ProgressHUD.dismiss()
                })
            }
        }
    }
    
    @IBOutlet weak var otherAddressButton: MKButton!
    @IBAction func otherAddressButton_Click(_ sender: Any) {
        GloVar.shared.delay(otherAddressButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "SearchCityVC") as! SearchCityViewController
                vc.parentVC = self
                vc.FROM_ACTIVITY = self.FROM_ACTIVITY
                vc.OLD_COUNTRY = self.OLD_COUNTRY
                
                // Устанавливаем контейнер анимации
                let animationContainerView = UIView(frame: self.view.bounds)
                animationContainerView.frame = self.view.bounds
                self.view.addSubview(animationContainerView)
                UIView.transition(
                    with: animationContainerView,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        animationContainerView.addSubview(vc.view)
                        vc.view.alpha = 1
                    },
                    completion: { _ in
                        ProgressHUD.dismiss()
                    }
                )
            })
        }
    }
    
    func continueAddress() {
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
                let country = Country()
                country.saveCurrentCountry(country: self.country_list[country_index])
                let geo = Geo()
                geo.saveDefaultDeliveryAddress(address: self.find_address)
                
                if (
                    self.FROM_ACTIVITY == "WelcomeVC" ||
                    self.FROM_ACTIVITY == "MainPageVC"
                ) {
                    
                    // Проверка количества разделов
                    let section = Section()
                    section.getSectionListFromServer(
                        activity: self,
                        params: "",
                        success: { section_data in
                            
                            var has_estate = false
                            if section_data.count > 0 {
                                for j in 0...section_data.count - 1 {
                                    if section_data[j]["key"] as! String == "estate" {
//                                        has_estate = true
                                        break
                                    }
                                }
                            }
                            
                            if has_estate {
                                GloVar.shared.estate_back_active = has_estate && section_data.count > 1

                                let countryEstate = CountryEstate()
                                countryEstate.saveCountryList(country_list: array_to_json_str(from: self.country_list)!)
                                countryEstate.saveCurrentCountry(country: self.country_list[country_index])
                                
                                self.getSettingsEstateFromServer()
                                
                                if self.FROM_ACTIVITY == "WelcomeVC" {
                                    if section_data.count > 0 {
                                        if section_data.count == 1 {
                                            GloVar.shared.estate_back_active = false
                                            
                                            let nc = NotificationCenter.default
                                            nc.post(name: NSNotification.Name(BROADCAST_OPEN_ESTATE_MAIN_PAGE), object: nil, userInfo: nil)
                                        } else {
                                            let nc = NotificationCenter.default
                                            nc.post(name: NSNotification.Name(BROADCAST_OPEN_MAIN_PAGE), object: nil, userInfo: nil)
                                        }
                                    }
                                }
                                
                            } else {
                                
                                self.getSettingsFromServer()
                                
                                GloVar.shared.setPref(key: PREF_ESTATE_CURRENT_COUNTRY_JSON, value: "")
                                GloVar.shared.setPref(key: PREF_ESTATE_CURRENT_COUNTRY_URL, value: "")
                                
                                let nc = NotificationCenter.default
                                nc.post(name: NSNotification.Name(BROADCAST_OPEN_MAIN_PAGE), object: nil, userInfo: nil)
                            }
                        },
                        error: { error in
                            self.showErrorAlert(error: error)
                        }
                    )
                }
                
                if self.FROM_ACTIVITY == "ProfileMyAddressEditVC" {
                    let nc = NotificationCenter.default
                    nc.post(name: NSNotification.Name(BROADCAST_REFRESH_PROFILE_NEW_ADDRESS_FIELD), object: nil, userInfo: nil)
                    
                    self.backFunction()
                }

            } else {
                let alert_text = setLocale(name: "ALERT_SELECTED_COUNTRY_NOT_IN_LIST")
                let alert = UIAlertController(
                    title: setLocale(name: "WARNING"),
                    message: alert_text,
                    preferredStyle: .alert
                )
                let otherAction = UIAlertAction(
                    title: setLocale(name: "SELECT_OTHER_ADDRESS"),
                    style: .default,
                    handler: { _ in
                        alert.dismiss(animated: true)
                        
                        DispatchQueue.main.async(execute: {
                            let vc = self.storyboard?.instantiateViewController(withIdentifier: "SearchCityVC") as! SearchCityViewController
                            vc.parentVC = self
                            vc.FROM_ACTIVITY = self.FROM_ACTIVITY
                            vc.OLD_COUNTRY = self.OLD_COUNTRY
                            
                            // Устанавливаем контейнер анимации
                            let animationContainerView = UIView(frame: self.view.bounds)
                            animationContainerView.frame = self.view.bounds
                            self.view.addSubview(animationContainerView)
                            UIView.transition(
                                with: animationContainerView,
                                duration: DURATION_TRANSFER,
                                options: [.curveEaseIn],
                                animations: {
                                    animationContainerView.addSubview(vc.view)
                                    vc.view.alpha = 1
                                },
                                completion: { _ in
                                    ProgressHUD.dismiss()
                                }
                            )
                        })
                    }
                )
                let fillAction = UIAlertAction(
                    title: setLocale(name: "FILL_IN_THE_FORM"),
                    style: .default,
                    handler: { _ in
                        alert.dismiss(animated: true)
                        
                        DispatchQueue.main.async(execute: {
                            // Анкета стать партнером (страна)
                            let vc = self.storyboard?.instantiateViewController(withIdentifier: "PartnerCountryVC") as! PartnerCountryViewController
                            vc.address = self.find_address
                            self.present(
                                vc,
                                animated: true,
                                completion: nil
                            )
                        })
                    }
                )
                let cancelAction = UIAlertAction(
                    title: setLocale(name: "CANCEL"),
                    style: .cancel,
                    handler: { _ in
                        alert.dismiss(animated: true)
                    }
                )
                alert.addAction(otherAction)
                alert.addAction(fillAction)
                alert.addAction(cancelAction)
                self.present(alert, animated: true, completion: nil)
                
                ProgressHUD.dismiss()
            }
        } else {
            self.showErrorAlert(error: setLocale(name: "ALERT_SELECT_OTHER_ADDRESS"))
        }
    }

    func getSettingsFromServer() {
        DispatchQueue.main.async(execute: {
            let settings = Settings()
            settings.getSettingsListFromServer(
                activity: self,
                params: "",
                success: {settings_data in
                    GloVar.shared.SETTINGS = settings_data
                    
                    self.getLanguageListFromServer()
                    
                },
                error: {error in
                    self.showErrorAlert(error: error)
                }
            )
        })
    }
    
    func getLanguageListFromServer() {
        let language = Language()
        language.getLanguageListFromServer(
            activity: self,
            params: "",
            success: {lang_data in
                language.saveLanguageList(language_list: array_to_json_str(from: lang_data)!)
                
                self.performSegueToReturnBack()
                
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }

    func getSettingsEstateFromServer() {
        let settings = SettingsEstate()
        settings.getSettingsListFromServer(
            activity: self,
            params: "",
            success: {settings_data in
                GloVar.shared.SETTINGS_ESTATE = settings_data
                
                self.getLanguageListEstateFromServer()
                
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func getLanguageListEstateFromServer() {
        let language = Language()
        language.getLanguageListFromServer(
            activity: self,
            params: "",
            success: {lang_data in
                language.saveLanguageList(language_list: array_to_json_str(from: lang_data)!)
                
                self.getSettingsFromServer()
                
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        self.findAddressTextLabel.text = setLocale(name: "WAIT_FOR_FIND_ADDRESS")
        self.mapPencilTextLabel.text = setLocale(name: "MAP_PENCIL_TEXT")
        
        self.confirmAddressButton.setTitle(setLocale(name: "YES_THIS_IS_MY_ADDRESS"), for: .normal)
        self.otherAddressButton.setTitle(setLocale(name: "SELECT_OTHER_ADDRESS"), for: .normal)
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

    func getAddressByCoordinates(coord: CLLocationCoordinate2D) {
        DispatchQueue.main.async(execute: {
            let geo = Geo()
            var params = [String: Any]()
            params["lat"] = String(coord.latitude) as Any
            params["lng"] = String(coord.longitude) as Any
            geo.getAddressByCoordinatesFromServer(
                activity: self,
                params: params as Any,
                success: { data in
                    if data == nil {
                        return
                    }
                    DispatchQueue.main.async(execute: {
                    self.find_address = data!
                    self.marker.snippet = self.find_address["address"] as? String
                    
                        self.findAddressTextLabel.isHidden = true
                        self.findAddressLabel.text = self.find_address["short"] as? String
                        self.edit_mode = true
                        self.can_get = true
                    })
                },
                error: {error in
                    self.showErrorAlert(error: error)
                }
            )
        })
    }
    // ******************************************
    // СПИСОК (КОНЕЦ)
    // ******************************************

    // ******************************************
    // КАРТА (НАЧАЛО)
    // ******************************************
    // GMUMapViewDelegate
    func initMap() {
        DispatchQueue.main.async(execute: {
            // Центровка маркера перед картой
            var safe_distance = 0.0
            if #available(iOS 13.0, *) {
                //safe_distance = UIApplication.shared.windows.first!.safeAreaInsets.top
                safe_distance = 72
            } else {
                // safe_distance = UIApplication.shared.keyWindow!.safeAreaInsets.top
                safe_distance = 48
            }
            self.markerTop.constant = safe_distance
            self.markerButtonTop.constant = safe_distance
            
            
            self.findAddressTextLabel.isHidden = true
            
            self.camera = GMSCameraPosition.camera(
                withLatitude: GloVar.shared.MY_LAT,
                longitude: GloVar.shared.MY_LNG,
                zoom: self.MY_ZOOM
            )
            self.mapView = GMSMapView.map(
                withFrame: CGRect(
                    x: 0,
                    y: 0,
                    width: self.view.frame.width,
                    height: self.view.frame.height
                ),
                camera: self.camera!
            )
            self.mapView!.setMinZoom(MAP_MIN_ZOOM, maxZoom: MAP_MAX_ZOOM)
            weak var delegate: MapAddressViewControllerOLD? = self
            self.mapView!.delegate = delegate
            self.map.addSubview(self.mapView!)
            
            // Маркер местоположения
            self.marker.position = CLLocationCoordinate2D.init(latitude: GloVar.shared.MY_LAT, longitude: GloVar.shared.MY_LNG)
            self.marker.map = self.mapView
            self.marker.title = setLocale(name: "COORDINATES")
            self.marker.icon = imageWithImage(
                //image: UIImage(named: "marker_purple.png")!,
                image: UIImage(),
                scaledToSize: CGSize(width: 50.0, height: 56.0)
            )
            // GPS
            self.locationManager = CLLocationManager()
            // This method can cause UI unresponsiveness if invoked on the main thread
            if CLLocationManager.locationServicesEnabled() {
                self.locationManager!.delegate = self
                self.locationManager!.desiredAccuracy = kCLLocationAccuracyBest
                self.locationManager!.startUpdatingLocation()
            }
        })
    }

    func mapView(_ mapView: GMSMapView, didTap marker: GMSMarker) -> Bool {
        return false
    }
    
    func setMyPosition() {
        DispatchQueue.global(qos: .userInitiated).async(execute: {
            self.marker.position.latitude = GloVar.shared.MY_LAT
            self.marker.position.longitude = GloVar.shared.MY_LNG
            
            self.setMapOnPosition(
                lat: GloVar.shared.MY_LAT,
                lng: GloVar.shared.MY_LNG,
                zoom: self.MY_ZOOM
            )
            
            self.getAddressByCoordinates(coord: self.marker.position)
        })
    }

    func setMapOnPosition(lat: Double, lng: Double, zoom: Float) {
        DispatchQueue.main.async(execute: {
            self.camera = GMSCameraPosition.camera(
                withLatitude: lat,
                longitude: lng,
                zoom: zoom
            )
            self.mapView!.animate(to: self.camera!)
        })
    }
    
    func mapView(_ mapView: GMSMapView, willMove gesture: Bool) {
        DispatchQueue.main.async(execute: {
            if self.edit_mode {
                self.findAddressTextLabel.isHidden = false
                //self.findAddressLabel.text = ""
                self.mapView!.selectedMarker = nil
            }
        })
    }
    
    func mapView(_ mapView: GMSMapView, idleAt position: GMSCameraPosition) {
        DispatchQueue.main.async(execute: {
            if self.edit_mode && self.can_get {
                //print("idleAt")
                self.marker.position = position.target
                
                self.getAddressByCoordinates(coord: self.marker.position)
            }
        })
    }
    // ******************************************
    // КАРТА (КОНЕЦ)
    // ******************************************
    
    // ******************************************
    // GPS (НАЧАЛО)
    // ******************************************
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {

        DispatchQueue.main.async(execute: {
            if let location = locations.first {
                GloVar.shared.MY_LAT = location.coordinate.latitude
                GloVar.shared.MY_LNG = location.coordinate.longitude
                
                if self.edit_mode == false && self.can_get {
                    self.can_get = false
                    // print(location.coordinate)
                    //print("locate")
                    if location.coordinate.latitude != 0.0 && location.coordinate.longitude != 0.0 {
                        self.MY_ZOOM = self.mapView!.camera.zoom
                        self.setMyPosition()
                    }
                }
            }
        })
    }
    // ******************************************
    // GPS (КОНЕЦ)
    // ******************************************

    // ******************************************
    // ПОКАЗ СООБЩЕНИЙ (НАЧАЛО)
    // ******************************************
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
    // ******************************************
    // ПОКАЗ СООБЩЕНИЙ (КОНЕЦ)
    // ******************************************
}
