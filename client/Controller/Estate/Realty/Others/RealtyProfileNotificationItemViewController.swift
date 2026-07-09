//
//  RealtyProfileNotificationItemViewController.swift
//  client
//
//  Created by Ualikhan Sabden on 09.02.2024.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class RealtyProfileNotificationItemTitleCell: UITableViewCell {
    @IBOutlet weak var valueLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: RealtyProfileNotificationItemViewController) {

        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.valueLabel.text = self.field!["value"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtyProfileNotificationItemViewController?
}

class RealtyProfileNotificationItemBodyCell: UITableViewCell {
    @IBOutlet weak var valueLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: RealtyProfileNotificationItemViewController) {

        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.valueLabel.text = self.field!["value"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtyProfileNotificationItemViewController?
}

class RealtyProfileNotificationItemDateCell: UITableViewCell {
    @IBOutlet weak var valueLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: RealtyProfileNotificationItemViewController) {

        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.valueLabel.text = self.field!["value"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: RealtyProfileNotificationItemViewController?
}

class RealtyProfileNotificationItemViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "RealtyProfileNotificationItemVC"
    
    var IS_SHOWN = false
    
    var notification_id: Int = 0
    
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
        
        refreshItem()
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
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        
    }
    
    func refreshItem() {
        let profile = ProfileEstate()// MARK: NEED FIX 
        profile.getProfileNotificationItemFromServer(
            activity: self,
            id: self.notification_id,
            params: "",
            success: { notification_data in
                
                self.LIST = Array<[String: Any]>()
                
                let title_cell = [
                    "cell": "title_cell",
                    "height": CGFloat(0),
                    "value": notification_data["title"] as! String
                ] as! [String: Any]
                self.LIST.append(title_cell)
                
                let body_cell = [
                    "cell": "body_cell",
                    "height": CGFloat(0),
                    "value": notification_data["body"] as! String
                ] as! [String: Any]
                self.LIST.append(body_cell)
                
                let date_cell = [
                    "cell": "date_cell",
                    "height": CGFloat(0),
                    "value": notification_data["created"] as! String
                ] as! [String: Any]
                self.LIST.append(date_cell)

                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                })
            },
            error: { error in
                self.showErrorAlert(error: error)
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                })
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
        
        switch row["cell"] as! String {
        case "title_cell":
            (cell as! RealtyProfileNotificationItemTitleCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "body_cell":
            (cell as! RealtyProfileNotificationItemBodyCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "date_cell":
            (cell as! RealtyProfileNotificationItemDateCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        default:
            break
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
