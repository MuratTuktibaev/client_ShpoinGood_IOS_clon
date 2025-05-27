//
//  RealtySellOutAnketaTextValueViewController.swift
//  client
//
//  Created by Ualikhan Sabden on 21.05.2024.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class RealtySellOutAnketaTextValueViewController: UIViewController, UITextViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "RealtySellOutAnketaTextValueVC"
    
    var IS_SHOWN = false
    
    var field: [String: Any]?
    
    var didTextChanged: ((String) -> ())?
    var valueTextViewText: String = ""
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var headerLabel: UILabel!
    
    @IBOutlet weak var valueTextView: UITextView!
    
    @IBOutlet weak var sendButton: MKButton!
    
    var parentVC: RealtySellOutItemApplicationViewController?
    
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (НАЧАЛО)
    // ******************************************
    override func viewDidLoad() {
        super.viewDidLoad()
        DispatchQueue.main.async(execute: {
            GloVar.shared.CUR_ACTIVITY = self.ACTIVITY_NAME
            
            // Скрываем клавиатуру при нажатии на любое место
            self.hideKeyboardWhenTappedAround()
            
            // BROADCAST
            self.registerBroadcast()
            
            // Устанавливаем надписи элементов
            self.setCurrentText()
            self.valueTextView.becomeFirstResponder()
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
        //        if let info = notification.userInfo {
        //            let rect: CGRect = info["UIKeyboardFrameEndUserInfoKey"] as! CGRect
        //            self.view.layoutIfNeeded()
        //
        //            UIView.animate(withDuration: 0.25, animations: {
        //                self.view.layoutIfNeeded()
        //
        //                let y = -UIScreen.main.bounds.height - GloVar.shared.current_bottom_sheet_height - rect.height
        //                self.view.frame = CGRect(x: self.view.frame.minX, y: y, width: self.view.frame.width, height: self.view.frame.height)
        //
        //            }, completion: {(finished: Bool) in
        //
        //            })
        //        }
    }
    
    // При скрывании клавиатуры
    @objc func keyboardWillHide(notification: NSNotification) {
        //        UIView.animate(withDuration: 0.25, animations: {
        //            self.view.layoutIfNeeded()
        //
        //            let y = UIScreen.main.bounds.height - GloVar.shared.current_bottom_sheet_height
        //            self.view.frame = CGRect(x: self.view.frame.minX, y: y, width: self.view.frame.width, height: self.view.frame.height)
        //
        //        }, completion: {(finished: Bool) in
        //
        //        })
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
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
            self.dismiss(animated: true)
        }
    }
    @IBAction func confirmButton_Click(_ sender: Any) {
        GloVar.shared.delay(sendButton.rippleDuration) {
            DispatchQueue.main.async {
                self.didTextChanged?(self.valueTextView.text ?? "")
                self.performSegueToReturnBack()
            }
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
            self.headerLabel.text = setEstateLocale(name: "DESCRIPTION")
            self.sendButton.setTitle(setEstateLocale(name: "SAVE"), for: .normal)
            
            self.valueTextView.text = self.valueTextViewText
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

