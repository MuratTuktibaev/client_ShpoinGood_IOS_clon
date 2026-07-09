//
//  RealtyToBuyItemTimeZoneViewController.swift
//  client
//
//  Created by Ualikhan Sabden on 20.02.2024.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
//EstateToRentFilterSearchCityViewController
class RealtyToBuyItemTimeZoneCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var cityButton: MKButton!
    @IBOutlet weak var checkIcon: UIImageView!
    @IBAction func cityButton_Click(_ sender: Any) {
        GloVar.shared.delay(cityButton.rippleDuration) {
            
            DispatchQueue.main.async(execute: {
                if let parentVC = self.vc?.parentVC {
                    parentVC.selectedTime = self.field
                    parentVC.buildPrepareRequest()
                    parentVC.buildAnketa()
                    
                } else if let secParentVC = self.vc?.secParentVC {
                    secParentVC.selectedTime = self.field
                    secParentVC.buildPrepareRequest()
                    secParentVC.buildAnketa()
                }
                
                self.vc!.performSegueToReturnBack()
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: RealtyToBuyItemTimeZoneViewController!) {
        
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = field["name"] as? String
            self.subtitleLabel.text = field["UTC"] as? String
        })
        
        if vc.selectedTime?["UTC"] as? String == field["UTC"] as? String && vc.selectedTime?["name"] as? String == field["name"] as? String {
            self.nameLabel.textColor = .appColorPurple
            self.subtitleLabel.textColor = .appColorPurple
            self.checkIcon.isHidden = false
        } else {
            self.nameLabel.textColor = UIColor.appColorTextDark
            self.subtitleLabel.textColor = .appColorTextMiddle
            self.checkIcon.isHidden = true
        }
        self.subtitleLabel.isHidden = true
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: RealtyToBuyItemTimeZoneViewController?
}

class RealtyToBuyItemTimeZoneViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "RealtyToBuyItemTimeZoneVC"
    
    var IS_SHOWN = false
    
    weak var parentVC: RealtyToBuyItemBookingAnketaViewController?
    var secParentVC: RealtySellOutItemAnketaRequestViewController?
    
//    var country_list = Array<[String: Any]>()
//    var current_country = [String: Any]()
    
    var FROM_ACTIVITY = ""
    
    var selectedTime: [String: Any]?
    var can_refresh = true
    
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var findCityTextField: UITextField!
    @IBAction func findCityTextField_Change(_ sender: Any) {
        self.refreshCityList(clear: true)
    }
    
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
        if self.parentVC == nil && self.secParentVC == nil {
            self.performSegueToReturnBack()
        } else {
            if let parentVC = self.parentVC {
                parentVC.performSegueToReturnBack()
            } else if let secParentVC = self.secParentVC {
                secParentVC.performSegueToReturnBack()
            }
        }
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
            self.headerLabel.text = setEstateLocale(name: "TIMEZONE")
        })
    }
    
    
    func refreshCityList(clear: Bool) {
        if self.can_refresh == false {
            return
        }
        
        ProgressHUD.show()

        self.can_refresh = false
        
        if clear {
            self.LIST = Array<[String: Any]>()
            DispatchQueue.main.async(execute: {
                self.table_view.reloadData()
            })
        }

        let realty = Realty()
        
        var params = [String: Any]()
        if findCityTextField.text != "" {
            params["q"] = findCityTextField.text as! String
        }
        
        realty.getTimeZonesFromServer(
            activity: self,
            params: params,
            success: { time_data in
                

                if time_data.count > 0 {
                    for i in 0...time_data.count - 1 {
                        var item = time_data[i]
                        
                        item["cell"] = "time_zone_cell"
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
      
        (cell as! RealtyToBuyItemTimeZoneCell).refreshField(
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
            self.refreshCityList(clear: false)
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
