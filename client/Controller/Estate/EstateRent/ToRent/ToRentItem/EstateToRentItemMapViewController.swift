//
//  EstateToRentItemMapViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 31.07.2023.
//

import Foundation
import UIKit
import AVFoundation
import RippleEffect
import GoogleMaps
import GoogleMapsUtils
import CoreLocation
import ProgressHUD

class EstateToRentItemMapViewController: UIViewController, CLLocationManagerDelegate, GMSMapViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateToRentItemMapVC"
    
    var IS_SHOWN = false

    var camera: GMSCameraPosition?
    var mapView: GMSMapView?
    @IBOutlet weak var map: UIView!
    
    var MY_ZOOM: Float = MAP_DEFAULT_ZOOM
    var FROM_ACTIVITY = ""
    
    var parentVC: EstateToRentItemViewController?
    var marker: GMSMarker?
    
    var lat: Double?
    var lng: Double?
    var title_text: String?
    var snippet_text: String?
    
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
        DispatchQueue.main.async(execute: {
            self.camera = nil

            self.marker!.icon = nil
            self.marker!.map?.delegate = nil
            self.marker!.map = nil
            self.marker!.position = CLLocationCoordinate2D()
            self.marker!.title = nil
            self.marker!.snippet = nil
            self.marker = GMSMarker()
            
            self.mapView!.delegate = nil
            self.mapView!.clear()
            self.mapView!.selectedMarker = nil
            self.mapView!.removeFromSuperview()
            self.mapView = nil
            self.map.removeFromSuperview()
            self.map = nil

            self.performSegueToReturnBack()
        })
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
            weak var delegate: EstateToRentItemMapViewController? = self
            self.mapView!.delegate = delegate
            self.map.addSubview(self.mapView!)
            
            self.marker = GMSMarker()
            self.marker!.position = CLLocationCoordinate2D.init(
                latitude: self.lat!,
                longitude: self.lng!
            )
            self.marker!.map = self.mapView
            self.marker!.title = self.title_text
            self.marker!.snippet = self.snippet_text
            self.marker!.icon = imageWithImage(
                image: UIImage(named: "marker_estate.png")!,
                scaledToSize: CGSize(width: 45.0, height: 50.0)
            )
            
            self.setMapOnPosition(lat: self.lat!, lng: self.lng!, zoom: self.MY_ZOOM)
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
