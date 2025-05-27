//
//  EstateRentOutItemAnketaCompleteViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 13.08.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateRentOutItemAnketaCompleteViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateRentOutItemAnketaCompleteVC"
    
    var IS_SHOWN = false
    
    var item_id: Int?
    var parentVC: UIViewController?
    var is_new = false
    
    @IBOutlet weak var itemCompleteTitleLabel: UILabel!
    @IBOutlet weak var itemCompleteDescriptionLabel: UILabel!
    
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
        
        self.goToRentOutItemButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
        self.goToRentOutItemButton.layer.borderWidth = 0.5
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
        
        self.view.frame = self.view.bounds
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
        self.parentVC!.performSegueToReturnBack()
        self.parentVC = nil
        
        /*
        let nc = NotificationCenter.default
        var dataToSend = [
            "answer": "CropVC"
        ]
        nc.post(name: NSNotification.Name(BROADCAST_CLOSE_ACTIVITY), object: nil, userInfo: dataToSend)
        
        dataToSend["answer"] = "PhotoVC"
        nc.post(name: NSNotification.Name(BROADCAST_CLOSE_ACTIVITY), object: nil, userInfo: dataToSend)
        */
    }

    @IBOutlet weak var goToRentOutItemButton: MKButton!
    @IBAction func goToRentOutItemButton_Click(_ sender: Any) {
        GloVar.shared.delay(goToRentOutItemButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                
                if self.is_new == false {
                    GloVar.shared.rent_out_item_after_complete = self.item_id!
                }
                
                self.backFunction()
                
                /*
                weak var pvc = self.presentingViewController
                self.dismiss(
                    animated: true,
                    completion: {
                        let vc = self.storyboard?.instantiateViewController(withIdentifier: "EstateRentOutItemVC") as? EstateRentOutItemViewController
                        vc!.item_id = self.item_id
                        pvc?.present(
                            vc!,
                            animated: true,
                            completion: {
                                
                            }
                        )
                    }
                )
                */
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
            self.itemCompleteTitleLabel.text = setEstateLocale(name: "SEND_TO_MODERATION_TITLE")
            self.itemCompleteDescriptionLabel.text = setEstateLocale(name: "SEND_TO_MODERATION_DESC")
            
            self.goToRentOutItemButton.setTitle(setEstateLocale(name: "GO_TO_ADS"), for: .normal)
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

