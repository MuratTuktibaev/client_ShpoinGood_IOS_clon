//
//  EstateBottomSheetFilterShortRangeViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 21.07.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateBottomSheetFilterShortRangeViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateBottomSheetFilterShortRangeVC"
    
    var IS_SHOWN = false
    
    weak var parentVC: EstateToRentPageViewController?
    weak var secParentVC: RealtyToBuyPageViewController?
    
    var field: [String: Any]?
    
    @IBOutlet weak var backView: UIView!
    
    @IBOutlet weak var headerLabel: UILabel!
    
    @IBOutlet weak var fromLabel: UILabel!
    @IBOutlet weak var fromBack: RoundedUIView!
    @IBOutlet weak var fromTextField: UITextField!
    @IBOutlet weak var fromSymbolLabel: UILabel!
    
    @IBOutlet weak var toLabel: UILabel!
    @IBOutlet weak var toBack: RoundedUIView!
    @IBOutlet weak var toTextField: UITextField!
    @IBOutlet weak var toSymbolLabel: UILabel!
    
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
            
            self.fromLabel.text = setEstateLocale(name: "RENT_FROM")
            if self.field!["from"] is NSNull {
                self.fromTextField.text = ""
            } else {
                self.fromTextField.text = String(self.field!["from"] as! Int)
            }
            if self.field!["symbol"] is NSNull {
                self.fromSymbolLabel.text = ""
            } else {
                self.fromSymbolLabel.text = self.field!["symbol"] as? String
            }
            
            self.toLabel.text = setEstateLocale(name: "RENT_TO")
            if self.field!["to"] is NSNull {
                self.toTextField.text = ""
            } else {
                self.toTextField.text = String(self.field!["to"] as! Int)
            }
            if self.field!["symbol"] is NSNull {
                self.toSymbolLabel.text = ""
            } else {
                self.toSymbolLabel.text = self.field!["symbol"] as? String
            }
        })

        // Прослушиваем событие показа клавиатуры
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.keyboardWillShow(notification:)),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        
        // Прослушиваем событие скрывания клавиатуры
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.keyboardWillHide(notification:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }
    // При показе клавиатуры
    @objc func keyboardWillShow(notification: NSNotification) {
        if let info = notification.userInfo {
            let rect: CGRect = info["UIKeyboardFrameEndUserInfoKey"] as! CGRect
            self.view.layoutIfNeeded()
            
            UIView.animate(withDuration: 0.25, animations: {
                self.view.layoutIfNeeded()
                
                var statusBarHeight = 0.0
                if #available(iOS 13.0, *) {
                    statusBarHeight = Double(self.view.window?.windowScene?.statusBarManager?.statusBarFrame.height ?? 0.0)
                } else {
                    statusBarHeight = Double(UIApplication.shared.statusBarFrame.height)
                }
                let y = UIScreen.main.bounds.height - 320 - rect.height + statusBarHeight + 8
                self.view.frame = CGRect(x: self.view.frame.minX, y: y, width: self.view.frame.width, height: self.view.frame.height)
                
            }, completion: {(finished: Bool) in
                
            })
        }
    }
    
    // При скрывании клавиатуры
    @objc func keyboardWillHide(notification: NSNotification) {
        UIView.animate(withDuration: 0.25, animations: {
            self.view.layoutIfNeeded()
            
            var statusBarHeight = 0.0
            if #available(iOS 13.0, *) {
                statusBarHeight = Double(self.view.window?.windowScene?.statusBarManager?.statusBarFrame.height ?? 0.0)
            } else {
                statusBarHeight = Double(UIApplication.shared.statusBarFrame.height)
            }
            let y = UIScreen.main.bounds.height - 320 + statusBarHeight + 8
            self.view.frame = CGRect(x: self.view.frame.minX, y: y, width: self.view.frame.width, height: self.view.frame.height)
            
        }, completion: {(finished: Bool) in
            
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
                self.secParentVC?.backFunction()
                self.secParentVC = nil
            })
            return
        }
        
        if GloVar.shared.go_to_estate_main_from_booking {
            DispatchQueue.main.async(execute: {
                self.performSegueToReturnBack()
                self.parentVC?.backFunction()
                self.parentVC = nil
                self.secParentVC?.backFunction()
                self.secParentVC = nil
            })
            return
        }
        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        self.fromBack.layer.cornerRadius = 12
        self.fromBack.layer.masksToBounds = true
        self.fromTextField.keyboardType = .numberPad

        self.toBack.layer.cornerRadius = 12
        self.toBack.layer.masksToBounds = true
        self.toTextField.keyboardType = .numberPad

        /*
        let rightPaddingView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 4, height: fromTextField.frame.height))
        let leftPaddingView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 50, height: fromTextField.frame.height))
        
        self.fromTextField.leftView = leftPaddingView
        self.fromTextField.leftViewMode = .always
        self.fromTextField.rightView = rightPaddingView
        self.fromTextField.rightViewMode = .always
        self.fromTextField.clipsToBounds = true
        
        self.toTextField.leftView = leftPaddingView
        self.toTextField.leftViewMode = .always
        self.toTextField.rightView = rightPaddingView
        self.toTextField.rightViewMode = .always
        self.toTextField.clipsToBounds = true
        */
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
    @IBOutlet weak var applyFilterButton: MKButton!
    @IBAction func applyFilterButton_Click(_ sender: Any) {
        GloVar.shared.delay(applyFilterButton.rippleDuration) {
            self.dismissKeyboard()
            
            // От
            let from = self.fromTextField.text
            var from_value: Any?
            if from == "" || Double(from ?? "0") == 0.0 {
                from_value = nil
            } else {
                from_value = Int(from!)
            }
            
            // До
            let to = self.toTextField.text
            var to_value: Any?
            if to == "" || Double(to ?? "0") == 0.0 {
                to_value = nil
            } else {
                to_value = Int(to!)
            }
            if let secParentVC = self.secParentVC {
                if self.secParentVC!.filters_short.count > 0 {
                    for i in 0...self.secParentVC!.filters_short.count - 1 {
                        if self.secParentVC!.filters_short[i]["type"] as! String == "list_group" {
                            var items = self.secParentVC!.filters_short[i]["items"] as! Array<[String: Any]>
                            if items.count > 0 {
                                for j in 0...items.count - 1 {
                                    if items[j]["key"] as! String == self.field!["key"] as! String {
                                        items[j]["from"] = from_value
                                        items[j]["to"] = to_value
                                        self.secParentVC!.filters_short[i]["items"] = items
                                        GloVar.shared.setPref(key: PREF_REALTY_TO_BUY_FILTER_SHORT, value: array_to_json_str(from: self.secParentVC!.filters_short)!)
                                        self.secParentVC!.refreshList(clear: true)
                                        
                                        self.performSegueToReturnBack()
                                    }
                                }
                            }
                        }
                    }
                }
                return
            }
            if self.parentVC!.filters_short.count > 0 {
                for i in 0...self.parentVC!.filters_short.count - 1 {
                    if self.parentVC!.filters_short[i]["type"] as! String == "list_group" {
                        var items = self.parentVC!.filters_short[i]["items"] as! Array<[String: Any]>
                        if items.count > 0 {
                            for j in 0...items.count - 1 {
                                if items[j]["key"] as! String == self.field!["key"] as! String {
                                    items[j]["from"] = from_value
                                    items[j]["to"] = to_value
                                    self.parentVC!.filters_short[i]["items"] = items
                                    GloVar.shared.setPref(key: PREF_ESTATE_TO_RENT_FILTER_SHORT, value: array_to_json_str(from: self.parentVC!.filters_short)!)
                                    self.parentVC!.refreshList(clear: true)
                                    
                                    self.performSegueToReturnBack()
                                }
                            }
                        }
                    }
                }
            }
            
            self.performSegueToReturnBack()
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
            self.applyFilterButton.setTitle(setEstateLocale(name: "APPLY"), for: .normal)
        })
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
