//
//  EstateBottomSheetFilterShortListViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 20.07.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateBottomSheetFilterShortListCheckedCell: UITableViewCell {
    
    @IBOutlet weak var nameFilterLabel: UILabel!
    @IBOutlet weak var selectFilterButton: MKButton!
    @IBAction func selectFilterButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectFilterButton.rippleDuration) {
            if self.field!["disabled"] as! Bool {
                return
            }
            
            self.vc?.performSegueToReturnBack()
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateBottomSheetFilterShortListViewController) {

        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            self.nameFilterLabel.text = self.field!["name"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateBottomSheetFilterShortListViewController?
}

class EstateBottomSheetFilterShortListCell: UITableViewCell {
    
    @IBOutlet weak var nameFilterLabel: UILabel!
    @IBOutlet weak var selectFilterButton: MKButton!
    @IBAction func selectFilterButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectFilterButton.rippleDuration) {
            if self.field!["disabled"] as! Bool {
                return
            }
            if let secVC = self.vc!.secParentVC {
                self.vc!.secParentVC!.can_refresh = true
                var filters_short = self.vc!.secParentVC!.filters_short
                if filters_short.count > 0 {
                    for i in 0...filters_short.count - 1 {
                        if filters_short[i]["type"] as! String == "list_group" {
                            var items = filters_short[i]["items"] as! Array<[String: Any]>
                            if items.count > 0 {
                                for j in 0...items.count - 1 {
                                    if items[j]["key"] as! String == self.field!["key"] as! String {
                                        items[j]["value"] = self.field!["id"]
                                        filters_short[i]["items"] = items
                                        self.vc!.secParentVC!.filters_short = filters_short
                                        GloVar.shared.setPref(key: PREF_REALTY_TO_BUY_FILTER_SHORT, value: array_to_json_str(from: filters_short)!)
                                        self.vc!.secParentVC!.refreshList(clear: true)
                                        
                                        self.vc!.performSegueToReturnBack()
                                    }
                                }
                            }
                        }
                    }
                }
                return
            }
            self.vc!.parentVC!.can_refresh = true
            var filters_short = self.vc!.parentVC!.filters_short
            if filters_short.count > 0 {
                for i in 0...filters_short.count - 1 {
                    if filters_short[i]["type"] as! String == "list_group" {
                        var items = filters_short[i]["items"] as! Array<[String: Any]>
                        if items.count > 0 {
                            for j in 0...items.count - 1 {
                                if items[j]["key"] as! String == self.field!["key"] as! String {
                                    items[j]["value"] = self.field!["id"]
                                    filters_short[i]["items"] = items
                                    self.vc!.parentVC!.filters_short = filters_short
                                    GloVar.shared.setPref(key: PREF_ESTATE_TO_RENT_FILTER_SHORT, value: array_to_json_str(from: filters_short)!)
                                    self.vc!.parentVC!.refreshList(clear: true)
                                    
                                    self.vc!.performSegueToReturnBack()
                                }
                            }
                        }
                    }
                }
            }
            
            self.vc?.performSegueToReturnBack()
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: EstateBottomSheetFilterShortListViewController) {

        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
            self.nameFilterLabel.text = self.field!["name"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateBottomSheetFilterShortListViewController?
}

class EstateBottomSheetFilterShortListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateBottomSheetFilterShortListVC"
    
    var IS_SHOWN = false
    
    var parentVC: EstateToRentPageViewController?
    var secParentVC: RealtyToBuyPageViewController?
    
    var field: [String: Any]?
    
    @IBOutlet weak var backView: UIView!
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
        
        // Устанавливаем надписи элементов
        self.setCurrentText()
        
        // Фон всплывающего окна
        self.backView.layer.masksToBounds = true
        self.backView.layer.cornerRadius = 12
        self.backView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["name"] as? String
        })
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

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self

        // Список
        self.refreshList()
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
    
    func refreshList() {
        let items = self.field!["items"] as! Array<[String: Any]>
        self.LIST = Array<[String: Any]>()
        if items.count > 0 {
            for i in 0...items.count - 1 {
                var item = items[i]
                if self.field!["value"] is Int && self.field!["value"] as! Int == items[i]["id"] as! Int {
                    item["cell"] = "bottom_sheet_check_list_cell" as Any
                } else {
                    item["cell"] = "bottom_sheet_list_cell" as Any
                }
                item["height"] = CGFloat(50) as Any
                item["type"] = self.field!["type"] as! String
                item["key"] = self.field!["key"] as! String
                self.LIST.append(item)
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
            (cell as! EstateBottomSheetFilterShortListCell).refreshField(
                field: row,
                index: indexPath.row,
                vc: self
            )
        } else {
            (cell as! EstateBottomSheetFilterShortListCheckedCell).refreshField(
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
