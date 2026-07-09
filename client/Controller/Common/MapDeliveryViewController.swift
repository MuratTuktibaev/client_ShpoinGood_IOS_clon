//
//  MapDeliveryViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 04.01.2023.
//

import Foundation
import UIKit
import AVFoundation
import RippleEffect
import GoogleMaps
import GoogleMapsUtils
import CoreLocation
import ProgressHUD

class MapDeliveryViewController: UIViewController, CLLocationManagerDelegate, GMSMapViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "MapDeliveryVC"
    
    var IS_SHOWN = false

    var camera: GMSCameraPosition?
    var mapView: GMSMapView?
    @IBOutlet weak var map: UIView!
    
    var MY_ZOOM: Float = MAP_DEFAULT_ZOOM
    var order_id: Int = 0
    var current_order: [String: Any]?
    let marker_point = GMSMarker()
    let marker_address = GMSMarker()
    var marker_courier: GMSMarker?
    var first_courier = true
    var FROM_ACTIVITY = ""
    
    @IBOutlet weak var courierDeliveryStatusTitleLabel: UILabel!
    @IBOutlet weak var courierDeliveryStatusDescLabel: UILabel!
    @IBOutlet weak var statusStepsView: UIView!
    @IBOutlet weak var statusStepImage_1: UIImageView!
    @IBOutlet weak var statusStepImage_2: UIImageView!
    @IBOutlet weak var statusStepImage_3: UIImageView!
    @IBOutlet weak var statusStepImage_4: UIImageView!
    @IBOutlet weak var statusStepImage_5: UIImageView!
    
    var timer_is_busy = false
    var courierTimer: Timer?

    // ******************************************
    // СОБЫТИЯ ФОРМЫ (НАЧАЛО)
    // ******************************************
    override func viewDidLoad() {
        super.viewDidLoad()
        
        ProgressHUD.animate()
        
        GloVar.shared.CUR_ACTIVITY = ACTIVITY_NAME
    
        // Скрываем клавиатуру при нажатии на любое место
        self.hideKeyboardWhenTappedAround()

        // BROADCAST
        self.registerBroadcast()
        
        DispatchQueue.main.async(execute: {
            // Устанавливаем надписи элементов
            self.setCurrentText()
            
            // Кнопка типа карты
            self.changeMapTypeButton.cornerRadius = 20
            self.changeMapTypeButton.maskEnabled = true
            self.changeMapTypeButton.clipsToBounds = true
            
            GloVar.shared.MY_LAT = 0.0
            GloVar.shared.MY_LNG = 0.0
            
            // Карта
            self.initMap()
        })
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
        
        DispatchQueue.main.async(execute: {
            self.camera = nil
            
            self.marker_point.icon = nil
            self.marker_point.map?.delegate = nil
            self.marker_point.map = nil
            self.marker_point.position = CLLocationCoordinate2D()
            self.marker_point.title = nil
            self.marker_point.snippet = nil
            
            self.marker_address.icon = nil
            self.marker_address.map?.delegate = nil
            self.marker_address.map = nil
            self.marker_address.position = CLLocationCoordinate2D()
            self.marker_address.title = nil
            self.marker_address.snippet = nil
            
            if self.marker_courier != nil {
                self.marker_courier!.icon = nil
                self.marker_courier!.map?.delegate = nil
                self.marker_courier!.map = nil
                self.marker_courier!.position = CLLocationCoordinate2D()
                self.marker_courier!.title = nil
                self.marker_courier!.snippet = nil
            }
            
            self.mapView!.delegate = nil
            self.mapView!.clear()
            self.mapView!.selectedMarker = nil
            self.mapView!.removeFromSuperview()
            self.mapView = nil
            self.map.removeFromSuperview()
            self.map = nil
            super.viewDidDisappear(animated)
            
            self.courierTimer?.invalidate()
            self.courierTimer = nil
        })
        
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

    @IBOutlet weak var goToAddressButton: MKButton!
    @IBAction func goToAddressButton_Click(_ sender: Any) {
        GloVar.shared.delay(goToAddressButton.rippleDuration) {
            self.setMapOnPosition(
                lat: self.marker_address.position.latitude,
                lng: self.marker_address.position.longitude,
                zoom: self.MY_ZOOM
            )
        }
    }

    @IBOutlet weak var goToPointButton: MKButton!
    @IBAction func goToPointButton_Click(_ sender: Any) {
        GloVar.shared.delay(goToPointButton.rippleDuration) {
            self.setMapOnPosition(
                lat: self.marker_point.position.latitude,
                lng: self.marker_point.position.longitude,
                zoom: self.MY_ZOOM
            )
        }
    }

    @IBOutlet weak var goToCourierButtonView: RoundedUIButton!
    @IBOutlet weak var goToCourierButton: MKButton!
    @IBAction func goToCourierButton_Click(_ sender: Any) {
        GloVar.shared.delay(goToCourierButton.rippleDuration) {
            if self.marker_courier != nil {
                self.setMapOnPosition(
                    lat: self.marker_courier!.position.latitude,
                    lng: self.marker_courier!.position.longitude,
                    zoom: self.MY_ZOOM
                )
            }
        }
    }

    func getLanguageListFromServer() {
        let language = Language()
        language.getLanguageListFromServer(
            activity: self,
            params: "",
            success: {lang_data in
                language.saveLanguageList(language_list: array_to_json_str(from: lang_data)!)
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func getSettingsFromServer() {
        let settings = Settings()
        settings.getSettingsListFromServer(
            activity: self,
            params: "",
            success: {settings_data in
                GloVar.shared.SETTINGS = settings_data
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
            weak var delegate: MapDeliveryViewController? = self
            self.mapView!.delegate = delegate
            self.map.addSubview(self.mapView!)
            
            if self.courierTimer == nil {
                self.courierTimer = Timer.scheduledTimer(
                    timeInterval: TIMER_DELIVERY_DURATION,
                    target: self,
                    selector: #selector(self.timerShedule(theTimer:)),
                    userInfo: 0,
                    repeats: true
                )
            }
        })
    }

    func mapView(_ mapView: GMSMapView, didTap marker: GMSMarker) -> Bool {
        return false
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
        
    }
    
    func mapView(_ mapView: GMSMapView, idleAt position: GMSCameraPosition) {
        
    }
    // ******************************************
    // КАРТА (КОНЕЦ)
    // ******************************************

    // ******************************************
    // ТАЙМЕР (НАЧАЛО)
    // ******************************************
    @objc func timerShedule(theTimer: Timer) {
        if self.timer_is_busy == false {
            self.timer_is_busy = true
            self.getMyOrderItem()
        }
    }
    
    func getMyOrderItem() {
        let profile = Profile()
        profile.getProfileOrderItemCourierFromServer(
            activity: self,
            order_id: String(self.order_id),
            params: "",
            success: {order_data in
                DispatchQueue.main.async(execute: {
                    self.current_order = order_data
                    self.refreshMyOrderItem()
                })
            },
            error: {error in
                self.timer_is_busy = false
            }
        )
    }

    func refreshMyOrderItem() {
        
        // Маркер заведения
        let point = self.current_order!["point"] as! [String: Any]
        let point_lat = Double(point["lat"] as! String)
        let point_lng = Double(point["lng"] as! String)
        self.marker_point.position = CLLocationCoordinate2D.init(
            latitude: point_lat!,
            longitude: point_lng!
        )
        self.marker_point.map = self.mapView
        self.marker_point.title = setLocale(name: "FROM")
        self.marker_point.snippet = point["name"] as? String
        self.marker_point.icon = imageWithImage(
            image: UIImage(named: "marker_delivery_point.png")!,
            scaledToSize: CGSize(width: 50.0, height: 50.0)
        )
        
        // Маркер адреса доставки
        self.marker_address.position = CLLocationCoordinate2D.init(
            latitude: Double(self.current_order!["lat"] as! String)!,
            longitude: Double(self.current_order!["lng"] as! String)!
        )
        self.marker_address.map = self.mapView
        self.marker_address.title = setLocale(name: "DELIVERY_ADDRESS_LABEL")
        self.marker_address.snippet = self.current_order!["address"] as? String
        self.marker_address.icon = imageWithImage(
            image: UIImage(named: "marker_delivery_address.png")!,
            scaledToSize: CGSize(width: 50.0, height: 50.0)
        )

        // Устанавливаем статус и видимость кнопки
        switch self.current_order!["status_key"] as! String {
        case "new":
            self.setStatusNew()
            break
        case "accepted":
            self.setStatusNew()
            break
        case "process":
            self.setStatusNew()
            break
        case "prepared":
            self.setStatusNew()
            break
        case "delivery_queue":
            self.setStatusNew()
            break
        case "delivery_assigned":
            self.setStatusAssigned()
            break
        case "delivery_shipping":
            self.setStatusShipping()
            break
        case "delivery_arrived":
            self.setStatusArrived()
            break
        case "delivered":
            self.setStatusDelivered()
            break
        case "canceled":
            self.setStatusCanceled()
            break
        default:
            break
        }
        
        self.courierDeliveryStatusTitleLabel.isHidden = false
        self.courierDeliveryStatusDescLabel.isHidden = false
        
        ProgressHUD.dismiss()
    }
    
    func setStatusNew() {
        self.courierDeliveryStatusTitleLabel.text = setLocale(name: "IS_NEW")
        self.courierDeliveryStatusDescLabel.text = setLocale(name: "APPOINT_COURIER")
        self.statusStepImage_1.image = UIImage(named: "status_delivery_active.png")
        self.statusStepImage_2.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_3.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_4.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_5.image = UIImage(named: "status_delivery_unactive.png")

        if self.marker_courier != nil {
            self.marker_courier?.map = nil
            self.marker_courier = nil
        }
        self.statusStepsView.isHidden = false
        self.goToCourierButtonView.isHidden = true
        self.timer_is_busy = false
    }
    
    func setStatusAssigned() {
        let logist = self.current_order!["logist"] as! [String: Any]
        self.courierDeliveryStatusTitleLabel.text = setLocale(name: "ACCEPTED")
        self.courierDeliveryStatusDescLabel.text = setLocale(name: "ASSIGNED_COURIER")
        self.statusStepImage_1.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_2.image = UIImage(named: "status_delivery_active.png")
        self.statusStepImage_3.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_4.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_5.image = UIImage(named: "status_delivery_unactive.png")

        self.statusStepsView.isHidden = false
        
        var show_courier_marker = false
        if logist["show"] as! Bool {
            if logist.keys.contains("data") {
                let data = logist["data"] as! [String: Any]
                if data.keys.contains("courier_exists") {
                    if data["courier_exists"] as! Bool {
                        if data.keys.contains("location") {
                            let location = data["location"] as! [String: Any]
                            if location["show"] as! Bool {
                                show_courier_marker = true
                            }
                        }
                    }
                }
            }
        }
        if show_courier_marker {
            let data = logist["data"] as! [String: Any]
            let location = data["location"] as! [String: Any]
            self.refreshCourierCoords(
                courier_lat: Double(location["lat"] as! String)!,
                courier_lng: Double(location["lng"] as! String)!
            )
            self.goToCourierButtonView.isHidden = false
        } else {
            self.goToCourierButtonView.isHidden = true
            if self.marker_courier != nil {
                self.marker_courier?.map = nil
                self.marker_courier = nil
            }
        }
        self.timer_is_busy = false
    }
    
    func setStatusShipping() {
        let logist = self.current_order!["logist"] as! [String: Any]
        self.courierDeliveryStatusTitleLabel.text = setLocale(name: "ON_WAY")
        self.courierDeliveryStatusDescLabel.text = setLocale(name: "ON_WAY_COURIER")
        self.statusStepImage_1.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_2.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_3.image = UIImage(named: "status_delivery_active.png")
        self.statusStepImage_4.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_5.image = UIImage(named: "status_delivery_unactive.png")

        self.statusStepsView.isHidden = false
        
        var show_courier_marker = false
        if logist["show"] as! Bool {
            if logist.keys.contains("data") {
                let data = logist["data"] as! [String: Any]
                if data.keys.contains("courier_exists") {
                    if data["courier_exists"] as! Bool {
                        if data.keys.contains("location") {
                            let location = data["location"] as! [String: Any]
                            if location["show"] as! Bool {
                                show_courier_marker = true
                            }
                        }
                    }
                }
            }
        }
        if show_courier_marker {
            let data = logist["data"] as! [String: Any]
            let location = data["location"] as! [String: Any]
            self.refreshCourierCoords(
                courier_lat: Double(location["lat"] as! String)!,
                courier_lng: Double(location["lng"] as! String)!
            )
            self.goToCourierButtonView.isHidden = false
        } else {
            self.goToCourierButtonView.isHidden = true
            if self.marker_courier != nil {
                self.marker_courier?.map = nil
                self.marker_courier = nil
            }
        }
        self.timer_is_busy = false
    }
    
    func setStatusArrived() {
        let logist = self.current_order!["logist"] as! [String: Any]
        self.courierDeliveryStatusTitleLabel.text = setLocale(name: "ARRIVED")
        self.courierDeliveryStatusDescLabel.text = setLocale(name: "COURIER_ARRIVED")
        self.statusStepImage_1.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_2.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_3.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_4.image = UIImage(named: "status_delivery_active.png")
        self.statusStepImage_5.image = UIImage(named: "status_delivery_unactive.png")

        self.statusStepsView.isHidden = false
        
        var show_courier_marker = false
        if logist["show"] as! Bool {
            if logist.keys.contains("data") {
                let data = logist["data"] as! [String: Any]
                if data.keys.contains("courier_exists") {
                    if data["courier_exists"] as! Bool {
                        if data.keys.contains("location") {
                            let location = data["location"] as! [String: Any]
                            if location["show"] as! Bool {
                                show_courier_marker = true
                            }
                        }
                    }
                }
            }
        }
        if show_courier_marker {
            let data = logist["data"] as! [String: Any]
            let location = data["location"] as! [String: Any]
            self.refreshCourierCoords(
                courier_lat: Double(location["lat"] as! String)!,
                courier_lng: Double(location["lng"] as! String)!
            )
            self.goToCourierButtonView.isHidden = false
        } else {
            self.goToCourierButtonView.isHidden = true
            if self.marker_courier != nil {
                self.marker_courier?.map = nil
                self.marker_courier = nil
            }
        }
        self.timer_is_busy = false
    }

    func setStatusDelivered() {
        self.courierDeliveryStatusTitleLabel.text = setLocale(name: "DELIVERED")
        self.courierDeliveryStatusDescLabel.text = setLocale(name: "ORDER_DELIVERED")
        self.statusStepImage_1.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_2.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_3.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_4.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_5.image = UIImage(named: "status_delivery_active.png")

        if self.marker_courier != nil {
            self.marker_courier?.map = nil
            self.marker_courier = nil
        }
        self.statusStepsView.isHidden = false
        self.goToCourierButtonView.isHidden = true
        self.timer_is_busy = false
    }
    
    func setStatusCanceled() {
        self.courierDeliveryStatusTitleLabel.text = setLocale(name: "CANCELED")
        self.courierDeliveryStatusDescLabel.text = setLocale(name: "DELIVERY_CANCELED")
        self.statusStepImage_1.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_2.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_3.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_4.image = UIImage(named: "status_delivery_unactive.png")
        self.statusStepImage_5.image = UIImage(named: "status_delivery_active.png")

        if self.marker_courier != nil {
            self.marker_courier?.map = nil
            self.marker_courier = nil
        }
        self.statusStepsView.isHidden = true
        self.goToCourierButtonView.isHidden = true
        self.timer_is_busy = false
    }

    func refreshCourierCoords(courier_lat: Double, courier_lng: Double) {
        if self.marker_courier == nil {
            
            // Маркер местоположения курьера
            self.marker_courier = GMSMarker()
            self.marker_courier!.position = CLLocationCoordinate2D.init(latitude: courier_lat, longitude: courier_lng)
            self.marker_courier!.map = self.mapView
            self.marker_courier!.title = setLocale(name: "TRACK_COURIER")
            self.marker_courier!.snippet = ""
            self.marker_courier!.icon = imageWithImage(
                image: UIImage(named: "marker_delivery_courier.png")!,
                scaledToSize: CGSize(width: 50.0, height: 50.0)
            )

            if self.first_courier {
                self.first_courier = false
                if self.marker_courier != nil {
                    self.setMapOnPosition(
                        lat: self.marker_courier!.position.latitude,
                        lng: self.marker_courier!.position.longitude,
                        zoom: self.MY_ZOOM
                    )
                }
            }
            
            self.timer_is_busy = false
        }
    }
    // ******************************************
    // ТАЙМЕР (КОНЕЦ)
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
