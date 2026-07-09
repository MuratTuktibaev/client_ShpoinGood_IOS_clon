//
//  SearchHintViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 13.01.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class SearchHintCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var hintButton: MKButton!
    @IBAction func hintButton_Click(_ sender: Any) {
        GloVar.shared.delay(hintButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.vc!.findHintTextField.text = self.field!["name"] as? String
                self.vc!.timer_is_busy = false
                self.vc!.text_changed = true
                
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "SearchFullVC") as! SearchFullViewController
                vc.current_hint = (self.field!["name"] as! String).trimmingCharacters(in: .whitespacesAndNewlines)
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
    
    func refreshField(field: [String: Any], index: Int, vc: SearchHintViewController!) {
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = field["name"] as? String
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: SearchHintViewController?
}

class SearchHintViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "SearchHintVC"
    
    var IS_SHOWN = false
    
    weak var parentVC: UIViewController?
    
    var timer_is_busy = false
    var text_changed = false
    
    var searchTimer: Timer?
    
    var FROM_ACTIVITY = ""
    
    @IBOutlet weak var findHintTextField: UITextField!
    @IBAction func findHintTextField_Change(_ sender: Any) {
        self.LIST = Array<[String: Any]>()
        self.table_view.reloadData()
        self.text_changed = true
    }
    
    @IBOutlet weak var statusTextLabel: UILabel!
    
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
            // Статус поиска
            self.statusTextLabel.text = ""
            
            // Поиск подсказок
            let paddingLeftView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.findHintTextField.frame.height))
            let paddingRightView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 80, height: self.findHintTextField.frame.height))
            self.findHintTextField.leftView = paddingLeftView
            self.findHintTextField.leftViewMode = .always
            self.findHintTextField.rightView = paddingRightView
            self.findHintTextField.rightViewMode = .always
            self.findHintTextField.layer.cornerRadius = 12
            self.findHintTextField.layer.masksToBounds = true
            self.findHintTextField.clipsToBounds = true
            
            // Устанавливаем надписи элементов
            self.setCurrentText()
            
            if self.searchTimer == nil {
                self.searchTimer = Timer.scheduledTimer(
                    timeInterval: TIMER_SEARCH_HINT_DURATION,
                    target: self,
                    selector: #selector(self.timerShedule(theTimer:)),
                    userInfo: 0,
                    repeats: true
                )
            }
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
        
        self.findHintTextField.becomeFirstResponder()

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
    // ТАЙМЕР (НАЧАЛО)
    // ******************************************
    @objc func timerShedule(theTimer: Timer) {
        DispatchQueue.main.async(execute: {
            if self.timer_is_busy == false && self.text_changed {
                if self.findHintTextField.text!.count >= SEARCH_HINT_MIN_SYMBOLS {
                    
                    self.timer_is_busy = true
                    self.text_changed = false
                    self.statusTextLabel.text = setLocale(name: "IN_SEARCH")
                    self.getHintFromServer()
                }
            }
        })
    }
    // ******************************************
    // ТАЙМЕР (КОНЕЦ)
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
            self.searchTimer?.invalidate()
            self.searchTimer = nil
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
        self.searchTimer?.invalidate()
        self.searchTimer = nil
        
        if self.parentVC == nil {
            self.performSegueToReturnBack()
        } else {
            self.parentVC!.performSegueToReturnBack()
        }
    }
    
    @IBOutlet weak var findHintClearButton: MKButton!
    @IBAction func findHintClearButton_Click(_ sender: Any) {
        GloVar.shared.delay(findHintClearButton.rippleDuration) {
            self.statusTextLabel.text = ""
            self.findHintTextField.text = ""
            self.timer_is_busy = false
            self.LIST = Array<[String: Any]>()
            self.table_view.reloadData()
        }
    }
    
    @IBOutlet weak var searchTextFieldButton: MKButton!
    @IBAction func searchTextFieldButton_Click(_ sender: Any) {
        GloVar.shared.delay(searchTextFieldButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                if self.findHintTextField.text?.count ?? 0 < SEARCH_HINT_MIN_SYMBOLS {
                    self.showErrorAlert(error: setLocale(name: "ALERT_SEARCH_TEXT_LIMIT"))
                    return
                }
                
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "SearchFullVC") as! SearchFullViewController
                vc.current_hint = self.findHintTextField.text!.trimmingCharacters(in: .whitespacesAndNewlines)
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
        self.findHintTextField.attributedPlaceholder = NSAttributedString(string: setLocale(name: "WHAT_YOU_LOOKING_FOR"), attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_MIDDLE])
    }

    func getHintFromServer() {
        let geo = Geo()
        let default_address = geo.getDefaultDeliveryAddress()
        let search = Search()
        let query = self.findHintTextField.text!.trimmingCharacters(in: .whitespacesAndNewlines)
        var params = [String: Any]()
        params["query"] = query as Any
        params["city_id"] = String(default_address["city_id"] as! Int)
        params["limit"] = SEARCH_HINT_RESULT_COUNT as Any
        search.getSearchHintListFromServer(
            activity: self,
            params: params,
            success: { data in
                self.refreshHintList(data: data)
            },
            error: { error in
                self.showErrorAlert(error: error)
                self.LIST = Array<[String: Any]>()
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                })
            }
        )
    }
    
    func refreshHintList(data: Array<[String: Any]>) {
        var NEW_LIST = Array<[String: Any]>()
        
        if data.count > 0 {
            DispatchQueue.main.async(execute: {
                for i in 0...data.count - 1 {
                    var city = data[i]
                    city["cell"] = "hint_cell" as Any
                    city["height"] = CGFloat(50) as Any
                    NEW_LIST.append(city)
                }
                
                self.LIST = NEW_LIST
                self.table_view.reloadData()
                
                if self.LIST.count == 0 {
                    self.statusTextLabel.text = setLocale(name: "NOTHING_FOUND")
                } else {
                    self.statusTextLabel.text = ""
                }
            })
            
        } else {
            DispatchQueue.main.async(execute: {
                self.statusTextLabel.text = setLocale(name: "NOTHING_FOUND")
            })
        }
        
        self.timer_is_busy = false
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
      
        (cell as! SearchHintCell).refreshField(
            field: row,
            index: indexPath.row,
            vc: self
        )
        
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
