//
//  BottomSheetPromoViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 07.09.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class BottomSheetPromoViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "BottomSheetPromoVC"
    
    var IS_SHOWN = false
    
    var parentVC: UIViewController?
    
    var current_order: [String: Any]?
    
    var default_frame: CGRect?
    
    @IBOutlet weak var backView: UIView!
    
    @IBOutlet weak var headerLabel: UILabel!
    
    @IBOutlet weak var promoTextField: UITextField!
    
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
            
            self.promoTextField.layer.cornerRadius = 12
            self.promoTextField.layer.masksToBounds = true
            self.promoTextField.text = self.current_order!["promo_code"] as? String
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
                (self.parentVC as! BasketPageViewController).backFunction()
                self.parentVC = nil
            })
            return
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        DispatchQueue.main.async(execute: {
            self.default_frame = self.view.frame
        })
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
    @IBOutlet weak var clearPromoTextField: MKButton!
    @IBAction func clearPromoTextField_Click(_ sender: Any) {
        GloVar.shared.delay(clearPromoTextField.rippleDuration) {
            self.promoTextField.text = ""
        }
    }
    
    @IBOutlet weak var applyPromoButton: MKButton!
    @IBAction func applyPromoButton_Click(_ sender: Any) {
        GloVar.shared.delay(applyPromoButton.rippleDuration) {
            self.dismissKeyboard()
            if self.promoTextField.text == "" {
                self.showErrorAlert(error: setLocale(name: "ENTER_PROMO_CODE"))
                return
            }
            
            let items = self.current_order!["items"] as! Array<[String: Any]>
            
            var promo_request = [String: Any]()
            promo_request["point_id"] = self.current_order!["id"] as! Int
            promo_request["promo_code"] = self.promoTextField.text
            var promo_items = Array<[String: Any]>()
            switch self.current_order!["offers_type"] as! String {
            case "products":
                if items.count > 0 {
                    for i in 0...items.count - 1 {
                        let item = [
                            "offer_id": items[i]["id"],
                            "variant_id": NSNull(),
                            "count": items[i]["count"],
                            "price": items[i]["price"],
                            "property_ids": items[i]["property_ids"]
                        ] as! [String: Any]
                        promo_items.append(item)
                    }
                    promo_request["items"] = promo_items
                }
                break
            case "services":
                if items.count > 0 {
                    for i in 0...items.count - 1 {
                        let item = [
                            "offer_id": items[i]["id"],
                            "variant_id": NSNull(),
                            "count": items[i]["count"],
                            "price": items[i]["price"],
                            "property_ids": items[i]["property_ids"]
                        ] as! [String: Any]
                        promo_items.append(item)
                    }
                    promo_request["items"] = promo_items
                }
                break
            case "events":
                if items.count > 0 {
                    for i in 0...items.count - 1 {
                        let variant = items[i]["variant"] as! [String: Any]
                        let item = [
                            "offer_id": items[i]["id"],
                            "variant_id": variant["id"],
                            "count": variant["count"],
                            "price": variant["price"]
                        ] as! [String: Any]
                        promo_items.append(item)
                    }
                    promo_request["items"] = promo_items
                }
                break
            default:
                break
            }
            
            self.current_order!["promotion_id"] = ""
            self.current_order!["promo_code"] = self.promoTextField.text
            self.current_order!["promo_selected"] = true
            
            let order = Order()
            order.sendCheckPromoOrderToServer(
                activity: self,
                params: promo_request,
                success: { promo_data in
                    if promo_data["active"] as! Bool {
                        self.current_order!["discount"] = promo_data["discount"]
                    } else {
                        self.current_order!["discount"] = 0.0
                        self.current_order!["promo_code"] = ""
                        self.showErrorAlert(error: setLocale(name: "ALERT_PROMO_NOT_VALID"))
                        return
                    }
                    
                    if self.parentVC is BasketPageViewController {
                        (self.parentVC as! BasketPageViewController).current_order = self.current_order
                        
                        var new_basket_list = Array<[String: Any]>()
                        let old_basket_list = (self.parentVC as! BasketPageViewController).basket_order_list!
                        if old_basket_list.count > 0 {
                            for i in 0...old_basket_list.count - 1 {
                                if old_basket_list[i]["id"] as! Int == self.current_order!["id"] as! Int {
                                    new_basket_list.append(self.current_order!)
                                } else {
                                    new_basket_list.append(old_basket_list[i])
                                }
                            }
                        }
                        
                        order.saveBasketOrderList(basket_list: new_basket_list)
                        (self.parentVC as! BasketPageViewController).basket_order_list = order.getBasketOrderList()
                        
                        //(self.parentVC as! BasketPageViewController).refreshBasket()
                        (self.parentVC as! BasketPageViewController).prepareBasketOrder()
                        
                        self.performSegueToReturnBack()
                    }
                },
                error: { error in
                    self.current_order!["discount"] = 0.0
                    self.current_order!["promo_code"] = ""
                    
                    self.showErrorAlert(error: error)
                }
            )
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
            self.headerLabel.text = setLocale(name: "PROMO_CODE")
            
            self.applyPromoButton.setTitle(setLocale(name: "APPLY"), for: .normal)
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
