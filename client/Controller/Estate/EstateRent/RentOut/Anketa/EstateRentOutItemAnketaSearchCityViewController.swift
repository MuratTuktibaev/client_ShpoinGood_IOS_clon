//
//  EstateRentOutItemAnketaSearchCityViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 10.08.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateRentOutItemAnketaSearchCityCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var cityButton: MKButton!
    @IBAction func cityButton_Click(_ sender: Any) {
        GloVar.shared.delay(cityButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                //if CLLocationManager.locationServicesEnabled() {
                    switch CLLocationManager.authorizationStatus() {
                    case .notDetermined:
                        self.vc!.locationManager.requestAlwaysAuthorization()
                        ProgressHUD.dismiss()
                        break
                    case .restricted, .denied:
                        
                        DispatchQueue.main.async(execute: {
                            let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutItemAnketaSearchAddressVC") as! EstateRentOutItemAnketaSearchAddressViewController
                            vc.current_city = self.field!
                            vc.parentVC = self.vc!
                            vc.FROM_ACTIVITY = self.vc!.ACTIVITY_NAME
                            self.vc!.present(
                                vc,
                                animated: true,
                                completion: {
                                    ProgressHUD.dismiss()
                                }
                            )
                        })

                        break
                    case .authorizedAlways, .authorizedWhenInUse:
                        
                        let alert = UIAlertController(
                            title: setEstateLocale(name: "NEW_ADDRESS"),
                            message: setEstateLocale(name: "SELECT_ADDRESS"),
                            preferredStyle: .alert
                        )
                        let cancelAction = UIAlertAction(
                            title: setEstateLocale(name: "CANCEL"),
                            style: .cancel,
                            handler: { _ in
                                alert.dismiss(animated: true)
                            }
                        )
                        let mapAction = UIAlertAction(
                            title: setEstateLocale(name: "ON_THE_MAP"),
                            style: .default,
                            handler: { _ in
                                ProgressHUD.show()
                                
                                DispatchQueue.main.async(execute: {
                                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutItemAnketaMapAddressVC") as! EstateRentOutItemAnketaMapAddressViewController
                                    vc.current_city = self.field!
                                    vc.parentVC = self.vc!
                                    vc.FROM_ACTIVITY = self.vc!.ACTIVITY_NAME
                                    self.vc!.present(
                                        vc,
                                        animated: true,
                                        completion: {
                                            ProgressHUD.dismiss()
                                        }
                                    )
                                })
                            }
                        )
                        let manuallyAction = UIAlertAction(
                            title: setEstateLocale(name: "MANUALLY"),
                            style: .default,
                            handler: { _ in
                                DispatchQueue.main.async(execute: {
                                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutItemAnketaSearchAddressVC") as! EstateRentOutItemAnketaSearchAddressViewController
                                    vc.current_city = self.field!
                                    vc.parentVC = self.vc!
                                    vc.FROM_ACTIVITY = self.vc!.ACTIVITY_NAME
                                    self.vc!.present(
                                        vc,
                                        animated: true,
                                        completion: {
                                            ProgressHUD.dismiss()
                                        }
                                    )
                                })
                            }
                        )
                        alert.addAction(cancelAction)
                        alert.addAction(mapAction)
                        alert.addAction(manuallyAction)
                        self.vc!.present(
                            alert,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )

                        break
                    @unknown default:
                        print("Location services are not enabled")
                        ProgressHUD.dismiss()
                    }
                //} else {
                    //print("Location services are not enabled")
                    //ProgressHUD.dismiss()
                //}
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateRentOutItemAnketaSearchCityViewController!) {
        
        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.field!["name"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: EstateRentOutItemAnketaSearchCityViewController?
}

class EstateRentOutItemAnketaSearchCityViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateRentOutItemAnketaSearchCityVC"
    
    var IS_SHOWN = false
    
    weak var parentVC: EstateRentOutItemAnketaViewController?
    
    var country_list = Array<[String: Any]>()
    var current_country = [String: Any]()
    
    var FROM_ACTIVITY = ""
    
    var total_count = 0
    var page_count = 0
    var page_current = 1
    var page_size = SEARCH_ESTATE_FILTER_CITY_RESULT_COUNT
    
    var can_refresh = true
    
    @IBOutlet weak var findCityTextField: UITextField!
    @IBAction func findCityTextField_Change(_ sender: Any) {
        self.refreshCityList(clear: true)
    }
    
    @IBOutlet weak var flagImage: UIImageView!
    
    let locationManager = CLLocationManager()
    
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

        // Поиск города
        let paddingLeftView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.findCityTextField.frame.height))
        let paddingRightView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 40, height: self.findCityTextField.frame.height))
        self.findCityTextField.leftView = paddingLeftView
        self.findCityTextField.leftViewMode = .always
        self.findCityTextField.rightView = paddingRightView
        self.findCityTextField.rightViewMode = .always
        self.findCityTextField.layer.cornerRadius = 12
        self.findCityTextField.layer.masksToBounds = true
        self.findCityTextField.clipsToBounds = true
        
        // Устанавливаем надписи элементов
        self.setCurrentText()

        // Флаг
        let country = CountryEstate()
        self.country_list = country.getSavedCountryList()
        self.current_country = country.getCurrentCountry()
        self.changeFlag()
        
        self.refreshCityList(clear: true)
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
        // GloVar.shared.FOREGROUND_VC = nil
        self.parentVC = nil
        super.viewWillDisappear(animated)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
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
    
    @IBOutlet weak var findCityClearButton: MKButton!
    @IBAction func findCityClearButton_Click(_ sender: Any) {
        GloVar.shared.delay(findCityClearButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.findCityTextField.text = ""
            })
            self.LIST = Array<[String: Any]>()
            self.refreshCityList(clear: true)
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
            self.findCityTextField.attributedPlaceholder = NSAttributedString(string: setEstateLocale(name: "ENTER_CITY"), attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_MIDDLE])
        })
    }

    func changeFlag() {
        let flag_url = self.current_country["flag"] as! String
        self.flagImage.downloaded(from: flag_url, contentMode: .scaleAspectFill, no_photo: "no_photo_offer.png")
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
    
    func refreshCityList(clear: Bool) {
        if self.can_refresh == false {
            return
        }
        
        ProgressHUD.show()

        self.can_refresh = false
        
        if clear {
            self.LIST = Array<[String: Any]>()
            self.page_current = 1
            DispatchQueue.main.async(execute: {
                self.table_view.reloadData()
            })
        }

        let city = CityEstate()
        
        var params = [String: Any]()
        params["name"] = self.findCityTextField.text ?? ""
        params["page_size"] = self.page_size
        params["page"] = self.page_current
        city.getActiveCitiesFromServer(
            activity: self,
            params: params,
            success: {city_data in
                let city_list = city_data["items"] as! Array<[String: Any]>
                
                self.total_count = city_data["total_count"] as! Int
                self.page_count = city_data["page_count"] as! Int
                self.page_current = city_data["page_current"] as! Int
                self.page_size = city_data["page_size"] as! Int

                if city_list.count > 0 {
                    for i in 0...city_list.count - 1 {
                        var item = city_list[i]
                        
                        item["cell"] = "city_cell"
                        item["height"] = CGFloat(0)
                        self.LIST.append(item)
                    }
                }
                
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                    self.can_refresh = true
                    ProgressHUD.dismiss()
                })
            },
            error: {error in
                self.showErrorAlert(error: error)
                self.can_refresh = true
                ProgressHUD.dismiss()
            }
        )
    }

    @IBOutlet weak var table_view: UITableView!
    var LIST = Array<[String: Any]>()
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return self.LIST.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        if self.LIST[indexPath.row]["height"] as! CGFloat > 0 {
            return self.LIST[indexPath.row]["height"] as! CGFloat
        } else {
            return UITableView.automaticDimension
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let row = self.LIST[indexPath.row]
        
        let cell = tableView.dequeueReusableCell(
            withIdentifier: row["cell"] as! String,
            for: indexPath
        )
      
        (cell as! EstateRentOutItemAnketaSearchCityCell).refreshField(
            field: row,
            index: indexPath.row,
            vc: self
        )
        
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let currentOffset = self.table_view.contentOffset.y
        let maximumOffset = self.table_view.contentSize.height - self.table_view.frame.size.height
        let deltaOffset = maximumOffset - currentOffset
        
        if deltaOffset <= 0 && self.table_view.contentOffset.y > 0 {
            if self.page_current < self.page_count {
                self.page_current = self.page_current + 1
                self.refreshCityList(clear: false)
            }
        }
    }
    // ******************************************
    // СПИСОК (КОНЕЦ)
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
