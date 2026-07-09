//
//  VelosharingItemMapVC.swift
//  client
//
//  Created by Ualikhan Sabden on 03.10.2024.
//

import Foundation
import UIKit
import AVFoundation
import RippleEffect
import GoogleMaps
import GoogleMapsUtils
import CoreLocation
import ProgressHUD

class VelosharingItemMapVC: UIViewController, CLLocationManagerDelegate, GMSMapViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "VelosharingItemMapVC"
    
    var IS_SHOWN = false
    
    var camera: GMSCameraPosition?
    var mapView: GMSMapView?
    @IBOutlet weak var map: UIView!
    @IBOutlet weak var bottomView: UIView!
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var selectButton: UIButton!
    
    
    var MY_ZOOM: Float = MAP_DEFAULT_ZOOM
    var FROM_ACTIVITY = ""
    
    var parentVC: VelosharingItemDetailVC?
    
    var lat: Double?
    var lng: Double?
    var title_text: String?
    var snippet_text: String?
    
    
    var store: VelosharingHistoryDetail.VelosharingStoreData?
    
    var id: Int = 0
    var withButtomSelectView: Bool = false
    
    var didSelectedAddress: ((VelosharingMapDetail) -> ())?
    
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
        
        // Устанавливаем надписи элементов
        self.setCurrentText()
        
        // Кнопка типа карты
        self.changeMapTypeButton.cornerRadius = 20
        self.changeMapTypeButton.maskEnabled = true
        self.changeMapTypeButton.clipsToBounds = true
        
        self.setupUI()
        
        GloVar.shared.MY_LAT = 0.0
        GloVar.shared.MY_LNG = 0.0
        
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
        
        if GloVar.shared.go_to_estate_main_from_booking {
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
            name: Notification.Name(rawValue: BROADCAST_ESTATE_CHANGE_LANGUAGE),
            object: nil
        )
    }
    
    private func setupUI() {
//        let fullText = setLocale(name: "IN_WAREHOUSES_YOUR_CITY").replacingOccurrences(of: "{number}", with:  String(product.quantity))
//        let attributedString = NSMutableAttributedString(string: fullText)
//        
//        // Диапазон числа 23
//        let range = (fullText as NSString).range(of:  String(product.quantity))
//        
//        // Применяем атрибуты к числу 23
//        attributedString.addAttributes([
//            NSAttributedString.Key.foregroundColor: UIColor.appColorGreen,  // Цвет числа
//            NSAttributedString.Key.font: UIFont.init(name: "Rubik-Regular", size: 14)!  // Шрифт
//        ], range: range)
//        
//        stockLabel.attributedText = attributedString
        addressLabel.textColor = .appColorTextDark
        addressLabel.numberOfLines = 0
        addressLabel.font = UIFont.init(name: "Rubik-Regular", size: 12)
        
        
        selectButton.setTitleColor(UIColor.appColorWhite, for: .normal)
        selectButton.setTitle(setLocale(name: "TO_SELECT"), for: .normal)
        selectButton.titleLabel?.font = UIFont.init(name: "Rubik-Regular", size: 14)
        selectButton.backgroundColor = .appColorPurple
        selectButton.clipsToBounds = true
        selectButton.layer.cornerRadius = 12
    }
    
    var currentMapDetail: VelosharingMapDetail?
    private func setAttributedText(marker: GMSMarker) {
        if withButtomSelectView {
            if let mapDetail = mapDetails.first(where: { $0.lat == marker.position.latitude && $0.lng == marker.position.longitude && $0.name == marker.title }) {
                
                self.currentMapDetail = mapDetail
                
                let fullText = String(mapDetail.name + "\n" + mapDetail.address + "\n" + setLocale(name: "IN_WAREHOUSE_PCS").replacingOccurrences(of: "{number}", with: String(mapDetail.quantity)) + "\n" + mapDetail.workingTime)
                
                let attributedString = NSMutableAttributedString(string: fullText)
                
                
                let nameRange = (fullText as NSString).range(of: mapDetail.name)
                
                attributedString.addAttributes([
                    NSAttributedString.Key.foregroundColor: UIColor.appColorTextDark,
                    NSAttributedString.Key.font: UIFont.init(name: "Rubik-Regular", size: 14)!
                ], range: nameRange)
                
                
                let addressRange = (fullText as NSString).range(of: mapDetail.address)
                
                attributedString.addAttributes([
                    NSAttributedString.Key.foregroundColor: UIColor.appColorTextDark,
                    NSAttributedString.Key.font: UIFont.init(name: "Rubik-Regular", size: 12)!
                ], range: addressRange)
                
                let countRange = (fullText as NSString).range(of: setLocale(name: "IN_WAREHOUSE_PCS").replacingOccurrences(of: "{number}", with: String(mapDetail.quantity)))
                
                attributedString.addAttributes([
                    NSAttributedString.Key.foregroundColor: UIColor.appColorGreen,
                    NSAttributedString.Key.font: UIFont.init(name: "Rubik-Regular", size: 14)!
                ], range: countRange)
                
                let workRange = (fullText as NSString).range(of: mapDetail.workingTime)
                
                attributedString.addAttributes([
                    NSAttributedString.Key.foregroundColor: UIColor.appColorTextMiddle,
                    NSAttributedString.Key.font: UIFont.init(name: "Rubik-Regular", size: 12)!
                ], range: workRange)
                
                addressLabel.attributedText = attributedString
                bottomView.isHidden = false
                
            }
        }
    }
    
    @IBAction func selectAddressButtonPressed(_ sender: UIButton) {
        guard let currentMapDetail = currentMapDetail else { return }
        didSelectedAddress?(currentMapDetail)
        self.dismiss(animated: true)
    }
    
    // Закрытие формы
    @objc func closeActivity(notification: NSNotification) {
        let answer: String = notification.userInfo?["answer"] as! String
        if answer == self.ACTIVITY_NAME {
            self.backFunction()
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
        DispatchQueue.main.async {
            self.camera = nil
            
            if let mapView = self.mapView {
                mapView.delegate = nil
                mapView.clear()
                mapView.selectedMarker = nil
                mapView.removeFromSuperview()
                self.mapView = nil
            }
            
            self.map = nil
            
            // Возврат назад в навигационном контроллере
            self.dismiss(animated: true)
        }
    }
    
    @IBOutlet weak var changeMapTypeButton: MKButton!
    var mapTypeHybrid: Bool = false
    @IBAction func changeMapTypeButton_Click(_ sender: Any) {
        GloVar.shared.delay(changeMapTypeButton.rippleDuration) {
            if self.map == nil {
                return
            }
            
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
            if self.map == nil {
                return
            }
            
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
            if self.map == nil {
                return
            }
            
            if self.camera!.zoom > MAP_MIN_ZOOM {
                self.setMapOnPosition(
                    lat: self.mapView!.camera.target.latitude,
                    lng: self.mapView!.camera.target.longitude,
                    zoom: self.mapView!.camera.zoom - 1
                )
            }
        }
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
            self.mapView!.delegate = self
            self.map.addSubview(self.mapView!)
            
            if let store = self.store {
                let marker = GMSMarker()
                marker.map = self.mapView!
                marker.position = CLLocationCoordinate2D(latitude: store.lat, longitude: store.lng)
                marker.title = store.name
                marker.snippet = "\(store.address)"
                marker.icon = imageWithImage(
                    image: UIImage(named: "marker_velosharing")!,
                    scaledToSize: CGSize(width: 45.0, height: 50.0)
                )
                
                self.setMapOnPosition(lat: store.lat, lng: store.lng, zoom: self.MY_ZOOM)
            } else {
                self.getVelosharingPins()
            }
        })
    }
    
    var mapDetails = [VelosharingMapDetail]()
    private func getVelosharingPins() {
        let velosharing = Velosharing()
        velosharing.getVelosharingProductDetailMapFromServer(activity: self,
                                                             id: String(id),
                                                             params: "") { result in
            guard let dataArray = result as? [[String: Any]] else { 
                ProgressHUD.dismiss()
                return
            }
            
            self.mapDetails = dataArray.compactMap { VelosharingMapDetail(dictionary: $0) }
            
            DispatchQueue.main.async {
                self.addMarkersToMap()
                ProgressHUD.dismiss()
            }
            
        } error: { error in
            print(error)
            DispatchQueue.main.async {
                self.showErrorAlert(error: error)
                ProgressHUD.dismiss()
            }
        }
    }
    
    private func addMarkersToMap() {
        for detail in mapDetails {
            let marker = GMSMarker()
            marker.map = mapView!
            marker.position = CLLocationCoordinate2D(latitude: detail.lat, longitude: detail.lng)
            marker.title = detail.name
            marker.snippet = "\(detail.address)\n\(detail.workingTime)"
            marker.icon = imageWithImage(
                image: UIImage(named: "marker_velosharing")!,
                scaledToSize: CGSize(width: 45.0, height: 50.0)
            )
            
        }
        
        // Если нужно установить камеру на первую точку
        if let firstDetail = mapDetails.first {
            setMapOnPosition(lat: firstDetail.lat, lng: firstDetail.lng, zoom: MY_ZOOM)
        }
    }
    
    func mapView(_ mapView: GMSMapView, didTap marker: GMSMarker) -> Bool {
        setAttributedText(marker: marker)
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
    
    func mapView(_ mapView: GMSMapView, didTapAt coordinate: CLLocationCoordinate2D) {
    }
    // ******************************************
    // КАРТА (КОНЕЦ)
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
