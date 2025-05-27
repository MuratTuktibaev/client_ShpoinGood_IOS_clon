//
//  BottomSheetAddressListViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 05.07.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import CoreLocation

class BottomSheetAddressListCheckedCell: UITableViewCell {
    @IBOutlet weak var nameCityLabel: UILabel!
    @IBOutlet weak var nameAddressLabel: UILabel!
    @IBOutlet weak var selectAddressButton: MKButton!
    @IBAction func selectAddressButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectAddressButton.rippleDuration) {
            let geo = Geo()
            geo.saveDefaultDeliveryAddress(address: self.field!)
            self.vc?.parentVC?.refreshPage()
            self.vc?.performSegueToReturnBack()
        }
    }

    @IBOutlet weak var editImageView: UIImageView!
    @objc private func didTapView(_ tap: UITapGestureRecognizer) {
        self.vc?.openSearchAddress(address: field!)
    }
    
    func refreshField(field: [String: Any], index: Int, vc: BottomSheetAddressListViewController) {
        DispatchQueue.main.async(execute: {
            self.nameAddressLabel.text = field["short"] as? String
            let geo = Geo()
            let current_address = geo.getDefaultDeliveryAddress()
            self.nameCityLabel.text = current_address["city"] as? String
        })
        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(didTapView(_:)))
        self.editImageView.isUserInteractionEnabled = true
        self.editImageView.addGestureRecognizer(tapGestureRecognizer)
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: BottomSheetAddressListViewController?
}

class BottomSheetAddressListCell: UITableViewCell {
    @IBOutlet weak var nameCityLabel: UILabel!
    @IBOutlet weak var nameAddressLabel: UILabel!
    @IBOutlet weak var selectAddressButton: MKButton!
    @IBAction func selectAddressButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectAddressButton.rippleDuration) {
            let geo = Geo()
            geo.saveDefaultDeliveryAddress(address: self.field!)
            self.vc?.parentVC?.refreshPage()
            self.vc?.performSegueToReturnBack()
        }
    }
    @IBOutlet weak var deleteAddressButton: MKButton!
    @IBAction func deleteAddressButton_Click(_ sender: Any) {
        GloVar.shared.delay(deleteAddressButton.rippleDuration) {
            let geo = Geo()

            var new_saved_address_list = Array<[String: Any]>()
            let current_delivery_address_list = geo.getDeliveryAddressList()
            if current_delivery_address_list.count > 0 {
                for i in 0...current_delivery_address_list.count - 1 {
                    if (
                        self.field!["address"] as! String == current_delivery_address_list[i]["address"] as! String &&
                        self.field!["short"] as! String == current_delivery_address_list[i]["short"] as! String &&
                        self.field!["city"] as! String == current_delivery_address_list[i]["city"] as! String &&
                        self.field!["country_id"] as! Int == current_delivery_address_list[i]["country_id"] as! Int
                    ) {
                        
                    } else {
                        new_saved_address_list.append(current_delivery_address_list[i])
                    }
                }
            }
            geo.saveDeliveryAddressList(address_list: new_saved_address_list)
            self.vc?.parentVC?.refreshPage()
            self.vc?.performSegueToReturnBack()
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: BottomSheetAddressListViewController) {
        DispatchQueue.main.async(execute: {
            self.nameAddressLabel.text = field["short"] as? String
            self.nameCityLabel.text = field["city"] as? String
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: BottomSheetAddressListViewController?
}

class BottomSheetAddressListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "BottomSheetAddressListVC"
    
    var IS_SHOWN = false
    
    var parentVC: MainPageViewController?
    
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var headerLabel: UILabel!
    
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (НАЧАЛО)
    // ******************************************
    override func viewDidLoad() {
        super.viewDidLoad()
        
        ProgressHUD.colorSpinner(COLOR_APP_PURPLE)
        ProgressHUD.colorHUD(COLOR_APP_PURPLE_LIGHT)

        GloVar.shared.CUR_ACTIVITY = ACTIVITY_NAME
    
        // Скрываем клавиатуру при нажатии на любое место
        self.hideKeyboardWhenTappedAround()

        // BROADCAST
        self.registerBroadcast()
        
        DispatchQueue.main.async(execute: {
            // Устанавливаем надписи элементов
            self.setCurrentText()
            
            // Фон всплывающего окна
            self.backView.layer.masksToBounds = true
            self.backView.layer.cornerRadius = 12
            self.backView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        })
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
        if GloVar.shared.go_to_main_from_basket {
            GloVar.shared.go_to_main_from_basket = false
            self.performSegueToReturnBack()
            return
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self

        // Список адресов
        self.showAddressList()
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
    @IBOutlet weak var addNewAddrssButton: MKButton!
    @IBAction func addNewAddrssButton_Click(_ sender: Any) {
        GloVar.shared.delay(addNewAddrssButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.parentVC!.requestMapLocation()
                self.performSegueToReturnBack()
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
        self.headerLabel.text = setLocale(name: "SELECT_ADDRESS")
        
        self.addNewAddrssButton.setTitle(setLocale(name: "NEW_ADDRESS"), for: .normal)
    }
    
    func showAddressList() {
        let country = Country()
        let current_country = country.getCurrentCountry()
        let geo = Geo()
        let current_delivery_address_list = geo.getDeliveryAddressList()
        let current_dafault_delivery_address = geo.getDefaultDeliveryAddress()
        self.LIST = Array<[String: Any]>()
        if current_delivery_address_list.count > 0 {
            for i in 0...current_delivery_address_list.count - 1 {
                var item = current_delivery_address_list[i]
                item["height"] = CGFloat(50) as Any
                if item["country_id"] is NSNull {
                    
                } else {
                    if current_country["id"] as! Int == item["country_id"] as! Int {
                        if (
                            current_dafault_delivery_address["address"] as! String == item["address"] as! String &&
                            current_dafault_delivery_address["short"] as! String == item["short"] as! String &&
                            current_dafault_delivery_address["city"] as! String == item["city"] as! String &&
                            current_dafault_delivery_address["country_id"] as! Int == item["country_id"] as! Int
                        ) {
                            item["cell"] = "bottom_sheet_check_list_cell" as Any
                        } else {
                            item["cell"] = "bottom_sheet_list_cell" as Any
                        }
                        self.LIST.append(item)
                    }
                }
            }
        }
        DispatchQueue.main.async(execute: {
            self.table_view.reloadData()
        })
    }
    
    func openSearchAddress(address: [String: Any]) {
        DispatchQueue.main.async(execute: {

            let vc = WelcomeMapVC()
            vc.modalPresentationStyle = .overFullScreen
            vc.find_address = address
          
            vc.OLD_COUNTRY = self.parentVC!.current_country
            vc.FROM_ACTIVITY = self.parentVC!.ACTIVITY_NAME
            self.present(
                vc,
                animated: true,
                completion: {
                    ProgressHUD.dismiss()
                }
            )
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
            (cell as! BottomSheetAddressListCell).refreshField(
                field: row,
                index: indexPath.row,
                vc: self
            )
        } else {
            (cell as! BottomSheetAddressListCheckedCell).refreshField(
                field: row,
                index: indexPath.row,
                vc: self
            )
        }
        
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
