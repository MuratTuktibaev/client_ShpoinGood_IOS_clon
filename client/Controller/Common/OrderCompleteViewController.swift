//
//  OrderCompleteViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 09.09.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class OrderCompleteViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "OrderCompleteVC"
    
    var IS_SHOWN = false
    
    var current_order_answer: [String: Any]?
    
    @IBOutlet weak var orderCompleteTitleLabel: UILabel!
    @IBOutlet weak var orderCompleteDescriptionLabel: UILabel!
    @IBOutlet weak var orderNumberLabel: UILabel!
    
    var web_opened = false
    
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
            
            let number = String(self.current_order_answer!["number"] as! Int)
            self.orderNumberLabel.text = "#" + number
            
            self.goToMainButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
            self.goToMainButton.layer.borderWidth = 0.5
        })
        
        /*
        if self.current_order_answer!["payment_online"] as! Bool {
            self.goToPaymentButton.isHidden = false
        } else {
            self.goToPaymentButton.isHidden = true
        }
        */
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
        
        let profile = Profile()
        let cabinet_token = profile.getCabinetToken()
        if cabinet_token == "" {
            self.backFunction()
            return
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        if (
            self.current_order_answer!["payment_online"] as! Bool &&
            self.web_opened == false
        ) {
            DispatchQueue.main.async(execute: {
                if self.current_order_answer!["payment_url"] as! String != "" {
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "WebPaymentVC") as! WebPaymentViewController
                    vc.payment_url = self.current_order_answer!["payment_url"] as! String
                    vc.payment_success = self.current_order_answer!["payment_success"] as! String
                    vc.payment_failure = self.current_order_answer!["payment_failure"] as! String
                    self.present(
                        vc,
                        animated: true,
                        completion: {
                            self.web_opened = true
                        }
                    )
                }
                /*
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "WebPaymentVC") as! WebPaymentViewController
                self.view.addSubview(vc.view)
                vc.parentVC = self
                vc.payment_url = order_data["payment_url"] as! String
                vc.payment_success = order_data["payment_success"] as! String
                vc.payment_failure = order_data["payment_failure"] as! String
                vc.view.alpha = 0
                
                // Устанавливаем контейнер анимации
                let animationContainerView = UIView(frame: self.view.bounds)
                animationContainerView.frame = self.view.bounds
                self.view.addSubview(animationContainerView)
                UIView.transition(
                    with: animationContainerView,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        animationContainerView.addSubview(vc.view)
                        vc.view.alpha = 1
                    },
                    completion: { _ in
                        ProgressHUD.dismiss()
                    }
                )
                */
            })
        }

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
            selector: #selector(self.resetLanguage(notification:)),
            name: Notification.Name(rawValue: BROADCAST_CHANGE_LANGUAGE),
            object: nil
        )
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

    @IBOutlet weak var goToMyOrdersButton: MKButton!
    @IBAction func goToMyOrdersButton_Click(_ sender: Any) {
        GloVar.shared.delay(goToMyOrdersButton.rippleDuration) {
            weak var pvc = self.presentingViewController
            self.dismiss(
                animated: true,
                completion: {
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "ProfileMyOrderMainVC") as? ProfileMyOrderMainViewController
                    pvc?.present(
                        vc!,
                        animated: true,
                        completion: {
                            
                        }
                    )
                }
            )
        }
    }

    @IBOutlet weak var goToMainButton: MKButton!
    @IBAction func goToMainButton_Click(_ sender: Any) {
        GloVar.shared.delay(goToMainButton.rippleDuration) {
            GloVar.shared.go_to_main_from_basket = true
            self.backFunction()
        }
    }

    /*
    @IBOutlet weak var goToPaymentButton: MKButton!
    @IBAction func goToPaymentButton_Click(_ sender: Any) {
        GloVar.shared.delay(goToPaymentButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "WebPaymentVC") as! WebPaymentViewController
                self.view.addSubview(vc.view)
                vc.parentVC = self.parentVC
                vc.payment_url = self.current_order_answer!["payment_url"] as! String
                vc.payment_success = self.current_order_answer!["payment_success"] as! String
                vc.payment_failure = self.current_order_answer!["payment_failure"] as! String
                vc.view.alpha = 0
                
                // Устанавливаем контейнер анимации
                let animationContainerView = UIView(frame: self.view.bounds)
                animationContainerView.frame = self.view.bounds
                self.view.addSubview(animationContainerView)
                UIView.transition(
                    with: animationContainerView,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        animationContainerView.addSubview(vc.view)
                        vc.view.alpha = 1
                    },
                    completion: { _ in
                        ProgressHUD.dismiss()
                    }
                )
            })
        }
    }
    */
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        self.orderCompleteTitleLabel.text = setLocale(name: "ALERT_ORDER_SUCCEFULLY_PLACED")
        self.orderCompleteDescriptionLabel.text = setLocale(name: "YOUR_ORDER_NUMBER")
        
        self.goToMyOrdersButton.setTitle(setLocale(name: "ORDER_TRACKING"), for: .normal)
        self.goToMainButton.setTitle(setLocale(name: "TO_MAIN"), for: .normal)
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
