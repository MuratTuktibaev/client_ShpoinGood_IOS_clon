//
//  RealtySellOutPageViewController.swift
//  client
//
//  Created by Ualikhan Sabden on 31.01.2024.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class RealtySellOutPageViewController: UIViewController, UIViewControllerTransitioningDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "RealtySellOutPageVC"
    
    var IS_SHOWN = false
    
    @IBOutlet weak var headerLabel: UILabel!
    
    @IBOutlet weak var backView: UIView!
    
    var rentOutEmptyVC: RealtySellOutEmptyViewController?
    var rentOutBannedVC: RealtySellOutBannedViewController?
    var rentOutRemovedVC: RealtySellOutRemovedViewController?
    
    var currentSelectedBtn = 0// MARK: NEED FIX
    var pageVC = RealtySellOutPagerViewController(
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
        
        // Устанавливаем надписи элементов
        self.setCurrentText()
        
        // Ставим первую страницу видмой
        self.updateButtons(
            selectedLabelBtn: self.tabButtonActiveLabel,
            unselectedLabelBtn1: self.tabButtonModerationLabel,
            unselectedLabelBtn2: self.tabButtonArchiveLabel,
            activeView: self.tabButtonActiveActiveView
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
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        // Отправляем FCM токен
        if GloVar.shared.estate_back_active == false {
            self.sendDevice()
        }

        self.view.frame = GloVar.shared.main_frame!
        // Обновление списка
        self.refreshPage()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        // GloVar.shared.FOREGROUND_VC = nil
        
        if self.rentOutEmptyVC != nil {
            self.rentOutEmptyVC?.removeFromParent()
        }
        self.rentOutEmptyVC = nil
        
        if self.rentOutBannedVC != nil {
            self.rentOutBannedVC?.removeFromParent()
        }
        self.rentOutBannedVC = nil
        
        if self.rentOutRemovedVC != nil {
            self.rentOutRemovedVC?.removeFromParent()
        }
        self.rentOutRemovedVC = nil
        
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
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.changeIndex(notification:)),
            name: NSNotification.Name(rawValue: BROADCAST_RENT_OUT_UPDATE_TABS),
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
                        selectedLabelBtn: self.tabButtonActiveLabel,
                        unselectedLabelBtn1: self.tabButtonModerationLabel,
                        unselectedLabelBtn2: self.tabButtonArchiveLabel,
                        activeView: self.tabButtonActiveActiveView
                    )
                    self.currentSelectedBtn = 0
                    break
                case 1:
                    self.updateButtons(
                        selectedLabelBtn: self.tabButtonModerationLabel,
                        unselectedLabelBtn1: self.tabButtonActiveLabel,
                        unselectedLabelBtn2: self.tabButtonArchiveLabel,
                        activeView: self.tabButtonModerationActiveView
                    )
                    self.currentSelectedBtn = 1
                    break
                case 2:
                    self.updateButtons(
                        selectedLabelBtn: self.tabButtonArchiveLabel,
                        unselectedLabelBtn1: self.tabButtonActiveLabel,
                        unselectedLabelBtn2: self.tabButtonModerationLabel,
                        activeView: self.tabButtonArchiveActiveView
                    )
                    self.currentSelectedBtn = 2
                    break
                default:
                    self.updateButtons(
                        selectedLabelBtn: self.tabButtonActiveLabel,
                        unselectedLabelBtn1: self.tabButtonModerationLabel,
                        unselectedLabelBtn2: self.tabButtonArchiveLabel,
                        activeView: self.tabButtonActiveActiveView
                    )
                    self.currentSelectedBtn = 0
                    break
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
    func sendDevice() {
        var send = false
        if GloVar.shared.getPref(key: PREF_REALTY_DEVICE_ID_IS_NEW, def: "") == "1" {
            send = true
        } else {
            if GloVar.shared.getPref(key: PREF_REALTY_DEVICE_CABINET_ID, def: "") != GloVar.shared.getPref(key: PREF_REALTY_CABINET_TOKEN, def: "") {
                send = true
            }
        }
        if send {
            
            let device = DeviceEstate() // MARK: NEED FIX
            let device_id = device.getDeviceId()
            
            if device_id != "" {
                var params = [String: Any]()
                params["device_id"] = device_id as Any
                device.sendDeviceToServer(
                    activity: self,
                    params: params,
                    success: { result in
                        GloVar.shared.setPref(key: PREF_REALTY_DEVICE_CABINET_ID, value: GloVar.shared.getPref(key: PREF_REALTY_CABINET_TOKEN, def: ""))
                    },
                    error: { error in
                        self.showErrorAlert(error: error)
                    }
                )
            }
        } else {
            GloVar.shared.setPref(key: PREF_REALTY_DEVICE_CABINET_ID, value: GloVar.shared.getPref(key: PREF_REALTY_CABINET_TOKEN, def: ""))
        }
    }
    
    @IBOutlet weak var addItemButtonBackView: UIView!
    @IBOutlet weak var addItemButton: MKButton!
    @IBAction func addItemButton_Click(_ sender: Any) { // MARK: Show POP up view
        GloVar.shared.delay(addItemButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                
                // Очищаем анкету
                GloVar.shared.setPref(key: PREF_REALTY_SELL_OUT_ANKETA, value: "[]")
                
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "RealtySellOutItemAnketaSelectMethodVC") as! RealtySellOutItemAnketaSelectMethodViewController // MARK: NEED FIX
                vc.parentVC = self
                vc.transitioningDelegate = self
                vc.modalPresentationStyle = .custom
                self.present(
                    vc,
                    animated: true,
                    completion: {
                        
                    }
                )
                
            })
        }
    }
    
    @IBOutlet weak var tabButtonActiveLabel: UILabel!
    @IBOutlet weak var tabButtonActiveActiveView: UIView!
    @IBOutlet weak var tabButtonActive: MKButton!
    @IBAction func tabButtonActive_Click(_ sender: Any){
        GloVar.shared.delay(tabButtonActive.rippleDuration) {
            self.updateButtons(
                selectedLabelBtn: self.tabButtonActiveLabel,
                unselectedLabelBtn1: self.tabButtonModerationLabel,
                unselectedLabelBtn2: self.tabButtonArchiveLabel,
                activeView: self.tabButtonActiveActiveView
            )
            self.pageVC.changeViewController(
                currentIndex: self.currentSelectedBtn,
                nextIndex: 0
            )
            self.currentSelectedBtn = 0
        }
    }

    @IBOutlet weak var tabButtonModerationLabel: UILabel!
    @IBOutlet weak var tabButtonModerationActiveView: UIView!
    @IBOutlet weak var tabButtonModeration: MKButton!
    @IBAction func tabButtonModeration_Click(_ sender: Any){
        GloVar.shared.delay(tabButtonModeration.rippleDuration) {
            self.updateButtons(
                selectedLabelBtn: self.tabButtonModerationLabel,
                unselectedLabelBtn1: self.tabButtonActiveLabel,
                unselectedLabelBtn2: self.tabButtonArchiveLabel,
                activeView: self.tabButtonModerationActiveView
            )
            self.pageVC.changeViewController(
                currentIndex: self.currentSelectedBtn,
                nextIndex: 1
            )
            self.currentSelectedBtn = 1
        }
    }

    @IBOutlet weak var tabButtonArchiveLabel: UILabel!
    @IBOutlet weak var tabButtonArchiveActiveView: UIView!
    @IBOutlet weak var tabButtonArchive: MKButton!
    @IBAction func tabButtonArchive_Click(_ sender: Any){
        GloVar.shared.delay(tabButtonArchive.rippleDuration) {
            self.updateButtons(
                selectedLabelBtn: self.tabButtonArchiveLabel,
                unselectedLabelBtn1: self.tabButtonModerationLabel,
                unselectedLabelBtn2: self.tabButtonActiveLabel,
                activeView: self.tabButtonArchiveActiveView
            )
            self.pageVC.changeViewController(
                currentIndex: self.currentSelectedBtn,
                nextIndex: 2
            )
            self.currentSelectedBtn = 2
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
            self.headerLabel.text = setEstateLocale(name: "MY_ADS")
            self.tabButtonActiveLabel.text = setEstateLocale(name: "ACTIVE")
            self.tabButtonModerationLabel.text = setEstateLocale(name: "MODERATION")
            self.tabButtonArchiveLabel.text = setEstateLocale(name: "ARCHIVE")
        })
    }
    
    func updateButtons(
        selectedLabelBtn: UILabel,
        unselectedLabelBtn1: UILabel,
        unselectedLabelBtn2: UILabel,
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
            unselectedLabelBtn2.textColor = COLOR_APP_TEXT_MIDDLE

            self.tabButtonActiveActiveView.isHidden = true
            self.tabButtonModerationActiveView.isHidden = true
            self.tabButtonArchiveActiveView.isHidden = true
            activeView.isHidden = false
        })
    }
    
    func refreshPage() {
        let profile = ProfileEstate()// MARK: NEED FIX
        let cabinet_token = profile.getCabinetToken()
        if cabinet_token == "" {
            self.openEmptyForm()
        } else {
            let profile = ProfileEstate()// MARK: NEED FIX
            profile.getProfilePersonalDataFromServer(
                activity: self,
                params: "",
                success: {personal_data in
                    switch personal_data["status"] as! String {
                    case "active":
                        profile.getProfilePersonalDataFromServer(
                            activity: self,
                            params: "",
                            success: { personal_data in
                                self.clearEmptyForm()
                                self.clearBannedForm()
                                self.clearRemovedForm()
                                DispatchQueue.main.async(execute: {
                                    self.addItemButtonBackView.isHidden = false
                                })
                            },
                            error: { error in
                                self.showErrorAlert(error: error)
                            }
                        )
                        
                        switch self.currentSelectedBtn {
                        case 0:
                            self.updateButtons(
                                selectedLabelBtn: self.tabButtonActiveLabel,
                                unselectedLabelBtn1: self.tabButtonModerationLabel,
                                unselectedLabelBtn2: self.tabButtonArchiveLabel,
                                activeView: self.tabButtonActiveActiveView
                            )
                            break
                        case 1:
                            self.updateButtons(
                                selectedLabelBtn: self.tabButtonModerationLabel,
                                unselectedLabelBtn1: self.tabButtonActiveLabel,
                                unselectedLabelBtn2: self.tabButtonArchiveLabel,
                                activeView: self.tabButtonModerationActiveView
                            )
                            break
                        case 2:
                            self.updateButtons(
                                selectedLabelBtn: self.tabButtonArchiveLabel,
                                unselectedLabelBtn1: self.tabButtonActiveLabel,
                                unselectedLabelBtn2: self.tabButtonModerationLabel,
                                activeView: self.tabButtonArchiveActiveView
                            )
                            break
                        default:
                            break
                        }
                        break
                    case "banned":
                        self.openBannedForm()
                        break
                    case "removed":
                        self.openRemovedForm(restore_date: personal_data["restore_date"] as! String)
                        break
                    case "removed_forever":
                        profile.saveCabinetToken(token: "")
                        self.sendDevice()
                        self.openEmptyForm()
                        break
                    default:
                        break
                    }
                },
                error: {error in
                    DispatchQueue.main.async(execute: {
                        self.showErrorAlert(error: error)
                        let profile = ProfileEstate()// MARK: NEED FIX
                        profile.saveCabinetToken(token: "")
                        self.sendDevice()
                        self.addItemButtonBackView.isHidden = true
                        self.refreshPage()
                    })
                }
            )
        }
    }
    
    func openEmptyForm() {
        DispatchQueue.main.async(execute: {
            /*
            if GloVar.shared.mainVC!.profilePageVC == nil {
                return
            }
            */
            
            self.clearBannedForm()
            self.clearRemovedForm()
            self.addItemButtonBackView.isHidden = true
            
            if self.rentOutEmptyVC == nil {
                self.rentOutEmptyVC = self.storyboard?.instantiateViewController(withIdentifier: "RealtySellOutEmptyVC") as? RealtySellOutEmptyViewController
                self.rentOutEmptyVC?.parentVC = self
                self.rentOutEmptyVC!.view.alpha = 0
                self.rentOutEmptyVC!.view.frame = self.backView.frame

                // Показываем окно
                UIView.transition(
                    with: self.view,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.view.addSubview(self.rentOutEmptyVC!.view)
                        self.rentOutEmptyVC!.view.alpha = 1
                    },
                    completion: { _ in
                        
                    }
                )
            }
        })
    }
    
    func openBannedForm() {
        DispatchQueue.main.async(execute: {
            /*
            if GloVar.shared.mainVC!.profilePageVC == nil {
                return
            }
            */
            
            self.clearEmptyForm()
            self.clearRemovedForm()
            self.addItemButtonBackView.isHidden = true
            
            if self.rentOutBannedVC == nil {
                self.rentOutBannedVC = self.storyboard?.instantiateViewController(withIdentifier: "RealtySellOutBannedVC") as? RealtySellOutBannedViewController
                self.rentOutBannedVC?.parentVC = self
                self.rentOutBannedVC!.view.alpha = 0
                self.rentOutBannedVC!.view.frame = self.backView.frame

                // Показываем окно
                UIView.transition(
                    with: self.view,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.view.addSubview(self.rentOutBannedVC!.view)
                        self.rentOutBannedVC!.view.alpha = 1
                    },
                    completion: { _ in
                        
                    }
                )
            }
        })
    }
    
    func openRemovedForm(restore_date: String) {
        DispatchQueue.main.async(execute: {
            /*
            if GloVar.shared.mainVC!.profilePageVC == nil {
                return
            }
            */
            
            self.clearEmptyForm()
            self.clearBannedForm()
            self.addItemButtonBackView.isHidden = true
            
            if self.rentOutRemovedVC == nil {
                self.rentOutRemovedVC = self.storyboard?.instantiateViewController(withIdentifier: "RealtySellOutRemovedVC") as? RealtySellOutRemovedViewController
                self.rentOutRemovedVC?.parentVC = self
                self.rentOutRemovedVC?.restore_date = restore_date
                self.rentOutRemovedVC!.view.alpha = 0
                self.rentOutRemovedVC!.view.frame = self.backView.frame

                // Показываем окно
                UIView.transition(
                    with: self.view,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.view.addSubview(self.rentOutRemovedVC!.view)
                        self.rentOutRemovedVC!.view.alpha = 1
                    },
                    completion: { _ in
                        
                    }
                )
            }
        })
    }

    func clearEmptyForm() {
        DispatchQueue.main.async(execute: {
            if self.rentOutEmptyVC != nil {
                UIView.transition(
                    with: self.view,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.rentOutEmptyVC?.view.removeFromSuperview()
                    },
                    completion: { _ in
                        self.rentOutEmptyVC = nil
                    }
                )
            }
        })
    }
    
    func clearBannedForm() {
        DispatchQueue.main.async(execute: {
            if self.rentOutBannedVC != nil {
                UIView.transition(
                    with: self.view,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.rentOutBannedVC?.view.removeFromSuperview()
                    },
                    completion: { _ in
                        self.rentOutBannedVC = nil
                    }
                )
            }
        })
    }
    
    func clearRemovedForm() {
        DispatchQueue.main.async(execute: {
            if self.rentOutRemovedVC != nil {
                UIView.transition(
                    with: self.view,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.rentOutRemovedVC?.view.removeFromSuperview()
                    },
                    completion: { _ in
                        self.rentOutRemovedVC = nil
                    }
                )
            }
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
