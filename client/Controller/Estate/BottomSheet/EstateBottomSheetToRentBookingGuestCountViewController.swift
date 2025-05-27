//
//  EstateBottomSheetToRentBookingGuestCountViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 02.08.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateBottomSheetToRentBookingGuestCountViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateBottomSheetToRentBookingGuestCountVC"
    
    var IS_SHOWN = false
    
    weak var parentVC: EstateToRentItemBookingAnketaViewController?
    
    var field: [String: Any]?
    
    @IBOutlet weak var backView: UIView!
    
    @IBOutlet weak var headerLabel: UILabel!
    
    @IBOutlet weak var textFieldBack: RoundedUIView!
    @IBOutlet weak var valueTextField: UITextField!
    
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
            
            if self.field!["value"] is NSNull {
                self.valueTextField.text = ""
            } else {
                self.valueTextField.text = self.field!["value"] as? String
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
        
        self.textFieldBack.layer.cornerRadius = 12
        self.textFieldBack.layer.masksToBounds = true
        self.valueTextField.keyboardType = .numberPad
        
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
    @IBOutlet weak var clearValueButton: MKButton!
    @IBAction func clearValueButton_Click(_ sender: Any) {
        GloVar.shared.delay(applyFilterButton.rippleDuration) {
            self.dismissKeyboard()
            DispatchQueue.main.async(execute: {
                self.valueTextField.text = ""
            })
        }
    }
    
    @IBOutlet weak var applyFilterButton: MKButton!
    @IBAction func applyFilterButton_Click(_ sender: Any) {
        GloVar.shared.delay(applyFilterButton.rippleDuration) {
            self.dismissKeyboard()
            
            let value: Any = self.valueTextField.text == "" ? NSNull() : self.valueTextField.text!
            
            if self.parentVC!.anketa!.count > 0 {
                for i in 0...self.parentVC!.anketa!.count - 1 {
                    if self.parentVC!.anketa![i]["type"] as! String == "group" {
                        var group_items = self.parentVC!.anketa![i]["items"] as! Array<[String: Any]>
                        if group_items.count > 0 {
                            for j in 0...group_items.count - 1 {
                                if group_items[j]["type"] as! String == "guest_count" {
                                    
                                    group_items[j]["value"] = value
                                    self.parentVC!.anketa![i]["items"] = group_items
                                    DispatchQueue.main.async(execute: {
                                        self.parentVC!.buildPrepareRequest()
                                        self.parentVC!.refreshAnketa()
                                    })
                                    break
                                }
                            }
                        }
                        break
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
