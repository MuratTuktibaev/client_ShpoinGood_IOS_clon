//
//  EstateToRentPageMapViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 23.07.2023.
//

import Foundation
import UIKit
import AVFoundation
import RippleEffect
import GoogleMaps
import GoogleMapsUtils
import CoreLocation
import ProgressHUD

class EstateToRentPageMapViewController: UIViewController, CLLocationManagerDelegate, GMSMapViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateToRentPageMapVC"
    
    var IS_SHOWN = false

    var camera: GMSCameraPosition?
    var mapView: GMSMapView?
    @IBOutlet weak var map: UIView!
    
    var MY_ZOOM: Float = MAP_DEFAULT_ZOOM
    var FROM_ACTIVITY = ""
    
    var parentVC: EstateToRentPageViewController?
    var map_objects = Array<[String: Any]>()
    var markers = Array<GMSMarker>()
    var field: [String: Any]?
    
    @IBOutlet weak var bottomGradientView: UIImageView!
    @IBOutlet weak var bottomView: UIView!
    
    @IBOutlet weak var photoImageBackView: RoundedUIView!
    @IBOutlet weak var photoImageView: UIImageView!
    @IBOutlet weak var verifiedBackView: RoundedUIView!
    @IBOutlet weak var verifiedLabel: UILabel!
    @IBOutlet weak var premiumImageView: UIImageView!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var propertiesLabel: UILabel!
    @IBOutlet weak var addressLabel: UILabel!
    
    var current_item_index = -1
    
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
        
        // Скрываем окно информации об объекте
        self.bottomGradientView.isHidden = true
        self.bottomView.isHidden = true
        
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
        
        DispatchQueue.main.async(execute: {
            if GloVar.shared.estate_back_active {
                self.mainPageIcon.image = UIImage(named: "icon_back_main_button_active")
                self.mainPageLabel.textColor = COLOR_APP_TEXT_MIDDLE
            } else {
                self.mainPageIcon.image = UIImage(named: "icon_back_main_button_unactive")
                self.mainPageLabel.textColor = COLOR_APP_LIGHT_GREY
            }
            self.mainPageIcon.clipsToBounds = true
            self.mainPageLabel.clipsToBounds = true
        })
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

            if self.markers.count > 0 {
                for i in 0...self.markers.count - 1 {
                    self.markers[i].icon = nil
                    self.markers[i].map?.delegate = nil
                    self.markers[i].map = nil
                    self.markers[i].position = CLLocationCoordinate2D()
                    self.markers[i].title = nil
                    self.markers[i].snippet = nil
                }
            }
            self.markers = Array<GMSMarker>()
            
            self.mapView!.delegate = nil
            self.mapView!.clear()
            self.mapView!.selectedMarker = nil
            self.mapView!.removeFromSuperview()
            self.mapView = nil
            self.map.removeFromSuperview()
            self.map = nil
            
            self.field = nil

            self.parentVC?.mapVC = nil
            self.parentVC?.refreshList(clear: true)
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
    
    @IBOutlet weak var openToRentItemButton: MKButton!
    @IBAction func openToRentItemButton_Click(_ sender: Any) {
        GloVar.shared.delay(openToRentItemButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "EstateToRentItemVC") as? EstateToRentItemViewController
                vc!.item_id = self.field!["id"] as? Int
                self.present(
                    vc!,
                    animated: true,
                    completion: {
                        ProgressHUD.dismiss()
                    }
                )
            })
        }
    }
    
    @IBOutlet weak var favoriteImageView: UIImageView!
    @IBOutlet weak var setFavoriteButton: MKButton!
    @IBAction func setFavoriteButton_Click(_ sender: Any) {
        GloVar.shared.delay(setFavoriteButton.rippleDuration) {
            let favorite = FavoriteEstate()
            let favorite_list = favorite.getSavedFavoriteList()
            
            var in_favorite = false
            var in_favorite_index = -1
            if favorite_list.count > 0 {
                for i in 0...favorite_list.count - 1 {
                    if (
                        favorite_list[i]["id"] as! Int == self.field!["id"] as! Int &&
                        favorite_list[i]["country_id"] as! Int == self.field!["country_id"] as! Int
                    ) {
                        in_favorite = true
                        in_favorite_index = i
                        break
                    }
                }
            }
            
            var new_favorite_list = Array<[String: Any]>()
            if in_favorite {
                self.field!["favorite"] = false
                for j in 0...favorite_list.count - 1 {
                    if j != in_favorite_index {
                        new_favorite_list.append(favorite_list[j])
                    }
                }
                DispatchQueue.main.async(execute: {
                    self.favoriteImageView.image = UIImage(named: "icon_favorite_unactive.png")
                })
            } else {
                self.field!["favorite"] = true
                
                if favorite_list.count > 0 {
                    for j in 0...favorite_list.count - 1 {
                        new_favorite_list.append(favorite_list[j])
                    }
                }
                new_favorite_list.append(self.field!)
                DispatchQueue.main.async(execute: {
                    self.favoriteImageView.image = UIImage(named: "icon_favorite_active.png")
                })
            }
            favorite.saveFavoriteList(favorite_list: new_favorite_list)
        }
    }
    
    @IBOutlet weak var backToListLabel: UILabel!
    @IBOutlet weak var backToListButton: MKButton!
    @IBAction func backToListButton_Click(_ sender: Any) {
        GloVar.shared.delay(backToListButton.rippleDuration) {
            self.backFunction()
        }
    }
    
    // ******************************************
    
    @IBOutlet weak var mainPageIcon: UIImageView!
    @IBOutlet weak var mainPageLabel: UILabel!
    @IBOutlet weak var mainPageButton: MKButton!
    @IBAction func mainPageButton_Click(_ sender: Any) {
        GloVar.shared.delay(mainPageButton.rippleDuration) {
            self.parentVC?.performSegueToReturnBack()
            self.performSegueToReturnBack()
        }
    }
    
    @IBOutlet weak var toRentPageIcon: UIImageView!
    @IBOutlet weak var toRentPageLabel: UILabel!
    @IBOutlet weak var toRentPageButton: MKButton!
    @IBAction func toRentPageButton_Click(_ sender: Any) {
        GloVar.shared.delay(toRentPageButton.rippleDuration) {
            // Заглушка
        }
    }
    
    @IBOutlet weak var favoritePageIcon: UIImageView!
    @IBOutlet weak var favoritePageLabel: UILabel!
    @IBOutlet weak var favoritePageButton: MKButton!
    @IBAction func favoritePageButton_Click(_ sender: Any) {
        GloVar.shared.delay(favoritePageButton.rippleDuration) {
            
            let nc = NotificationCenter.default
            nc.post(name: NSNotification.Name(BROADCAST_OPEN_ESTATE_FAVORITE_PAGE), object: nil, userInfo: nil)
            GloVar.shared.go_to_main_from_basket = false
            
            self.performSegueToReturnBack()

        }
    }
    
    @IBOutlet weak var rentOutPageIcon: UIImageView!
    @IBOutlet weak var rentOutPageLabel: UILabel!
    @IBOutlet weak var rentOutPageButton: MKButton!
    @IBAction func rentOutPageButton_Click(_ sender: Any) {
        GloVar.shared.delay(rentOutPageButton.rippleDuration) {
            let nc = NotificationCenter.default
            nc.post(name: NSNotification.Name(BROADCAST_OPEN_ESTATE_RENT_OUT_PAGE), object: nil, userInfo: nil)
            GloVar.shared.go_to_main_from_basket = false
            
            self.performSegueToReturnBack()
            
        }
    }

    @IBOutlet weak var profilePageIcon: UIImageView!
    @IBOutlet weak var profilePageLabel: UILabel!
    @IBOutlet weak var profilePageButton: MKButton!
    @IBAction func profilePageButton_Click(_ sender: Any) {
        GloVar.shared.delay(profilePageButton.rippleDuration) {
            let nc = NotificationCenter.default
            nc.post(name: NSNotification.Name(BROADCAST_OPEN_ESTATE_PROFILE_PAGE), object: nil, userInfo: nil)
            GloVar.shared.go_to_main_from_basket = false
            
            self.performSegueToReturnBack()
            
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
            self.mainPageLabel.text = setEstateLocale(name: "MAIN")
            self.toRentPageLabel.text = setEstateLocale(name: "TO_RENT")
            self.favoritePageLabel.text = setEstateLocale(name: "FAVORITES")
            self.rentOutPageLabel.text = setEstateLocale(name: "RENT_OUT")
            self.profilePageLabel.text = setEstateLocale(name: "PROFILE")
            
            self.backToListLabel.text = setEstateLocale(name: "LIST")
            self.verifiedLabel.text = setEstateLocale(name: "CHECKED")
        })
    }
    
    func refreshMarkers() {
        if self.markers.count > 0 {
            for i in 0...self.markers.count - 1 {
                self.markers[i].icon = nil
                self.markers[i].map?.delegate = nil
                self.markers[i].map = nil
                self.markers[i].position = CLLocationCoordinate2D()
                self.markers[i].title = nil
                self.markers[i].snippet = nil
            }
        }
        self.markers = Array<GMSMarker>()
        
        if self.map_objects.count > 0 {
            for i in 0...self.map_objects.count - 1 {
                let map_object = self.map_objects[i]
                let map_object_lat = Double(map_object["lat"] as! String)
                let map_object_lng = Double(map_object["lng"] as! String)
                guard
                      let latStr = map_object["lat"] as? String,
                      let lngStr = map_object["lng"] as? String,
                      let lat = Double(latStr),
                      let lng = Double(lngStr)
                  else {
                      print("⚠️ Пропущен объект с неверными координатами: \(map_object)")
                      continue // ⬅️ пропускаем итерацию, если координаты некорректны
                  }
                let marker = GMSMarker()
                marker.position = CLLocationCoordinate2D.init(
                    latitude: map_object_lat!,
                    longitude: map_object_lng!
                )
                marker.map = self.mapView
                marker.title = map_object["price_label"] as? String
                marker.snippet = map_object["address"] as? String
                marker.icon = imageWithImage(
                    image: UIImage(named: "marker_estate.png")!,
                    scaledToSize: CGSize(width: 45.0, height: 50.0)
                )
                marker.userData = i
                self.markers.append(marker)
                
                if i == 0 {
                    self.setMapOnPosition(
                        lat: map_object_lat!,
                        lng: map_object_lng!,
                        zoom: self.MY_ZOOM
                    )
                }
            }
        }
        
        ProgressHUD.dismiss()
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
            weak var delegate: EstateToRentPageMapViewController? = self
            self.mapView!.delegate = delegate
            self.map.addSubview(self.mapView!)
            
            self.refreshMarkers()
        })
    }

    func mapView(_ mapView: GMSMapView, didTap marker: GMSMarker) -> Bool {
        
        DispatchQueue.main.async(execute: {
            let index = marker.userData as! Int
            let field = self.map_objects[index]
            
            // Устанавливаем картинку
            self.photoImageView.layer.cornerRadius = 12
            self.photoImageView.layer.masksToBounds = true
            let images = field["images"] as! Array<String>
            if images.count > 0 {
                self.photoImageView.downloaded(from: images[0], contentMode: .scaleAspectFill, no_photo: "no_photo_point.png")
            } else {
                self.photoImageView.image = UIImage(named: "no_photo_point")
            }
            
            // Проверено
            self.verifiedLabel.text = setEstateLocale(name: "CHECKED")
            if field["verified"] as! Bool {
                self.verifiedBackView.isHidden = false
            } else {
                self.verifiedBackView.isHidden = true
            }
            
            // Премиум
            if field["premium"] as! Bool {
                self.premiumImageView.isHidden = false
            } else {
                self.premiumImageView.isHidden = true
            }
            
            // Цена
            self.priceLabel.text = field["price_label"] as? String
            
            // Свойства
            let dot = " \u{25CF} "
            var properties = ""
            let properties_array = field["properties"] as! Array<String>
            if properties_array.count > 0 {
                for j in 0...properties_array.count - 1 {
                    if j == 0 {
                        properties = properties_array[j]
                    } else {
                        properties = properties + dot +  properties_array[j]
                    }
                }
            }
            self.propertiesLabel.text = properties
            
            // Адрес
            self.addressLabel.text = field["address"] as? String
            
            // Избранные
            if field["favorite"] as! Bool {
                self.favoriteImageView.image = UIImage(named: "icon_favorite_active")
            } else {
                self.favoriteImageView.image = UIImage(named: "icon_favorite_unactive")
            }
            
            self.field = field
            
            // Показываем окно информации об объекте
            self.bottomGradientView.isHidden = false
            self.bottomView.isHidden = false
        })
        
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
        // Скрываем окно информации об объекте
        self.bottomGradientView.isHidden = true
        self.bottomView.isHidden = true
        self.field = nil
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
