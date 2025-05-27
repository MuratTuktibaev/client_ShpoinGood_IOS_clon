//
//  EstateBottomSheetFilterRangePlusViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 30.07.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateBottomSheetFilterRangePlusViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateBottomSheetFilterRangePlusVC"
    
    var IS_SHOWN = false
    
    weak var parentVC: EstateToRentFilterViewController?
    weak var secParentVC: RealtyToBuyFilterViewController?
    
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

    @IBOutlet weak var firstLastHeaderLabel: UILabel!
    
    @IBOutlet weak var nonFirstLabel: UILabel!
    @IBOutlet weak var nonFirstCheckIcon: UIImageView!
    
    @IBOutlet weak var nonLastLabel: UILabel!
    @IBOutlet weak var nonLastCheckIcon: UIImageView!
    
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
            
            // От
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
            
            // До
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
            
            // Дополнительно
            self.firstLastHeaderLabel.text = setEstateLocale(name: "ADDITIONALLY")
            self.nonFirstLabel.text = setEstateLocale(name: "EXCEPT_THE_FIRST_FLOOR")
            self.nonLastLabel.text = setEstateLocale(name: "EXCEPT_THE_LAST_FLOOR")

            // Не первый
            if (
                self.field!["non_first"] is NSNull ||
                self.field!["non_first"] as! Bool == false
            ) {
                self.nonFirstLabel.textColor = COLOR_APP_TEXT_DARK
                self.nonFirstCheckIcon.isHidden = true
            } else {
                self.nonFirstLabel.textColor = COLOR_APP_PURPLE
                self.nonFirstCheckIcon.isHidden = false
            }
            
            // Не последний
            if (
                self.field!["non_last"] is NSNull ||
                self.field!["non_last"] as! Bool == false
            ) {
                self.nonLastLabel.textColor = COLOR_APP_TEXT_DARK
                self.nonLastCheckIcon.isHidden = true
            } else {
                self.nonLastLabel.textColor = COLOR_APP_PURPLE
                self.nonLastCheckIcon.isHidden = false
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
                
                let y = UIScreen.main.bounds.height - GloVar.shared.current_bottom_sheet_height - rect.height
                self.view.frame = CGRect(x: self.view.frame.minX, y: y, width: self.view.frame.width, height: self.view.frame.height)
                
            }, completion: {(finished: Bool) in
                
            })
        }
    }
    
    // При скрывании клавиатуры
    @objc func keyboardWillHide(notification: NSNotification) {
        UIView.animate(withDuration: 0.25, animations: {
            self.view.layoutIfNeeded()
            
            let y = UIScreen.main.bounds.height - GloVar.shared.current_bottom_sheet_height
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
    @IBOutlet weak var nonFirstButton: MKButton!
    @IBAction func nonFirstButton_Click(_ sender: Any) {
        GloVar.shared.delay(nonFirstButton.rippleDuration) {
            if self.nonFirstCheckIcon.isHidden == false {
                self.nonFirstLabel.textColor = COLOR_APP_TEXT_DARK
                self.nonFirstCheckIcon.isHidden = true
            } else {
                self.nonFirstLabel.textColor = COLOR_APP_PURPLE
                self.nonFirstCheckIcon.isHidden = false
            }
        }
    }
    
    @IBOutlet weak var nonLastButton: MKButton!
    @IBAction func nonLastButton_Click(_ sender: Any) {
        GloVar.shared.delay(nonLastButton.rippleDuration) {
            if self.nonLastCheckIcon.isHidden == false {
                self.nonLastLabel.textColor = COLOR_APP_TEXT_DARK
                self.nonLastCheckIcon.isHidden = true
            } else {
                self.nonLastLabel.textColor = COLOR_APP_PURPLE
                self.nonLastCheckIcon.isHidden = false
            }
        }
    }
    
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
            
            if self.parentVC != nil {
                if self.parentVC!.filters.count > 0 {
                    for i in 0...self.parentVC!.filters.count - 1 {
                        if self.parentVC!.filters[i]["type"] as! String == "range_plus" {
                            var item = self.parentVC!.filters[i]
                            if item["key"] as! String == self.field!["key"] as! String {
                                item["from"] = from_value
                                item["to"] = to_value
                                
                                if self.nonFirstCheckIcon.isHidden == false {
                                    item["non_first"] = true
                                } else {
                                    item["non_first"] = NSNull()
                                }
                                if self.nonLastCheckIcon.isHidden == false {
                                    item["non_last"] = true
                                } else {
                                    item["non_last"] = NSNull()
                                }
                                
                                self.parentVC!.filters[i] = item
                                GloVar.shared.setPref(key: PREF_ESTATE_TO_RENT_FILTER, value: array_to_json_str(from: self.parentVC!.filters)!)
                                self.parentVC!.refreshFilter()
                                
                                self.performSegueToReturnBack()
                            }
                        }
                    }
                }
            }
            
            if self.secParentVC != nil {
                if self.secParentVC!.filters.count > 0 {
                    for i in 0...self.secParentVC!.filters.count - 1 {
                        if self.secParentVC!.filters[i]["type"] as! String == "range_plus" {
                            var item = self.secParentVC!.filters[i]
                            if item["key"] as! String == self.field!["key"] as! String {
                                item["from"] = from_value
                                item["to"] = to_value
                                
                                if self.nonFirstCheckIcon.isHidden == false {
                                    item["non_first"] = true
                                } else {
                                    item["non_first"] = NSNull()
                                }
                                if self.nonLastCheckIcon.isHidden == false {
                                    item["non_last"] = true
                                } else {
                                    item["non_last"] = NSNull()
                                }
                                
                                self.secParentVC!.filters[i] = item
                                GloVar.shared.setPref(key: PREF_REALTY_TO_BUY_FILTER, value: array_to_json_str(from: self.secParentVC!.filters)!)
                                self.secParentVC!.refreshFilter()
                                
                                self.performSegueToReturnBack()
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

