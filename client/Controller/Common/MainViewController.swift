//
//  MainViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 02.05.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class MainViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "MainVC"
    
    var IS_SHOWN = false
    
    var foregroundPage: UIViewController?
    
    var mainPageVC: MainPageViewController?
    var sectionPageVC: SectionPageViewController?
    var basketPageVC: UIViewController?
    var favoritePageVC: UIViewController?
    var profilePageVC: UIViewController?
    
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
        
        GloVar.shared.go_to_main_from_basket = false
        
        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        // Загружаем главную страницу
        self.loadMainPage()
        
        switch GloVar.shared.current_main_menu {
        case "section":
            self.loadSectionPage()
            break
        case "basket":
            self.loadBasketPage()
            break
        case "favorite":
            self.loadFavoritePage()
            break
        case "profile":
            self.loadProfilePage()
            break
        default:
            break
        }
        DispatchQueue.main.async(execute: {
            // Устанавливаем надписи элементов
            self.setCurrentText()
        })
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
        
        // *******************************

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.closeMainPageBroadcast(notification:)),
            name: Notification.Name(rawValue: BROADCAST_CLOSE_MAIN_PAGE),
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.closeSectionPageBroadcast(notification:)),
            name: Notification.Name(rawValue: BROADCAST_CLOSE_SECTION_PAGE),
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.closeBasketPageBroadcast(notification:)),
            name: Notification.Name(rawValue: BROADCAST_CLOSE_BASKET_PAGE),
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.closeFavoritePageBroadcast(notification:)),
            name: Notification.Name(rawValue: BROADCAST_CLOSE_FAVORITE_PAGE),
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.closeProfilePageBroadcast(notification:)),
            name: Notification.Name(rawValue: BROADCAST_CLOSE_PROFILE_PAGE),
            object: nil
        )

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
    
    @objc func closeMainPageBroadcast(notification: NSNotification) {
        if self.sectionPageVC != nil {
            self.sectionPageVC?.view.removeFromSuperview()
        }
    }

    @objc func closeSectionPageBroadcast(notification: NSNotification) {
        self.closeSectionPage(last: true)
        self.setActivePage(page: "main")
    }
    
    @objc func closeBasketPageBroadcast(notification: NSNotification) {
        self.closeBasketPage(last: true)
        self.setActivePage(page: "main")
    }
    
    @objc func closeFavoritePageBroadcast(notification: NSNotification) {
        self.closeFavoritePage(last: true)
        self.setActivePage(page: "main")
    }
    
    @objc func closeProfilePageBroadcast(notification: NSNotification) {
        self.closeProfilePage(last: true)
        self.setActivePage(page: "main")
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
            if self.bottom_menu_change_complete == false {
                return
            }
            
            GloVar.shared.current_main_menu = ""
            
            self.setActivePage(page: "main")

            self.closeSectionPage(last: false)
            self.closeBasketPage(last: false)
            self.closeFavoritePage(last: false)
            self.closeProfilePage(last: true)
            
            self.mainPageVC!.refresh_control.beginRefreshing()
            
            // Проверяем на обновление
            self.mainPageVC!.checkAppVersion()
            // Перезапускаем главную страницу
            //self.mainPageVC!.refreshPage()
        }
    }
    
    @IBOutlet weak var sectionPageIcon: UIImageView!
    @IBOutlet weak var sectionPageLabel: UILabel!
    @IBOutlet weak var catalogPageButton: MKButton!
    @IBAction func catalogPageButton_Click(_ sender: Any) {
        GloVar.shared.delay(catalogPageButton.rippleDuration) {
            GloVar.shared.current_main_menu = "section"
            self.loadSectionPage()
        }
    }
    
    @IBOutlet weak var basketPageIcon: UIImageView!
    @IBOutlet weak var basketPageLabel: UILabel!
    @IBOutlet weak var basketPageButton: MKButton!
    @IBAction func basketPageButton_Click(_ sender: Any) {
        GloVar.shared.delay(basketPageButton.rippleDuration) {
           GloVar.shared.current_main_menu = "basket"
           self.loadBasketPage()
        }
    }
    
    @IBOutlet weak var favoritePageIcon: UIImageView!
    @IBOutlet weak var favoritePageLabel: UILabel!
    @IBOutlet weak var favoritePageButton: MKButton!
    @IBAction func favoritePageButton_Click(_ sender: Any) {
        GloVar.shared.delay(favoritePageButton.rippleDuration) {
            GloVar.shared.current_main_menu = "favorite"
            self.loadFavoritePage()
        }
    }
    
    @IBOutlet weak var profilePageIcon: UIImageView!
    @IBOutlet weak var profilePageLabel: UILabel!
    @IBOutlet weak var profilePageButton: MKButton!
    @IBAction func profilePageButton_Click(_ sender: Any) {
        GloVar.shared.delay(profilePageButton.rippleDuration) {
            GloVar.shared.current_main_menu = "profile"
            self.loadProfilePage()
        }
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        self.mainPageLabel.text = setLocale(name: "MAIN")
        self.sectionPageLabel.text = setLocale(name: "CATALOG")
        self.basketPageLabel.text = setLocale(name: "BASKET")
        self.favoritePageLabel.text = setLocale(name: "FAVORITES")
        self.profilePageLabel.text = setLocale(name: "PROFILE")
    }
    
    func setActivePage(page: String) {
        DispatchQueue.main.async(execute: {
            self.mainPageIcon.image = UIImage(named: "icon_home_button_unactive")
            self.sectionPageIcon.image = UIImage(named: "icon_catalog_button_unactive")
            self.basketPageIcon.image = UIImage(named: "icon_basket_button_unactive")
            self.favoritePageIcon.image = UIImage(named: "icon_favorite_button_unactive")
            self.profilePageIcon.image = UIImage(named: "icon_profile_button_unactive")

            self.mainPageLabel.textColor = COLOR_APP_TEXT_MIDDLE
            self.sectionPageLabel.textColor = COLOR_APP_TEXT_MIDDLE
            self.basketPageLabel.textColor = COLOR_APP_TEXT_MIDDLE
            self.favoritePageLabel.textColor = COLOR_APP_TEXT_MIDDLE
            self.profilePageLabel.textColor = COLOR_APP_TEXT_MIDDLE
            
            if page == "main" {
                self.mainPageIcon.image = UIImage(named: "icon_home_button_active")
                self.mainPageLabel.textColor = COLOR_APP_PURPLE
            }
            
            if page == "section" {
                self.sectionPageIcon.image = UIImage(named: "icon_catalog_button_active")
                self.sectionPageLabel.textColor = COLOR_APP_PURPLE
            }
            
            if page == "basket" {
                self.basketPageIcon.image = UIImage(named: "icon_basket_button_active")
                self.basketPageLabel.textColor = COLOR_APP_PURPLE
            }
            
            if page == "favorite" {
                self.favoritePageIcon.image = UIImage(named: "icon_favorite_button_active")
                self.favoritePageLabel.textColor = COLOR_APP_PURPLE
            }
            
            if page == "profile" {
                self.profilePageIcon.image = UIImage(named: "icon_profile_button_active")
                self.profilePageLabel.textColor = COLOR_APP_PURPLE
            }
            
            self.mainPageIcon.clipsToBounds = true
            self.mainPageLabel.clipsToBounds = true
            self.sectionPageIcon.clipsToBounds = true
            self.sectionPageLabel.clipsToBounds = true
            self.basketPageIcon.clipsToBounds = true
            self.basketPageLabel.clipsToBounds = true
            self.favoritePageIcon.clipsToBounds = true
            self.favoritePageLabel.clipsToBounds = true
            self.profilePageIcon.clipsToBounds = true
            self.profilePageLabel.clipsToBounds = true
        })
    }
    
    func closeSectionPage(last: Bool) {
        DispatchQueue.main.async(execute: {
            if self.sectionPageVC != nil {
                UIView.transition(
                    with: self.animationContainerView,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.sectionPageVC?.view.removeFromSuperview()
                    },
                    completion: { _ in
                        self.sectionPageVC = nil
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
    
    func closeBasketPage(last: Bool) {
        DispatchQueue.main.async(execute: {
            if self.basketPageVC != nil {
                UIView.transition(
                    with: self.animationContainerView,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.basketPageVC?.view.removeFromSuperview()
                    },
                    completion: { _ in
                        self.basketPageVC = nil
                        if last {
                            self.bottom_menu_change_complete = true
                        }
                    }
                )
            }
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

    func loadMainPage() {
        DispatchQueue.main.async(execute: {
            
            if self.mainPageVC != nil {
                //self.mainPageVC!.removeFromParent()
                //self.mainPageVC = nil
                self.mainPageVC?.refreshPage()
                return
            }
            
            GloVar.shared.main_frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: self.animationContainerView.bounds.height)
            
            self.mainPageVC = self.storyboard?.instantiateViewController(withIdentifier: "MainPageVC") as? MainPageViewController
            self.mainPageVC!.view.alpha = 0
            self.mainPageVC!.view.frame = GloVar.shared.main_frame!

            // Показываем окно
            UIView.transition(
                with: self.animationContainerView,
                duration: DURATION_TRANSFER,
                options: [.curveEaseIn],
                animations: {
                    self.animationContainerView.addSubview(self.mainPageVC!.view)
                    self.mainPageVC!.view.alpha = 1
                },
                completion: { _ in
                    if GloVar.shared.current_main_menu == "" {
                        self.setActivePage(page: "main")
                        self.bottom_menu_change_complete = false
                    }
                }
            )
        })
    }
    
    func loadSectionPage() {
        DispatchQueue.main.async(execute: {
            if self.sectionPageVC == nil {
                self.sectionPageVC = self.storyboard?.instantiateViewController(withIdentifier: "SectionPageVC") as? SectionPageViewController
                self.sectionPageVC!.view.alpha = 0
                self.sectionPageVC!.view.frame = GloVar.shared.main_frame!

                // Показываем окно
                UIView.transition(
                    with: self.animationContainerView,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.animationContainerView.addSubview(self.sectionPageVC!.view)
                        self.sectionPageVC!.view.alpha = 1
                        
                        self.setActivePage(page: "section")
                        
                        self.closeBasketPage(last: false)
                        self.closeFavoritePage(last: false)
                        self.closeProfilePage(last: true)
                    },
                    completion: { _ in
                        
                    }
                )
            }
        })
    }
    
    func loadBasketPage() {
        DispatchQueue.main.async(execute: {
            if self.basketPageVC == nil {
                self.basketPageVC = self.storyboard?.instantiateViewController(withIdentifier: "BasketPageVC") as? BasketPageViewController
                self.basketPageVC!.view.alpha = 0
                self.basketPageVC!.view.frame = GloVar.shared.main_frame!

                // Показываем окно
                UIView.transition(
                    with: self.animationContainerView,
                    duration: DURATION_TRANSFER,
                    options: [.curveEaseIn],
                    animations: {
                        self.animationContainerView.addSubview(self.basketPageVC!.view)
                        self.basketPageVC!.view.alpha = 1
                    },
                    completion: { _ in
                        self.setActivePage(page: "basket")
                        
                        self.closeSectionPage(last: false)
                        self.closeFavoritePage(last: false)
                        self.closeProfilePage(last: true)
                    }
                )
            }
        })
    }
    
    func loadFavoritePage() {
        DispatchQueue.main.async(execute: {
            if self.favoritePageVC == nil {
                self.favoritePageVC = self.storyboard?.instantiateViewController(withIdentifier: "FavoritePageVC") as? FavoritePageViewController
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

                        self.closeSectionPage(last: false)
                        self.closeBasketPage(last: false)
                        self.closeProfilePage(last: true)
                    }
                )
            }
        })
    }
    
    func loadProfilePage() {
        DispatchQueue.main.async(execute: {
            if self.profilePageVC == nil {
                self.profilePageVC = self.storyboard?.instantiateViewController(withIdentifier: "ProfilePageVC") as? ProfilePageViewController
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

                        self.closeSectionPage(last: false)
                        self.closeBasketPage(last: false)
                        self.closeFavoritePage(last: true)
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
