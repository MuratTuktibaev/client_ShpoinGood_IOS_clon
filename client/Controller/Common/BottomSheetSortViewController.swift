//
//  BottomSheetSortViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 12.07.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class BottomSheetSortListCheckedCell: UITableViewCell {
    @IBOutlet weak var nameSortLabel: UILabel!
    @IBOutlet weak var selectSortButton: MKButton!
    @IBAction func selectSortButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectSortButton.rippleDuration) {
            self.vc?.parentVC?.current_sort = self.field
            self.vc?.parentVC?.sortLabel.text = self.field!["name"] as? String
            self.vc?.parentVC?.refreshPointList(clear: true)
            self.vc?.performSegueToReturnBack()
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: BottomSheetSortListViewController) {
        DispatchQueue.main.async(execute: {
            self.nameSortLabel.text = field["name"] as? String
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: BottomSheetSortListViewController?
}

class BottomSheetSortListCell: UITableViewCell {
    @IBOutlet weak var nameSortLabel: UILabel!
    @IBOutlet weak var selectSortButton: MKButton!
    @IBAction func selectSortButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectSortButton.rippleDuration) {
            self.vc?.parentVC?.current_sort = self.field
            self.vc?.parentVC?.sortLabel.text = self.field!["name"] as? String
            self.vc?.parentVC?.refreshPointList(clear: true)
            self.vc?.performSegueToReturnBack()
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: BottomSheetSortListViewController) {
        DispatchQueue.main.async(execute: {
            self.nameSortLabel.text = field["name"] as? String
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: BottomSheetSortListViewController?
}

class BottomSheetSortListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "BottomSheetSortListVC"
    
    var IS_SHOWN = false
    
    var parentVC: PointListFilterViewController?
    
    var sort_list: Array<[String: Any]>?
    var current_sort: [String: Any]?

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
            DispatchQueue.main.async(execute: {
                self.performSegueToReturnBack()
                self.parentVC?.backFunction()
                self.parentVC = nil
            })
            return
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        self.showSortList()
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
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {

    }
    
    func showSortList() {
        self.LIST = Array<[String: Any]>()
        
        if self.sort_list!.count > 0 {
            for i in 0...self.sort_list!.count - 1 {
                if self.sort_list![i]["id"] as! String == self.current_sort!["id"] as! String {
                    
                    var sort_item = self.sort_list![i]
                    sort_item["cell"] = "bottom_sheet_check_list_cell"
                    sort_item["height"] = CGFloat(50)
                    self.LIST.append(sort_item)
                } else {
                    var sort_item = self.sort_list![i]
                    sort_item["cell"] = "bottom_sheet_list_cell"
                    sort_item["height"] = CGFloat(50)
                    self.LIST.append(sort_item)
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
            (cell as! BottomSheetSortListCell).refreshField(
                field: row,
                index: indexPath.row,
                vc: self
            )
        } else {
            (cell as! BottomSheetSortListCheckedCell).refreshField(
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
