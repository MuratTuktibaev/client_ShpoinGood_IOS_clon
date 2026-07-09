//
//  EstateBottomSheetToRentBookingPaymentViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 02.08.2023.
//
import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateBottomSheetToRentBookingPaymentCheckedCell: UITableViewCell {
    @IBOutlet weak var namePaymentLabel: UILabel!
    @IBOutlet weak var selectPaymentButton: MKButton!
    @IBAction func selectPaymentButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectPaymentButton.rippleDuration) {
            self.vc!.performSegueToReturnBack()
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: EstateBottomSheetToRentBookingPaymentViewController) {

        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            self.namePaymentLabel.text = self.field!["name"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateBottomSheetToRentBookingPaymentViewController?
}

class EstateBottomSheetToRentBookingPaymentCell: UITableViewCell {
    @IBOutlet weak var namePaymentLabel: UILabel!
    @IBOutlet weak var selectPaymentButton: MKButton!
    @IBAction func selectPaymentButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectPaymentButton.rippleDuration) {
            if self.vc!.parentVC!.anketa!.count > 0 {
                for i in 0...self.vc!.parentVC!.anketa!.count - 1 {
                    if self.vc!.parentVC!.anketa![i]["type"] as! String == "select" {
                        let select_items = self.vc!.parentVC!.anketa![i]["items"] as! Array<[String: Any]>
                        if select_items.count > 0 {
                            for j in 0...select_items.count - 1 {
                                if select_items[j]["id"] as! Int == self.field!["id"] as! Int {
                                    self.vc!.parentVC!.anketa![i]["value"] = self.field!["id"]
                                    
                                    self.vc!.parentVC!.buildPrepareRequest()
                                    self.vc!.parentVC!.refreshAnketa()
                                    
                                    self.vc!.performSegueToReturnBack()
                                    break
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: EstateBottomSheetToRentBookingPaymentViewController) {

        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            self.namePaymentLabel.text = self.field!["name"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateBottomSheetToRentBookingPaymentViewController?
}

class EstateBottomSheetToRentBookingPaymentViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateBottomSheetToRentBookingPaymentVC"
    
    var IS_SHOWN = false
    
    var parentVC: EstateToRentItemBookingAnketaViewController?
    
    var field: [String: Any]?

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
            })
            return
        }
        
        if GloVar.shared.go_to_estate_main_from_booking {
            DispatchQueue.main.async(execute: {
                self.performSegueToReturnBack()
                self.parentVC?.backFunction()
                self.parentVC = nil
            })
            return
        }
        
        /*
        let profile = Profile()
        let cabinet_token = profile.getCabinetToken()
        if cabinet_token == "" {
            DispatchQueue.main.async(execute: {
                self.performSegueToReturnBack()
                self.parentVC?.backFunction()
                self.parentVC = nil
            })
            return
        }
        */

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        self.showPaymentList()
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
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {

    }
    
    func showPaymentList() {
        self.LIST = Array<[String: Any]>()
        
        let payment_list = self.field!["items"] as! Array<[String: Any]>
        if payment_list.count > 0 {
            for i in 0...payment_list.count - 1 {
                if self.field!["value"] is NSNull {
                    var payment_item = payment_list[i]
                    payment_item["cell"] = "bottom_sheet_list_cell"
                    payment_item["height"] = CGFloat(50)
                    self.LIST.append(payment_item)
                } else {
                    if payment_list[i]["id"] as! Int == self.field!["value"] as! Int {
                        
                        var payment_item = payment_list[i]
                        payment_item["cell"] = "bottom_sheet_check_list_cell"
                        payment_item["height"] = CGFloat(50)
                        self.LIST.append(payment_item)
                    } else {
                        var payment_item = payment_list[i]
                        payment_item["cell"] = "bottom_sheet_list_cell"
                        payment_item["height"] = CGFloat(50)
                        self.LIST.append(payment_item)
                    }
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
            (cell as! EstateBottomSheetToRentBookingPaymentCell).refreshField(
                field: row,
                index: indexPath.row,
                vc: self
            )
        } else {
            (cell as! EstateBottomSheetToRentBookingPaymentCheckedCell).refreshField(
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
