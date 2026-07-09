//
//  EstateBottomSheetCountryListViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 19.07.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateBottomSheetCountryListCheckedCell: UITableViewCell {
    
    @IBOutlet weak var nameCountryLabel: UILabel!
    @IBOutlet weak var selectCountryButton: MKButton!
    @IBAction func selectCountryButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectCountryButton.rippleDuration) {

            //self.vc?.parentVC?.current_country = self.field!
            //self.vc?.parentVC?.changeFlag()
            self.vc?.performSegueToReturnBack()
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateBottomSheetCountryListViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            self.nameCountryLabel.text = self.field!["name"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateBottomSheetCountryListViewController?
}

class EstateBottomSheetCountryListCell: UITableViewCell {
    @IBOutlet weak var nameCountryLabel: UILabel!
    @IBOutlet weak var selectCountryButton: MKButton!
    @IBAction func selectCountryButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectCountryButton.rippleDuration) {
            
            let country = CountryEstate()
            self.vc?.parentVC?.estate_current_country = self.field!
            country.saveCurrentCountry(country: self.field!)
            
            country.getCountryListFromServer(
                activity: self.vc!,
                params: "",
                success: { country_data in
                    DispatchQueue.main.async(execute: {
                        if country_data.count > 0 {
                            for i in 0...country_data.count - 1 {
                                if self.field!["iso"] as! String == country_data[i]["iso"] as! String {
                                    
                                    if let secParentVC = self.vc?.secParentVC {
                                        self.vc?.secParentVC?.estate_current_country = country_data[i]
                                        country.saveCurrentCountry(country: country_data[i])
                                        
                                        self.vc?.secParentVC?.filters = Array<[String: Any]>()
                                        GloVar.shared.setPref(key: PREF_REALTY_TO_BUY_FILTER, value: "[]")
                                        
                                        self.vc?.secParentVC?.filters_short = Array<[String: Any]>()
                                        GloVar.shared.setPref(key: PREF_REALTY_TO_BUY_FILTER_SHORT, value: "[]")
                                        
                                        self.vc?.secParentVC?.getSettingsEstateFromServer()
                                        self.vc?.secParentVC?.setCurrentText()
                                        self.vc?.secParentVC?.refreshList(clear: true)
                                        
                                        self.vc?.secParentVC?.changeFlag()
                                        self.vc?.performSegueToReturnBack()
                                        return
                                    }
                                    
                                    self.vc?.parentVC?.estate_current_country = country_data[i]
                                    country.saveCurrentCountry(country: country_data[i])
                                    
                                    self.vc?.parentVC?.filters = Array<[String: Any]>()
                                    GloVar.shared.setPref(key: PREF_ESTATE_TO_RENT_FILTER, value: "[]")
                                    
                                    self.vc?.parentVC?.filters_short = Array<[String: Any]>()
                                    GloVar.shared.setPref(key: PREF_ESTATE_TO_RENT_FILTER_SHORT, value: "[]")
                                    
                                    self.vc?.parentVC?.getSettingsEstateFromServer()
                                    self.vc?.parentVC?.setCurrentText()
                                    self.vc?.parentVC?.refreshList(clear: true)
                                    
                                    self.vc?.parentVC?.changeFlag()
                                    self.vc?.performSegueToReturnBack()
                                    
                                    break
                                }
                            }
                        }
                    })
                },
                error: { error in
                    self.vc!.showErrorAlert(error: error)
                }
            )
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateBottomSheetCountryListViewController) {

        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            self.nameCountryLabel.text = self.field!["name"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateBottomSheetCountryListViewController?
}

class EstateBottomSheetCountryListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateBottomSheetCountryListVC"
    
    var IS_SHOWN = false
    
    weak var parentVC: EstateToRentPageViewController?
    weak var secParentVC: RealtyToBuyPageViewController?
    
    @IBOutlet weak var backView: UIView!
    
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
        self.setCurrentText()
        
        // Фон всплывающего окна
        self.backView.layer.masksToBounds = true
        self.backView.layer.cornerRadius = 12
        self.backView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
        if GloVar.shared.go_to_main_from_basket {
            DispatchQueue.main.async(execute: {
                self.performSegueToReturnBack()
                self.parentVC?.backFunction()
                self.parentVC = nil
                self.secParentVC = nil
            })
            return
        }
        
        if GloVar.shared.go_to_estate_main_from_booking {
            DispatchQueue.main.async(execute: {
                self.performSegueToReturnBack()
                self.parentVC?.backFunction()
                self.parentVC = nil
                self.secParentVC = nil
            })
            return
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self

        // Список стран
        self.showCountryList()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        // GloVar.shared.FOREGROUND_VC = nil
        self.parentVC = nil
        self.secParentVC = nil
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
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        
    }
    
    func showCountryList() {
        let country = CountryEstate()
        let current_country = country.getCurrentCountry()
        let country_list = country.getSavedCountryList()
        self.LIST = Array<[String: Any]>()
        if country_list.count > 0 {
            for i in 0...country_list.count - 1 {
                if country_list[i]["has_estate"] as! Bool {
                    var item = country_list[i]
                    item["height"] = CGFloat(50) as Any
                    if current_country["iso"] as! String == item["iso"] as! String {
                        item["cell"] = "bottom_sheet_check_list_cell" as Any
                    } else {
                        item["cell"] = "bottom_sheet_list_cell" as Any
                    }
                    self.LIST.append(item)
                }
            }
        }
        DispatchQueue.main.async(execute: {
            self.table_view.reloadData()
        })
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
      
        if row["cell"] as! String == "bottom_sheet_list_cell" {
            (cell as! EstateBottomSheetCountryListCell).refreshField(
                field: row,
                index: indexPath.row,
                vc: self
            )
        } else {
            (cell as! EstateBottomSheetCountryListCheckedCell).refreshField(
                field: row,
                index: indexPath.row,
                vc: self
            )
        }
        
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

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
