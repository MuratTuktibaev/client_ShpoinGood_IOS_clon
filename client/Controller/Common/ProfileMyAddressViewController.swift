//
//  ProfileMyAddressViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 13.08.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class ProfileMyAddressNothingCell: UITableViewCell {
    @IBOutlet weak var txtLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyAddressViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Текст
            self.txtLabel.text = setLocale(name: "NOTHING_HERE")
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyAddressViewController?
}

class ProfileMyAddressCell: UITableViewCell {
    @IBOutlet weak var flagImage: UIImageView!
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var cityLabel: UILabel!
    
    @IBOutlet weak var editAddressButton: MKButton!
    @IBAction func editAddressButton_Click(_ sender: Any) {
        GloVar.shared.delay(editAddressButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "ProfileMyAddressEditVC") as! ProfileMyAddressEditViewController
                vc.my_address_list = self.vc!.my_address_list
                vc.current_address = self.field
                self.vc!.present(
                    vc,
                    animated: true,
                    completion: {
                        ProgressHUD.dismiss()
                    }
                )
            })
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: ProfileMyAddressViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        // Картинка
        self.flagImage.downloaded(
            from: self.field!["country_flag"] as! String,
            contentMode: .scaleAspectFill,
            no_photo: "no_photo_offer.png"
        )
        
        DispatchQueue.main.async(execute: {
            // Адрес
            self.addressLabel.text = self.field!["address"] as? String
            
            // Город
            self.cityLabel.text = self.field!["city"] as? String
            let country = Country()
            let current_country = country.getCurrentCountry()
            if current_country["id"] as! Int == self.field!["country_id"] as! Int {
                // Адрес
                self.addressLabel.textColor = .appColorPurple
            } else {
                // Адрес
                self.addressLabel.textColor = .appColorTextDark
                
            }
            
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyAddressViewController?
}

class ProfileMyAddressViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "ProfileMyAddressVC"
    
    var IS_SHOWN = false
    
    var my_address_list = Array<[String: Any]>()
    
    var can_refresh = true
    
    @IBOutlet weak var headerLabel: UILabel!
    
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
        
        DispatchQueue.main.async(execute: {
            // Устанавливаем надписи элементов
            self.setCurrentText()
            
            // Обновление списка
            if #available(iOS 10.0, *) {
                self.table_view.refreshControl = self.refresh_control
            } else {
                self.table_view.addSubview(self.refresh_control)
            }
            self.refresh_control.tintColor = COLOR_APP_PURPLE
            self.refresh_control.addTarget(self, action: #selector(self.refreshTable), for: .valueChanged)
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
        
        let profile = Profile()
        let cabinet_token = profile.getCabinetToken()
        if cabinet_token == "" {
            self.backFunction()
            return
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        self.refreshAddressList()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        // GloVar.shared.FOREGROUND_VC = nil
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
    @IBOutlet weak var backButton: MKButton!
    @IBAction func backButton_Click(_ sender: Any) {
        GloVar.shared.delay(backButton.rippleDuration) {
            self.backFunction()
        }
    }
    
    func backFunction() {
        self.performSegueToReturnBack()
    }

    @IBOutlet weak var newAddressButton: MKButton!
    @IBAction func newAddressButton_Click(_ sender: Any) {
        GloVar.shared.delay(newAddressButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "ProfileMyAddressEditVC") as! ProfileMyAddressEditViewController
                vc.my_address_list = self.my_address_list
                self.present(
                    vc,
                    animated: true,
                    completion: {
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
        self.headerLabel.text = setLocale(name: "MY_ADDRESSES")
        
        self.newAddressButton.setTitle(setLocale(name: "NEW_ADDRESS"), for: .normal)
    }
    
    func refreshAddressList() {
        self.can_refresh = false
        
        let profile = Profile()
        profile.getProfileAddressListFromServer(
            activity: self,
            params: "",
            success: {address_data in
                self.my_address_list = address_data
                
                DispatchQueue.main.async(execute: {
                    self.LIST = Array<[String: Any]>()
                    
                    if address_data.count > 0 {
                        for i in 0...address_data.count - 1 {
                            var item = address_data[i]
                            item["cell"] = "my_address_cell"
                            item["height"] = CGFloat(0)
                            self.LIST.append(item)
                        }
                    } else {
                        var item = [String: Any]()
                        item["cell"] = "nothing_cell"
                        item["height"] = CGFloat(300)
                        self.LIST.append(item)
                    }
                    self.table_view.reloadData()
                    self.refresh_control.endRefreshing()
                    self.can_refresh = true
                })
            },
            error: {error in
                DispatchQueue.main.async(execute: {
                    self.showErrorAlert(error: error)
                    self.refresh_control.endRefreshing()
                    self.can_refresh = true
                })
            }
        )
    }

    @IBOutlet weak var table_view: UITableView!
    var LIST = Array<[String: Any]>()
    let refresh_control = UIRefreshControl()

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
        
        if row["cell"] as! String == "nothing_cell" {
            (cell as! ProfileMyAddressNothingCell).refreshField(field: row, index: indexPath.row, vc: self)
        } else {
            (cell as! ProfileMyAddressCell).refreshField(field: row, index: indexPath.row, vc: self)
        }
        
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

    }
    
    @objc private func refreshTable(_ sender: Any) {
        if self.can_refresh == false {
            return
        }
        
        self.refreshAddressList()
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
