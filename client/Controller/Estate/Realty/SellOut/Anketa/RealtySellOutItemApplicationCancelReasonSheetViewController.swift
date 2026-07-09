//
//  RealtySellOutItemApplicationCancelReasonSheetViewController.swift
//  client
//
//  Created by Ualikhan Sabden on 14.04.2024.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class RealtySellOutItemApplicationCancelReasonSheetViewController: UIViewController, UITextViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "RealtySellOutItemApplicationCancelReasonSheetVC"
    
    var IS_SHOWN = false
    
    var field: [String: Any]?
    
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
   
    
    @IBOutlet weak var reason1View: UIView!
    @IBOutlet weak var reason1ImageView: UIImageView!
    @IBOutlet weak var reason1TextLabel: UILabel!
    
    @IBOutlet weak var reason2View: UIView!
    @IBOutlet weak var reason2ImageView: UIImageView!
    @IBOutlet weak var reason2TextLabel: UILabel!
    
    @IBOutlet weak var reason3View: UIView!
    @IBOutlet weak var reason3ImageView: UIImageView!
    @IBOutlet weak var reason3TextLabel: UILabel!
    
    @IBOutlet weak var reasonOtherTextView: UITextView!
    
    @IBOutlet weak var cancelButton: MKButton!
    @IBOutlet weak var sendButton: MKButton!

    var parentVC: RealtySellOutItemApplicationViewController?
    var orderId: Int?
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
            
            // Фон всплывающего окна
            self.backView.layer.masksToBounds = true
            self.backView.layer.cornerRadius = 12
            self.backView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
            self.cancelButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
            self.cancelButton.layer.borderWidth = 0.5
            self.cancelButton.clipsToBounds = true
            
            self.headerLabel.text = setEstateLocale(name: "WARNING")
            self.subtitleLabel.text = setEstateLocale(name: "ALERT_TO_CANCEL_REASON_CANCELLATION")
            
            self.reason1TextLabel.text = setEstateLocale(name: "NOT_RELEVANT")
            self.reason2TextLabel.text = setEstateLocale(name: "CAN_NOT_CONTACT")
            self.reason3TextLabel.text = setEstateLocale(name: "YOUR_OWN_OPTION")
            
            self.reason1TextLabel.isUserInteractionEnabled = true
            self.reason2TextLabel.isUserInteractionEnabled = true
            self.reason3TextLabel.isUserInteractionEnabled = true
            
            let tap1Gesture = UITapGestureRecognizer(target: self, action: #selector(self.handleSelectReason(_:)))
            self.reason1TextLabel.addGestureRecognizer(tap1Gesture)
            let tap2Gesture = UITapGestureRecognizer(target: self, action: #selector(self.handleSelectReason(_:)))
            self.reason2TextLabel.addGestureRecognizer(tap2Gesture)
            let tap3Gesture = UITapGestureRecognizer(target: self, action: #selector(self.handleSelectReason(_:)))
            self.reason3TextLabel.addGestureRecognizer(tap3Gesture)
            
            self.reasonOtherTextView.delegate = self
            self.view.frame = .init(x: 0, y: CGFloat( UIScreen.main.bounds.height / 2), width: UIScreen.main.bounds.width, height: CGFloat( UIScreen.main.bounds.height / 2))
            self.view.layoutSubviews()
            self.view.layoutIfNeeded()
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
    
    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.count > 0 {
            self.reasonText = textView.text
        } else {
            reasonOtherTextView.text = setEstateLocale(name: "REASON_FOR_CANCELLATION")
        }
    }
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        reasonOtherTextView.text = ""
    }
    
    var reasonText: String?
    @objc func handleSelectReason(_ sender: UITapGestureRecognizer) {
        DispatchQueue.main.async {
            guard let view = sender.view else { return }
            
            switch view {
            case self.reason1TextLabel:
                self.reasonText = "Reason 1"
                self.reason1ImageView.isHidden = !self.reason1ImageView.isHidden
                self.reason1TextLabel.textColor = !self.reason1ImageView.isHidden ? COLOR_APP_PURPLE : COLOR_APP_TEXT_DARK
                [self.reason2ImageView, self.reason3ImageView].forEach({ $0?.isHidden = true })
                [self.reason2TextLabel, self.reason3TextLabel].forEach({ $0?.textColor = COLOR_APP_TEXT_DARK })
                break
            case self.reason2TextLabel:
                self.reasonText = "Reason 2"
                self.reason2ImageView.isHidden = !self.reason2ImageView.isHidden
                self.reason2TextLabel.textColor = !self.reason2ImageView.isHidden ? COLOR_APP_PURPLE : COLOR_APP_TEXT_DARK
                [self.reason1ImageView, self.reason3ImageView].forEach({ $0?.isHidden = true })
                [self.reason1TextLabel, self.reason3TextLabel].forEach({ $0?.textColor = COLOR_APP_TEXT_DARK })
                break
            case self.reason3TextLabel:
                self.reasonText = "Reason 3"
                self.reason3ImageView.isHidden = !self.reason3ImageView.isHidden
                self.reason3TextLabel.textColor = !self.reason3ImageView.isHidden ? COLOR_APP_PURPLE : COLOR_APP_TEXT_DARK
                [self.reason1ImageView, self.reason2ImageView].forEach({ $0?.isHidden = true })
                [self.reason1TextLabel, self.reason2TextLabel].forEach({ $0?.textColor = COLOR_APP_TEXT_DARK })
                break
            default:
                break
            }
        }
        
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
    @IBAction func confirmButton_Click(_ sender: Any) {
        GloVar.shared.delay(sendButton.rippleDuration) {
            DispatchQueue.main.async {
                guard let reason = self.reasonText, reason.count > 0 else { return }
                var params = [String: Any]()
                params["text"] = reason
                ProgressHUD.animate()
                let estate = Realty()
                estate.sendSellOutItemToCancelPrepareApplicationOnServer(
                    activity: self.parentVC!,
                    id: String(self.parentVC!.item_id!),
                    booking_id: String(self.orderId!),
                    params: params,
                    success: { item_booking in
                        DispatchQueue.main.async {
                            self.view.endEditing(true)
                            
                            
                            estate.sendSellOutItemToCancelApplicationOnServer(
                                activity: self.parentVC!,
                                id: String(self.parentVC!.item_id!),
                                booking_id: String(self.orderId!),
                                params: params,
                                success: { item_booking in
                                    DispatchQueue.main.async {
                                        self.dismiss(animated: true)
                                        
                                        self.parentVC!.refreshList(clear: true)
                                        ProgressHUD.dismiss()
                                    }
                                },
                                error: { error in
                                    DispatchQueue.main.async {
                                        self.dismiss(animated: true)
                                        
                                        ProgressHUD.dismiss()
                                        self.parentVC!.showErrorAlert(error: error)
                                    }
                                }
                            )
                        }
                    },
                    error: { error in
                        self.dismiss(animated: true)
                        ProgressHUD.dismiss()
                        self.parentVC!.showErrorAlert(error: error)
                    }
                )
                
                self.performSegueToReturnBack()
            }
        }
    }
    
    @IBAction func cancelButton_Click(_ sender: Any) {
        GloVar.shared.delay(sendButton.rippleDuration) {
            
            self.view.endEditing(true)
            self.dismiss(animated: true)
            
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
            self.reasonOtherTextView.text = setEstateLocale(name: "REASON_FOR_CANCELLATION")
            self.cancelButton.setTitle(setEstateLocale(name: "CANCEL"), for: .normal)
            self.sendButton.setTitle(setEstateLocale(name: "SAVE"), for: .normal)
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

