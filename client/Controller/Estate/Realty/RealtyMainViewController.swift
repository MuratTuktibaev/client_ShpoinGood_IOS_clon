//
//  RealtyMainViewController.swift
//  client
//
//  Created by Ualikhan Sabden on 29.01.2024.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class RealtyMainViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "RealtyMainVC"
    
    var IS_SHOWN = false
    
    var foregroundPage: UIViewController?
    
    var toBuyPageVC: RealtyToBuyPageViewController?
    var favoritePageVC: RealtyFavoritePageViewController?
    var sellOutPageVC: RealtySellOutPageViewController?
    var profilePageVC: EstateProfilePageViewController?
    //var profilePageVC: UIViewController?
    
    //var parentVC: LaunchViewController?

    @IBOutlet weak var animationContainerView: UIView!
    var bottom_menu_change_complete = true
    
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
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(true)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(true)
        
        //TODO: -
        GloVar.shared.go_to_estate_main_from_booking = false
        
        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        // Доступность конпки перехода на главную страницу YaBerry
        DispatchQueue.main.async(execute: {
            self.mainPageIcon.image = UIImage(named: "icon_back_main_button_active")
            self.mainPageLabel.textColor = COLOR_APP_TEXT_MIDDLE
            self.mainPageIcon.clipsToBounds = true
            self.mainPageLabel.clipsToBounds = true
        })
        
        // Загружаем главную страницу
        self.loadToBuyPage()
        
        switch GloVar.shared.realty_current_main_menu {
        case "favorite":
            self.loadFavoritePage()
            break
        case "sell_out":
            self.loadSellOutPage()
            break
        case "profile":
            self.loadProfilePage()
            break
        default:
            break
        }
        
        // Устанавливаем надписи элементов
        self.setCurrentText()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        // GloVar.shared.FOREGROUND_VC = nil
        super.viewWillDisappear(true)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(true)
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
    
    @objc func closeFavoritePageBroadcast(notification: NSNotification) {
        self.closeFavoritePage(last: true)
        self.setActivePage(page: "to_realty")
    }
    
    @objc func closeRentOutPageBroadcast(notification: NSNotification) {
        self.closeRentOutPage(last: true)
        self.setActivePage(page: "to_realty")
    }

    @objc func closeProfilePageBroadcast(notification: NSNotification) {
        self.closeProfilePage(last: true)
        self.setActivePage(page: "to_realty")
    }
    
    @objc func openFavoritePageBroadcast(notification: NSNotification) {
        GloVar.shared.realty_current_main_menu = "favorite"
        self.loadFavoritePage()
    }
    
    @objc func openSellOutPageBroadcast(notification: NSNotification) {
        GloVar.shared.realty_current_main_menu = "sell_out"
        self.loadSellOutPage()
    }

    @objc func openProfilePageBroadcast(notification: NSNotification) {
        GloVar.shared.realty_current_main_menu = "profile"
        self.loadProfilePage()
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
    @IBOutlet weak var mainPageIcon: UIImageView!
    @IBOutlet weak var mainPageLabel: UILabel!
    @IBOutlet weak var mainPageButton: MKButton!
    @IBAction func mainPageButton_Click(_ sender: Any) {
        GloVar.shared.delay(mainPageButton.rippleDuration) {
            if GloVar.shared.estate_back_active {
                self.closeRentOutPage(last: false)
                self.closeFavoritePage(last: false)
                self.closeProfilePage(last: true)
                self.performSegueToReturnBack()
            } else {
                DispatchQueue.main.async(execute: {
                    let profile = ProfileEstate()
                    profile.saveCabinetToken(token: "")
                    
                    self.closeRentOutPage(last: false)
                    self.closeFavoritePage(last: false)
                    self.closeProfilePage(last: true)
                    
                    let nc1 = NotificationCenter.default
                    nc1.post(name: NSNotification.Name(BROADCAST_CLOSE_SECTION_PAGE), object: nil, userInfo: nil)
                    
                    let nc2 = NotificationCenter.default
                    nc2.post(name: NSNotification.Name(BROADCAST_CLOSE_MAIN_PAGE), object: nil, userInfo: nil)
                    
                    let nc3 = NotificationCenter.default
                    nc3.post(name: NSNotification.Name(BROADCAST_OPEN_REALTY_MAIN_PAGE), object: nil, userInfo: nil)
                    self.performSegueToReturnBack()
                   
                })
            }
        }
    }
    
    @IBOutlet weak var toBuyPageIcon: UIImageView!
    @IBOutlet weak var toBuyPageLabel: UILabel!
    @IBOutlet weak var toBuyPageButton: MKButton!
    @IBAction func toBuyPageButton_Click(_ sender: Any) {
        GloVar.shared.delay(toBuyPageButton.rippleDuration) {
            if self.bottom_menu_change_complete == false {
                return
            }
            
            GloVar.shared.estate_current_main_menu = ""
            
            self.setActivePage(page: "to_rent")

            self.closeFavoritePage(last: false)
            self.closeRentOutPage(last: false)
            self.closeProfilePage(last: true)
            
            if GloVar.shared.estate_back_active {
                // Перезапускаем главную страницу
                self.toBuyPageVC!.filterIsToggled = false
                self.toBuyPageVC!.can_refresh = true
                self.toBuyPageVC!.refreshList(clear: true)
            }
        }
    }
    
    @IBOutlet weak var favoritePageIcon: UIImageView!
    @IBOutlet weak var favoritePageLabel: UILabel!
    @IBOutlet weak var favoritePageButton: MKButton!
    @IBAction func favoritePageButton_Click(_ sender: Any) {
        GloVar.shared.delay(favoritePageButton.rippleDuration) {
            GloVar.shared.realty_current_main_menu = "favorite"
            self.loadFavoritePage()
        }
    }
    
    @IBOutlet weak var sellOutPageIcon: UIImageView!
    @IBOutlet weak var sellOutPageLabel: UILabel!
    @IBOutlet weak var sellOutPageButton: MKButton!
    @IBAction func sellOutPageButton_Click(_ sender: Any) {
        GloVar.shared.delay(sellOutPageButton.rippleDuration) {
            GloVar.shared.realty_current_main_menu = "sell_out"
            self.loadSellOutPage()
        }
    }

    @IBOutlet weak var profilePageIcon: UIImageView!
    @IBOutlet weak var profilePageLabel: UILabel!
    @IBOutlet weak var profilePageButton: MKButton!
    @IBAction func profilePageButton_Click(_ sender: Any) {
//        GloVar.shared.delay(profilePageButton.rippleDuration) {
//            GloVar.shared.realty_current_main_menu = "profile"
//            self.loadProfilePage()
//        }
        GloVar.shared.delay(mainPageButton.rippleDuration) {
            if GloVar.shared.estate_back_active {
                self.closeRentOutPage(last: false)
                self.closeFavoritePage(last: false)
                self.closeProfilePage(last: true)
                self.performSegueToReturnBack()
            } else {
                DispatchQueue.main.async(execute: {
                    let profile = ProfileEstate()
                    profile.saveCabinetToken(token: "")
                    
                    self.closeRentOutPage(last: false)
                    self.closeFavoritePage(last: false)
                    self.closeProfilePage(last: true)
                    
                    let nc1 = NotificationCenter.default
                    nc1.post(name: NSNotification.Name(BROADCAST_CLOSE_SECTION_PAGE), object: nil, userInfo: nil)
                    
                    let nc2 = NotificationCenter.default
                    nc2.post(name: NSNotification.Name(BROADCAST_CLOSE_MAIN_PAGE), object: nil, userInfo: nil)
                    
                    let nc3 = NotificationCenter.default
                    nc3.post(name: NSNotification.Name(BROADCAST_OPEN_REALTY_MAIN_PAGE), object: nil, userInfo: nil)
                    self.performSegueToReturnBack()
                   
                })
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
            self.mainPageLabel.text = setEstateLocale(name: "MAIN")
            self.toBuyPageLabel.text = setEstateLocale(name: "BUY")
            self.favoritePageLabel.text = setEstateLocale(name: "FAVORITES")
            self.sellOutPageLabel.text = setEstateLocale(name: "SELL")
            self.profilePageLabel.text = setEstateLocale(name: "PROFILE")
        })
    }
    
    func setActivePage(page: String) {
        DispatchQueue.main.async(execute: {
            self.toBuyPageIcon.image = UIImage(named: "icon_to_rent_button_unactive")
            self.favoritePageIcon.image = UIImage(named: "icon_favorite_button_unactive")
            self.sellOutPageIcon.image = UIImage(named: "icon_rent_out_button_unactive")
            self.profilePageIcon.image = UIImage(named: "icon_profile_button_unactive")

            self.toBuyPageLabel.textColor = COLOR_APP_TEXT_MIDDLE
            self.favoritePageLabel.textColor = COLOR_APP_TEXT_MIDDLE
            self.sellOutPageLabel.textColor = COLOR_APP_TEXT_MIDDLE
            self.profilePageLabel.textColor = COLOR_APP_TEXT_MIDDLE
            
            if page == "to_rent" {
                self.toBuyPageIcon.image = UIImage(named: "icon_to_rent_button_active")
                self.toBuyPageLabel.textColor = COLOR_APP_PURPLE
            }
            
            if page == "favorite" {
                self.favoritePageIcon.image = UIImage(named: "icon_favorite_button_active")
                self.favoritePageLabel.textColor = COLOR_APP_PURPLE
            }
            
            if page == "sell_out" {
                self.sellOutPageIcon.image = UIImage(named: "icon_rent_out_button_active")
                self.sellOutPageLabel.textColor = COLOR_APP_PURPLE
            }

            if page == "profile" {
                self.profilePageIcon.image = UIImage(named: "icon_profile_button_active")
                self.profilePageLabel.textColor = COLOR_APP_PURPLE
            }
            
            self.toBuyPageIcon.clipsToBounds = true
            self.toBuyPageLabel.clipsToBounds = true
            self.favoritePageIcon.clipsToBounds = true
            self.favoritePageLabel.clipsToBounds = true
            self.sellOutPageIcon.clipsToBounds = true
            self.sellOutPageLabel.clipsToBounds = true
            self.profilePageIcon.clipsToBounds = true
            self.profilePageLabel.clipsToBounds = true
        })
    }
    
    func closeFavoritePage(last: Bool) {
        DispatchQueue.main.async(execute: {
            if self.favoritePageVC != nil {
                UIView.transition(
                    with: self.animationContainerView,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.favoritePageVC?.view.removeFromSuperview()
                    },
                    completion: { _ in
                        self.favoritePageVC = nil
                        if last {
                            self.bottom_menu_change_complete = true
                        }
                    }
                )
            } else {
                if last {
                    self.bottom_menu_change_complete = true
                }
            }
        })
    }
    
    func closeRentOutPage(last: Bool) {
        DispatchQueue.main.async(execute: {
            if self.sellOutPageVC != nil {
                UIView.transition(
                    with: self.animationContainerView,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.sellOutPageVC?.view.removeFromSuperview()
                    },
                    completion: { _ in
                        self.sellOutPageVC = nil
                        if last {
                            self.bottom_menu_change_complete = true
                        }
                    }
                )
            } else {
                if last {
                    self.bottom_menu_change_complete = true
                }
            }
        })
    }

    func closeProfilePage(last: Bool) {
        DispatchQueue.main.async(execute: {
            if self.profilePageVC != nil {
                UIView.transition(
                    with: self.animationContainerView,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.profilePageVC?.view.removeFromSuperview()
                    },
                    completion: { _ in
                        self.profilePageVC = nil
                        if last {
                            self.bottom_menu_change_complete = true
                        }
                    }
                )
            } else {
                if last {
                    self.bottom_menu_change_complete = true
                }
            }
        })
    }

    func loadToBuyPage() {
        DispatchQueue.main.async(execute: {
            
            GloVar.shared.main_frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: self.animationContainerView.bounds.height)
            
            if self.toBuyPageVC != nil {
                //self.mainPageVC!.removeFromParent()
                //self.mainPageVC = nil
                
                //let country = CountryEstate() Мурат убрал Аренду
                let country = Country() 
                self.toBuyPageVC!.estate_counry_list = country.getSavedCountryList()
                self.toBuyPageVC!.estate_current_country = country.getCurrentCountry()
                //self.toBuyPageVC!.changeFlag()
                
                if GloVar.shared.estate_back_active == false {
                    // Проверяем на обновление
                    self.toBuyPageVC!.filterIsToggled = false
                    self.toBuyPageVC!.can_refresh = true
                } else {
                    DispatchQueue.main.async(execute: {
                        self.toBuyPageVC!.filterIsToggled = false
                        self.toBuyPageVC!.can_refresh = true
                        self.toBuyPageVC!.refreshList(clear: true)
                    })
                }
                return
            }
            
            
            self.toBuyPageVC = self.storyboard?.instantiateViewController(withIdentifier: "RealtyToBuyPageVC") as? RealtyToBuyPageViewController
            self.toBuyPageVC!.view.alpha = 0
            self.toBuyPageVC!.view.frame = GloVar.shared.main_frame!

            // Показываем окно
            UIView.transition(
                with: self.animationContainerView,
                duration: DURATION_TRANSFER,
                options: [.curveEaseIn],
                animations: {
                    self.animationContainerView.addSubview(self.toBuyPageVC!.view)
                    self.toBuyPageVC!.view.alpha = 1
                },
                completion: { _ in
                    if GloVar.shared.realty_current_main_menu == "" {
                        self.setActivePage(page: "to_rent")
                        self.bottom_menu_change_complete = false
                    }
                }
            )
        })
    }
    
    func loadFavoritePage() {
        DispatchQueue.main.async(execute: {
            if self.favoritePageVC == nil {
                self.favoritePageVC = self.storyboard?.instantiateViewController(withIdentifier: "RealtyFavoritePageVC") as? RealtyFavoritePageViewController
                self.favoritePageVC!.view.alpha = 0
                self.favoritePageVC!.view.frame = GloVar.shared.main_frame!

                // Показываем окно
                UIView.transition(
                    with: self.animationContainerView,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.animationContainerView.addSubview(self.favoritePageVC!.view)
                        self.favoritePageVC!.view.alpha = 1
                    },
                    completion: { _ in
                        self.setActivePage(page: "favorite")

                        self.closeRentOutPage(last: false)
                        self.closeProfilePage(last: true)
                    }
                )
            }
        })
    }
    
    func loadSellOutPage() {
        DispatchQueue.main.async(execute: {
            if self.sellOutPageVC == nil {
                self.sellOutPageVC = self.storyboard?.instantiateViewController(withIdentifier: "RealtySellOutPageVC") as? RealtySellOutPageViewController
                self.sellOutPageVC!.view.alpha = 0
                self.sellOutPageVC!.view.frame = GloVar.shared.main_frame!

                // Показываем окно
                UIView.transition(
                    with: self.animationContainerView,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.animationContainerView.addSubview(self.sellOutPageVC!.view)
                        self.sellOutPageVC!.view.alpha = 1
                    },
                    completion: { _ in
                        self.setActivePage(page: "sell_out")

                        self.closeFavoritePage(last: false)
                        self.closeProfilePage(last: true)
                    }
                )
            }
        })
    }

    func loadProfilePage() {
        DispatchQueue.main.async(execute: {
            if self.profilePageVC == nil {
                self.profilePageVC = self.storyboard?.instantiateViewController(withIdentifier: "EstateProfilePageVC") as? EstateProfilePageViewController
                self.profilePageVC!.view.alpha = 0
                self.profilePageVC!.view.frame = GloVar.shared.main_frame!

                // Показываем окно
                UIView.transition(
                    with: self.animationContainerView,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.animationContainerView.addSubview(self.profilePageVC!.view)
                        self.profilePageVC!.view.alpha = 1
                    },
                    completion: { _ in
                        self.setActivePage(page: "profile")

                        self.closeFavoritePage(last: false)
                        self.closeRentOutPage(last: true)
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

