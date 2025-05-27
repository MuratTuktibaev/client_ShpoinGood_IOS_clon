//
//  RealtySellOutItemViewController.swift
//  client
//
//  Created by Ualikhan Sabden on 04.04.2024.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class RealtySellOutItemViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "RealtySellOutItemVC"
    
    var IS_SHOWN = false
    
    var item_id: Int?
    var price_label = ""
    var properties_label = ""
    var bookingFlag: Bool = false
    
    @IBOutlet weak var headerPriceLabel: UILabel!
    @IBOutlet weak var headerPropertiesLabel: UILabel!
    
    var currentSelectedBtn = 0
    var pageVC = RealtySellOutItemPagerViewController(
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
            selectedLabelBtn: self.tabButtonAdsLabel,
            unselectedLabelBtn1: self.tabButtonBookingLabel,
            activeView: self.tabButtonAdsActiveView
        )
        
        // Добавляем контроллер просмотра страниц
        self.pageVC.item_id = self.item_id
        self.pageVC.parentVC = self
        
        self.pageVC.view.frame = CGRect(
            x: 0.0,
            y: 0.0,
            width: self.tabContentView.frame.width,
            height: self.tabContentView.frame.height
        )
        self.addChild(self.pageVC)
        self.tabContentView.addSubview(self.pageVC.view)
        
        if self.price_label == "" {
            let estate = Realty()
            estate.getSellOutItemFromServer(
                activity: self,
                id: String(self.item_id!),
                params: "",
                success: { item_data in
                    self.price_label = item_data["price_label"] as! String
                    self.bookingFlag = item_data["orders"] as! Bool
                    let dot = " \u{25CF} "
                    var properties = ""
                    let properties_obj = item_data["properties"] as! [String: Any]
                    let properties_array = properties_obj["short"] as! Array<String>
                    if properties_array.count > 0 {
                        for j in 0...properties_array.count - 1 {
                            if j == 0 {
                                properties = properties_array[j]
                            } else {
                                properties = properties + dot +  properties_array[j]
                            }
                        }
                    }
                    self.properties_label = properties
                
                    self.setCurrentText()
                    
                    ProgressHUD.dismiss()
                    DispatchQueue.main.async(execute: {
                        self.headerPriceLabel.text = self.price_label
                        self.headerPropertiesLabel.text = self.properties_label
                    })
                },
                error: { error in
                    self.showErrorAlert(error: error)
                    ProgressHUD.dismiss()
                }
            )
        } else {
            DispatchQueue.main.async(execute: {
                self.headerPriceLabel.text = self.price_label
                self.headerPropertiesLabel.text = self.properties_label
            })
        }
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
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.changeIndex(notification:)),
            name: NSNotification.Name(rawValue: BROADCAST_RENT_OUT_ITEM_UPDATE_TABS),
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
                        selectedLabelBtn: self.tabButtonAdsLabel,
                        unselectedLabelBtn1: self.tabButtonBookingLabel,
                        activeView: self.tabButtonAdsActiveView
                    )
                    self.currentSelectedBtn = 0
                case 1:
                    self.updateButtons(
                        selectedLabelBtn: self.tabButtonBookingLabel,
                        unselectedLabelBtn1: self.tabButtonAdsLabel,
                        activeView: self.tabButtonBookingActiveView
                    )
                    self.currentSelectedBtn = 1
                default:
                    self.updateButtons(
                        selectedLabelBtn: self.tabButtonAdsLabel,
                        unselectedLabelBtn1: self.tabButtonBookingLabel,
                        activeView: self.tabButtonAdsActiveView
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

    @IBOutlet weak var tabButtonAdsLabel: UILabel!
    @IBOutlet weak var tabButtonAdsActiveView: UIView!
    @IBOutlet weak var tabButtonAds: MKButton!
    @IBAction func tabButtonAds_Click(_ sender: Any){
        GloVar.shared.delay(tabButtonAds.rippleDuration) {
            self.updateButtons(
                selectedLabelBtn: self.tabButtonAdsLabel,
                unselectedLabelBtn1: self.tabButtonBookingLabel,
                activeView: self.tabButtonAdsActiveView
            )
            self.pageVC.changeViewController(
                currentIndex: self.currentSelectedBtn,
                nextIndex: 0
            )
            self.currentSelectedBtn = 0
        }
    }

    @IBOutlet weak var tabButtonBookingLabel: UILabel!
    @IBOutlet weak var tabButtonBookingActiveView: UIView!
    @IBOutlet weak var tabButtonBooking: MKButton!
    @IBAction func tabButtonBooking_Click(_ sender: Any){
        GloVar.shared.delay(tabButtonBooking.rippleDuration) {
            self.updateButtons(
                selectedLabelBtn: self.tabButtonBookingLabel,
                unselectedLabelBtn1: self.tabButtonAdsLabel,
                activeView: self.tabButtonBookingActiveView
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
        DispatchQueue.main.async(execute: {
            self.tabButtonAdsLabel.text = setEstateLocale(name: "ADS")
//            if self.bookingFlag {
//                let fullString = NSMutableAttributedString(string: "")
//                
//                let imageAttachment = NSTextAttachment()
//                imageAttachment.image = UIImage(named: "new_filled_icon")
//                imageAttachment.bounds = CGRect(x: -1, y: 6, width: 10, height: 10)
//                
//                fullString.append(NSAttributedString(string: setEstateLocale(name: "APPLICATIONS")))
//                fullString.append(NSAttributedString(attachment: imageAttachment))
//                self.tabButtonBookingLabel.attributedText = fullString
//            } else {
                
                self.tabButtonBookingLabel.text = setEstateLocale(name: "APPLICATIONS")
//            }
             
        })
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

            if let selectedLabelAttributedText = selectedLabelBtn.attributedText {
                let mutableAttributedText = NSMutableAttributedString(attributedString: selectedLabelAttributedText)
                
                mutableAttributedText.addAttribute(.foregroundColor, value: COLOR_APP_PURPLE, range: NSRange(location: 0, length: mutableAttributedText.length))
                
                selectedLabelBtn.attributedText = mutableAttributedText
            }
                
            if let unselectedLabelAttributedText = unselectedLabelBtn1.attributedText {
                let mutableAttributedText = NSMutableAttributedString(attributedString: unselectedLabelAttributedText)
                
                mutableAttributedText.addAttribute(.foregroundColor, value: COLOR_APP_TEXT_MIDDLE, range: NSRange(location: 0, length: mutableAttributedText.length))
                
                unselectedLabelBtn1.attributedText = mutableAttributedText
            }
            
            self.tabButtonAdsActiveView.isHidden = true
            self.tabButtonBookingActiveView.isHidden = true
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
