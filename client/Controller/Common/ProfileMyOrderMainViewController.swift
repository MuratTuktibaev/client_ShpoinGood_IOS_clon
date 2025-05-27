//
//  ProfileMyOrderMainViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 24.11.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class ProfileMyOrderMainViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "ProfileMyOrderMainVC"
    
    var IS_SHOWN = false
    
    @IBOutlet weak var headerLabel: UILabel!
    
    var currentSelectedBtn = 0
    var pageVC = ProfileMyOrderPageViewController(
        transitionStyle: UIPageViewController.TransitionStyle.scroll,
        navigationOrientation: UIPageViewController.NavigationOrientation.horizontal,
        options: nil
    )
    @IBOutlet weak var tabContentView: UIView!
    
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
            
            // Ставим первую страницу видмой
            self.updateButtons(
                selectedLabelBtn: self.tabButtonCurrentLabel,
                unselectedLabelBtn1: self.tabButtonCompleteLabel,
                activeView: self.tabButtonCurrentActiveView
            )
            
            // Добавляем контроллер просмотра страниц
            self.pageVC.view.frame = CGRect(
                x: 0.0,
                y: 0.0,
                width: self.tabContentView.frame.width,
                height: self.tabContentView.frame.height
            )
            self.addChild(self.pageVC)
            self.tabContentView.addSubview(self.pageVC.view)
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
        
        let profile = Profile()
        let cabinet_token = profile.getCabinetToken()
        if cabinet_token == "" {
            self.backFunction()
            return
        }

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
            name: Notification.Name(rawValue: BROADCAST_CHANGE_LANGUAGE),
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.changeIndex(notification:)),
            name: NSNotification.Name(rawValue: BROADCAST_PROFILE_MY_ORDER_UPDATE_TABS),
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

    @objc func changeIndex(notification: NSNotification){
        if let dict = notification.userInfo as NSDictionary? {
            if let index = dict["index"] as? Int{
                switch index {
                case 0:
                    self.updateButtons(
                        selectedLabelBtn: self.tabButtonCurrentLabel,
                        unselectedLabelBtn1: self.tabButtonCompleteLabel,
                        activeView: self.tabButtonCurrentActiveView
                    )
                    self.currentSelectedBtn = 0
                case 1:
                    self.updateButtons(
                        selectedLabelBtn: self.tabButtonCompleteLabel,
                        unselectedLabelBtn1: self.tabButtonCurrentLabel,
                        activeView: self.tabButtonCompleteActiveView
                    )
                    self.currentSelectedBtn = 1
                default:
                    self.updateButtons(
                        selectedLabelBtn: self.tabButtonCurrentLabel,
                        unselectedLabelBtn1: self.tabButtonCompleteLabel,
                        activeView: self.tabButtonCurrentActiveView
                    )
                    self.currentSelectedBtn = 0
                }
            }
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

    @IBOutlet weak var tabButtonCurrentLabel: UILabel!
    @IBOutlet weak var tabButtonCurrentActiveView: UIView!
    @IBOutlet weak var tabButtonCurrent: MKButton!
    @IBAction func tabButtonCurrent_Click(_ sender: Any){
        GloVar.shared.delay(tabButtonCurrent.rippleDuration) {
            self.updateButtons(
                selectedLabelBtn: self.tabButtonCurrentLabel,
                unselectedLabelBtn1: self.tabButtonCompleteLabel,
                activeView: self.tabButtonCurrentActiveView
            )
            self.pageVC.changeViewController(
                currentIndex: self.currentSelectedBtn,
                nextIndex: 0
            )
            self.currentSelectedBtn = 0
        }
    }

    @IBOutlet weak var tabButtonCompleteLabel: UILabel!
    @IBOutlet weak var tabButtonCompleteActiveView: UIView!
    @IBOutlet weak var tabButtonComplete: MKButton!
    @IBAction func tabButtonComplete_Click(_ sender: Any){
        GloVar.shared.delay(tabButtonComplete.rippleDuration) {
            self.updateButtons(
                selectedLabelBtn: self.tabButtonCompleteLabel,
                unselectedLabelBtn1: self.tabButtonCurrentLabel,
                activeView: self.tabButtonCompleteActiveView
            )
            self.pageVC.changeViewController(
                currentIndex: self.currentSelectedBtn,
                nextIndex: 1
            )
            self.currentSelectedBtn = 1
        }
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        self.headerLabel.text = setLocale(name: "MY_ORDERS")
        self.tabButtonCurrentLabel.text = setLocale(name: "CURRENT")
        self.tabButtonCompleteLabel.text = setLocale(name: "COMPLETED")
    }
    
    func updateButtons(
        selectedLabelBtn: UILabel,
        unselectedLabelBtn1: UILabel,
        activeView: UIView
    ){
        //selectedBtn.setTitleColor(COLOR_APP_PURPLE, for: .normal)
        //selectedBtn.setTitleColor(.white, for: .selected)
        //selectedBtn.backgroundColor = .black

        //unselectedBtn1.setTitleColor(COLOR_APP_TEXT_MIDDLE, for: .normal)
        //unselectedBtn1.setTitleColor(.black, for: .selected)
        //unselectedBtn1.backgroundColor = .clear
        
        DispatchQueue.main.async(execute: {
            selectedLabelBtn.textColor = COLOR_APP_PURPLE
            unselectedLabelBtn1.textColor = COLOR_APP_TEXT_MIDDLE
            
            self.tabButtonCurrentActiveView.isHidden = true
            self.tabButtonCompleteActiveView.isHidden = true
            activeView.isHidden = false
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



