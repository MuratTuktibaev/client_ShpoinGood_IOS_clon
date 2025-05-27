//
//  EstateToRentItemBookingAnketaCompleteViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 02.08.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateToRentItemBookingAnketaCompleteViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateToRentItemBookingAnketaCompleteVC"
    
    var IS_SHOWN = false
    
    @IBOutlet weak var bookingCompleteTitleLabel: UILabel!
    @IBOutlet weak var bookingCompleteDescriptionLabel: UILabel!
    @IBOutlet weak var bookingHeaderNumberLabel: UILabel!
    @IBOutlet weak var bookingNumberLabel: UILabel!
    
    var web_opened = false
    var payment_success = false
    
    var parentVC: EstateToRentItemBookingAnketaViewController?
    var anketa_response: [String: Any]?
    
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
        
        DispatchQueue.main.async(execute: {
            let number = String(self.anketa_response!["id"] as! Int)
            self.bookingNumberLabel.text = "#" + number
            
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
        
        if self.parentVC != nil {
            self.parentVC!.performSegueToReturnBack()
            self.parentVC = nil
        }
        
        if GloVar.shared.go_to_main_from_basket {
            self.backFunction()
            return
        }
        
        if GloVar.shared.go_to_estate_main_from_booking {
            self.backFunction()
            return
        }
        
        let profile = ProfileEstate()
        let cabinet_token = profile.getCabinetToken()
        if cabinet_token == "" {
            self.backFunction()
            return
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        if (
            self.anketa_response!["payment_redirect"] as! Bool &&
            self.web_opened == false
        ) {
            DispatchQueue.main.async(execute: {
                var alert_text = ""
                if self.anketa_response!["payment_url"] is NSNull {
                    alert_text = "payment_url is null \n"
                }
                if self.anketa_response!["payment_success"] is NSNull {
                    alert_text = "payment_success is null \n"
                }
                if self.anketa_response!["payment_failure"] is NSNull {
                    alert_text = "payment_failure is null \n"
                }
                if alert_text != "" {
                    self.showErrorAlert(error: alert_text)
                    return
                }
                
                self.goToPaymentButton.isHidden = true
                
                if self.anketa_response!["payment_url"] as! String != "" {
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "EstateWebPaymentVC") as! EstateWebPaymentViewController
                    vc.payment_url = self.anketa_response!["payment_url"] as! String
                    vc.payment_success = self.anketa_response!["payment_success"] as! String
                    vc.payment_failure = self.anketa_response!["payment_failure"] as! String
                    self.present(
                        vc,
                        animated: true,
                        completion: {
                            self.web_opened = true
                        }
                    )
                }
            })
        } else {
            self.goToPaymentButton.isHidden = false
        }
        
        if self.anketa_response!["payment_success"] as? String != "" && self.anketa_response!["payment_success"] as? String != nil {
            self.goToPaymentButton.isHidden = true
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
            name: Notification.Name(rawValue: BROADCAST_ESTATE_CHANGE_LANGUAGE),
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

    @IBOutlet weak var goToMainButton: MKButton!
    @IBAction func goToMainButton_Click(_ sender: Any) {
        GloVar.shared.delay(goToMainButton.rippleDuration) {
            GloVar.shared.go_to_estate_main_from_booking = true
            self.backFunction()
        }
    }

    @IBOutlet weak var goToPaymentButton: MKButton!
    @IBAction func goToPaymentButton_Click(_ sender: Any) {
        GloVar.shared.delay(goToPaymentButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                var alert_text = ""
                if self.anketa_response!["payment_url"] is NSNull {
                    alert_text = "payment_url is null \n"
                }
                if self.anketa_response!["payment_success"] is NSNull {
                    alert_text = "payment_success is null \n"
                }
                if self.anketa_response!["payment_failure"] is NSNull {
                    alert_text = "payment_failure is null \n"
                }
                if alert_text != "" {
                    self.showErrorAlert(error: alert_text)
                    return
                }
                
                if self.anketa_response!["payment_url"] as! String != "" {
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "EstateWebPaymentVC") as! EstateWebPaymentViewController
                    vc.payment_url = self.anketa_response!["payment_url"] as! String
                    vc.payment_success = self.anketa_response!["payment_success"] as! String
                    vc.payment_failure = self.anketa_response!["payment_failure"] as! String
                    self.present(
                        vc,
                        animated: true,
                        completion: {
                            self.web_opened = true
                            self.goToPaymentButton.isHidden = true
                        }
                    )
                }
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
        DispatchQueue.main.async(execute: {
            self.bookingCompleteTitleLabel.text = setEstateLocale(name: "ALERT_ORDER_SUCCEFULLY_PLACED")
            self.bookingCompleteDescriptionLabel.text = setEstateLocale(name: "WAIT_OWNER_CONFIRM")
            self.bookingHeaderNumberLabel.text = setEstateLocale(name: "BOOKING_NUMBER")
            
            self.goToPaymentButton.setTitle(setEstateLocale(name: "GO_TO_PAYMENT"), for: .normal)
            self.goToMainButton.setTitle(setEstateLocale(name: "TO_MAIN"), for: .normal)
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

