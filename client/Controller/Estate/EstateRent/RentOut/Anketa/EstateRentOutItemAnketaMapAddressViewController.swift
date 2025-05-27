//
//  EstateRentOutItemAnketaMapAddressViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 10.08.2023.
//

import Foundation
import UIKit
import AVFoundation
import RippleEffect
import GoogleMaps
import GoogleMapsUtils
import CoreLocation
import ProgressHUD

// Schema -> Edit Schema -> Run -> Diagnostics -> Metal [x] Api Validation (убрать)

class EstateRentOutItemAnketaMapAddressViewController: UIViewController, CLLocationManagerDelegate, GMSMapViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateRentOutItemAnketaMapAddressVC"
    
    var IS_SHOWN = false

    var camera: GMSCameraPosition?
    var mapView: GMSMapView?
    @IBOutlet weak var map: UIView!
    
    var locationManager: CLLocationManager?
    var MY_ZOOM: Float = MAP_DEFAULT_ZOOM
    let marker = GMSMarker()
    
    var edit_mode = false
    
    var country_list = Array<[String: Any]>()
    var current_country = [String: Any]()
    var current_city = [String: Any]()

    @IBOutlet weak var findAddressTextLabel: UILabel!
    @IBOutlet weak var findAddressLabel: UILabel!
    @IBOutlet weak var mapPencilTextLabel: UILabel!
    var find_address = [String: Any]()
    
    var can_get = true
    
    var FROM_ACTIVITY = ""
    
    var parentVC: EstateRentOutItemAnketaSearchCityViewController?
    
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
        self.findAddressLabel.text = ""
        self.setCurrentText()

        DispatchQueue.main.async(execute: {
            // Кнопка типа карты
            self.changeMapTypeButton.cornerRadius = 20
            self.changeMapTypeButton.maskEnabled = true
            self.changeMapTypeButton.clipsToBounds = true
            
            self.otherAddressButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
            self.otherAddressButton.layer.borderWidth = 0.5
        })
        
        GloVar.shared.MY_LAT = 0.0
        GloVar.shared.MY_LNG = 0.0
        
        let country = CountryEstate()
        self.country_list = country.getSavedCountryList()
        self.current_country = country.getCurrentCountry()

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
        self.locationManager!.stopUpdatingLocation()
        self.locationManager!.stopMonitoringSignificantLocationChanges()
        self.locationManager!.stopUpdatingHeading()
        if #available(iOS 15.0, *) {
            self.locationManager!.stopMonitoringLocationPushes()
        }
        self.locationManager!.stopMonitoringVisits()
        self.locationManager!.delegate = nil
        self.locationManager = nil
        self.camera = nil
        self.marker.icon = nil
        self.marker.map?.delegate = nil
        self.marker.map = nil
        self.marker.position = CLLocationCoordinate2D()
        self.marker.title = nil
        self.marker.snippet = nil
        self.mapView!.delegate = nil
        self.mapView!.clear()
        self.mapView!.selectedMarker = nil
        self.mapView!.removeFromSuperview()
        self.mapView = nil
        self.map.removeFromSuperview()
        self.map = nil
        self.find_address = [String: Any]()
        self.country_list = Array<[String: Any]>()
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
        self.performSegueToReturnBack()
        self.parentVC!.backFunction()
        self.parentVC = nil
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
        if self.find_address.keys.contains("address") {
            self.marker.title = setEstateLocale(name: "YOUR_LOCATION")
            self.marker.snippet = self.find_address["address"] as? String
            self.mapView!.selectedMarker = self.marker
        }
    }

    @IBOutlet weak var editAddressButton: MKButton!
    @IBAction func editAddressButton_Click(_ sender: Any) {
        GloVar.shared.delay(editAddressButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutItemAnketaSearchAddressVC") as! EstateRentOutItemAnketaSearchAddressViewController
                vc.parentVC = self.parentVC
                vc.current_city = self.current_city
                vc.FROM_ACTIVITY = self.ACTIVITY_NAME
                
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
                        let nc = NotificationCenter.default
                        let dataToSend = [
                            "answer": "EstateRentOutItemAnketaMapAddressVC"
                        ]
                        nc.post(
                            name: NSNotification.Name(BROADCAST_CLOSE_ACTIVITY),
                            object: nil,
                            userInfo: dataToSend
                        )
                    }
                )
            })
        }
    }

    @IBOutlet weak var confirmAddressButton: MKButton!
    @IBAction func confirmAddressButton_Click(_ sender: Any) {
        GloVar.shared.delay(confirmAddressButton.rippleDuration) {
            if self.find_address["kind"] as! String == "house" {
                
                if self.find_address["country_id"] is NSNull {
                    let alert_text = setEstateLocale(name: "ALERT_SELECTED_COUNTRY_NOT_IN_LIST")
                    let alert = UIAlertController(
                        title: setEstateLocale(name: "WARNING"),
                        message: alert_text,
                        preferredStyle: .alert
                    )
                    let otherAction = UIAlertAction(
                        title: setEstateLocale(name: "SELECT_OTHER_ADDRESS"),
                        style: .default,
                        handler: { _ in
                            alert.dismiss(animated: true)
                            
                            DispatchQueue.main.async(execute: {
                                let vc = self.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutItemAnketaSearchAddressVC") as! EstateRentOutItemAnketaSearchAddressViewController
                                vc.parentVC = self.parentVC
                                vc.current_city = self.current_city
                                vc.FROM_ACTIVITY = self.ACTIVITY_NAME
                                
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
                                        ProgressHUD.dismiss()
                                        let nc = NotificationCenter.default
                                        let dataToSend = [
                                            "answer": "EstateRentOutItemAnketaMapAddressVC"
                                        ]
                                        nc.post(
                                            name: NSNotification.Name(BROADCAST_CLOSE_ACTIVITY),
                                            object: nil,
                                            userInfo: dataToSend
                                        )
                                    }
                                )
                            })
                        }
                    )
                    let cancelAction = UIAlertAction(
                        title: setEstateLocale(name: "CANCEL"),
                        style: .cancel,
                        handler: { _ in
                            alert.dismiss(animated: true)
                        }
                    )
                    alert.addAction(otherAction)
                    alert.addAction(cancelAction)
                    
                    DispatchQueue.main.async(execute: {
                        self.present(alert, animated: true, completion: nil)
                    })
                    
                    ProgressHUD.dismiss()
                    return
                }
                
                let country_id = self.find_address["country_id"] as! Int
                var has_estate = false
                if self.country_list.count > 0 {
                    for i in 0...self.country_list.count - 1 {
                        if self.country_list[i]["id"] as! Int == country_id {
                            if self.country_list[i]["has_estate"] is NSNull {
                                
                            } else {
                                if self.country_list[i]["has_estate"] as! Bool {
                                    has_estate = true
                                    break
                                }
                            }
                        }
                    }
                }
                if has_estate == false {
                    let alert_text = setEstateLocale(name: "ALERT_SELECTED_COUNTRY_NOT_IN_LIST")
                    let alert = UIAlertController(
                        title: setEstateLocale(name: "WARNING"),
                        message: alert_text,
                        preferredStyle: .alert
                    )
                    let otherAction = UIAlertAction(
                        title: setEstateLocale(name: "SELECT_OTHER_ADDRESS"),
                        style: .default,
                        handler: { _ in
                            alert.dismiss(animated: true)
                            
                            DispatchQueue.main.async(execute: {
                                let vc = self.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutItemAnketaSearchAddressVC") as! EstateRentOutItemAnketaSearchAddressViewController
                                vc.parentVC = self.parentVC
                                vc.current_city = self.current_city
                                vc.FROM_ACTIVITY = self.FROM_ACTIVITY
                                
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
                    let cancelAction = UIAlertAction(
                        title: setEstateLocale(name: "CANCEL"),
                        style: .cancel,
                        handler: { _ in
                            alert.dismiss(animated: true)
                        }
                    )
                    alert.addAction(otherAction)
                    alert.addAction(cancelAction)
                    
                    DispatchQueue.main.async(execute: {
                        self.present(alert, animated: true, completion: nil)
                    })
                    
                    ProgressHUD.dismiss()
                    return
                }
                
                if self.find_address["city_id"] is NSNull {
                    let alert_text = setEstateLocale(name: "ALERT_SELECTED_CITY_NOT_IN_LIST")
                    let alert = UIAlertController(
                        title: setEstateLocale(name: "WARNING"),
                        message: alert_text,
                        preferredStyle: .alert
                    )
                    let otherAction = UIAlertAction(
                        title: setEstateLocale(name: "SELECT_OTHER_ADDRESS"),
                        style: .default,
                        handler: { _ in
                            alert.dismiss(animated: true)
                            
                            DispatchQueue.main.async(execute: {
                                let vc = self.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutItemAnketaSearchAddressVC") as! EstateRentOutItemAnketaSearchAddressViewController
                                vc.parentVC = self.parentVC
                                vc.current_city = self.current_city
                                vc.FROM_ACTIVITY = self.FROM_ACTIVITY
                                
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
                    let cancelAction = UIAlertAction(
                        title: setEstateLocale(name: "CANCEL"),
                        style: .cancel,
                        handler: { _ in
                            alert.dismiss(animated: true)
                        }
                    )
                    alert.addAction(otherAction)
                    alert.addAction(cancelAction)
                    
                    DispatchQueue.main.async(execute: {
                        self.present(alert, animated: true, completion: nil)
                    })
                    
                    ProgressHUD.dismiss()
                    return
                }
                
                // Сохраняем данные в анкету
                var anketa = Array<[String: Any]>()
                do {
                    anketa = try json_str_to_array(string: GloVar.shared.getPref(key: PREF_ESTATE_RENT_OUT_ANKETA, def: "[]"))
                } catch {

                }
                
                if anketa.count > 0 {
                    for i in 0...anketa.count - 1 {
                        if anketa[i]["type"] as! String == "group" {
                            var group_items = anketa[i]["items"] as! Array<[String: Any]>
                            if group_items.count > 0 {
                                for j in 0...group_items.count - 1 {
                                    if (
                                        group_items[j]["type"] as! String == "map" &&
                                        group_items[j]["key"] as! String == "address"
                                    ) {
                                        group_items[j]["value"] = self.find_address["address"]
                                        group_items[j]["lat"] = self.find_address["lat"]
                                        group_items[j]["lng"] = self.find_address["lng"]
                                        group_items[j]["city_id"] = self.find_address["city_id"]
                                        anketa[i]["items"] = group_items
                                        GloVar.shared.setPref(key: PREF_ESTATE_RENT_OUT_ANKETA, value: array_to_json_str(from: anketa)!)
                                        break
                                    }
                                }
                            }
                        }
                    }
                }
                
                ProgressHUD.dismiss()
                self.view.endEditing(true)
                self.backFunction()
                
            } else {
                let alert_text = setEstateLocale(name: "ALERT_SELECTED_COUNTRY_NOT_IN_LIST")
                let alert = UIAlertController(
                    title: setEstateLocale(name: "WARNING"),
                    message: alert_text,
                    preferredStyle: .alert
                )
                let otherAction = UIAlertAction(
                    title: setEstateLocale(name: "SELECT_OTHER_ADDRESS"),
                    style: .default,
                    handler: { _ in
                        alert.dismiss(animated: true)
                        
                        DispatchQueue.main.async(execute: {
                            let vc = self.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutItemAnketaSearchAddressVC") as! EstateRentOutItemAnketaSearchAddressViewController
                            vc.parentVC = self.parentVC
                            vc.current_city = self.current_city
                            vc.FROM_ACTIVITY = self.FROM_ACTIVITY
                            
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
                let cancelAction = UIAlertAction(
                    title: setEstateLocale(name: "CANCEL"),
                    style: .cancel,
                    handler: { _ in
                        alert.dismiss(animated: true)
                    }
                )
                alert.addAction(otherAction)
                alert.addAction(cancelAction)
                
                DispatchQueue.main.async(execute: {
                    self.present(alert, animated: true, completion: nil)
                })
                
                ProgressHUD.dismiss()
            }
            
            ProgressHUD.dismiss()
        }
    }
    
    @IBOutlet weak var otherAddressButton: MKButton!
    @IBAction func otherAddressButton_Click(_ sender: Any) {
        GloVar.shared.delay(otherAddressButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutItemAnketaSearchAddressVC") as! EstateRentOutItemAnketaSearchAddressViewController
                vc.parentVC = self.parentVC
                vc.current_city = self.current_city
                vc.FROM_ACTIVITY = self.FROM_ACTIVITY
                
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
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        DispatchQueue.main.async(execute: {
            self.findAddressTextLabel.text = setEstateLocale(name: "WAIT_FOR_FIND_ADDRESS")
            self.mapPencilTextLabel.text = setEstateLocale(name: "MAP_PENCIL_TEXT")
            
            self.confirmAddressButton.setTitle(setEstateLocale(name: "YES_THIS_IS_MY_ADDRESS"), for: .normal)
            self.otherAddressButton.setTitle(setEstateLocale(name: "SELECT_OTHER_ADDRESS"), for: .normal)
        })
    }
    
    func getAddressByCoordinates(coord: CLLocationCoordinate2D) {
        let geo = GeoEstate()
        var params = [String: Any]()
        params["lat"] = String(coord.latitude) as Any
        params["lng"] = String(coord.longitude) as Any
        geo.getAddressByCoordinatesFromServer(
            activity: self,
            url: self.current_country["domain_api"] as! String,
            params: params as Any,
            success: { data in
                if data == nil {
                    return
                }
                self.find_address = data!
                self.marker.snippet = self.find_address["address"] as? String
                
                DispatchQueue.main.async(execute: {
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
            weak var delegate: EstateRentOutItemAnketaMapAddressViewController? = self
            self.mapView!.delegate = delegate
            self.map.addSubview(self.mapView!)
            
            // Маркер местоположения
            self.marker.position = CLLocationCoordinate2D.init(latitude: GloVar.shared.MY_LAT, longitude: GloVar.shared.MY_LNG)
            self.marker.map = self.mapView
            self.marker.title = setEstateLocale(name: "COORDINATES")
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
        self.marker.position.latitude = GloVar.shared.MY_LAT
        self.marker.position.longitude = GloVar.shared.MY_LNG
        
        self.setMapOnPosition(
            lat: GloVar.shared.MY_LAT,
            lng: GloVar.shared.MY_LNG,
            zoom: MY_ZOOM
        )

        self.setMapOnPosition(lat: GloVar.shared.MY_LAT, lng: GloVar.shared.MY_LNG, zoom: MY_ZOOM)
        
        self.getAddressByCoordinates(coord: self.marker.position)
    }

    func setMapOnPosition(lat: Double, lng: Double, zoom: Float) {
        self.camera = GMSCameraPosition.camera(
            withLatitude: lat,
            longitude: lng,
            zoom: zoom
        )
        self.mapView!.animate(to: self.camera!)
    }
    
    func mapView(_ mapView: GMSMapView, willMove gesture: Bool) {
        if self.edit_mode {
            self.findAddressTextLabel.isHidden = false
            //self.findAddressLabel.text = ""
            self.mapView!.selectedMarker = nil
        }
    }
    
    func mapView(_ mapView: GMSMapView, idleAt position: GMSCameraPosition) {
        if self.edit_mode && self.can_get {
            //print("idleAt")
            self.marker.position = position.target
            
            self.getAddressByCoordinates(coord: self.marker.position)
        }
    }
    // ******************************************
    // КАРТА (КОНЕЦ)
    // ******************************************
    
    // ******************************************
    // GPS (НАЧАЛО)
    // ******************************************
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {

        if let location = locations.first {
            GloVar.shared.MY_LAT = location.coordinate.latitude
            GloVar.shared.MY_LNG = location.coordinate.longitude

            DispatchQueue.main.async(execute: {
                if self.edit_mode == false && self.can_get {
                    self.can_get = false
                    // print(location.coordinate)
                    //print("locate")
                    if location.coordinate.latitude != 0.0 && location.coordinate.longitude != 0.0 {
                        self.MY_ZOOM = self.mapView!.camera.zoom
                        self.setMyPosition()
                    }
                }
            })
        }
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
                title: setEstateLocale(name: "WARNING"),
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
