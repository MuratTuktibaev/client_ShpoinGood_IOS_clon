//
//  LaunchViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 21.06.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class LaunchViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    var splashVC: SplashViewController?
    var welcomeVC: WelcomeMapVC?
    var mainVC: MainViewController?
    var estateMainVC: EstateMainViewController?
    var estateMainPageVC: RealtyMainPageViewController?

    var IS_SHOWN = false
    var animationContainerView: UIView!

    // ******************************************
    // СОБЫТИЯ ФОРМЫ (НАЧАЛО)
    // ******************************************
    // Устанавливаем светлый текст в статус баре
    override func viewDidLoad() {
        super.viewDidLoad()
        
        //GloVar.shared.launchVC = self
    
        // Скрываем клавиатуру при нажатии на любое место
        self.hideKeyboardWhenTappedAround()
        
        // Устанавливаем контейнер анимации
        self.animationContainerView = UIView(frame: view.bounds)
        self.animationContainerView.frame = view.bounds
        view.addSubview(self.animationContainerView)
        
        // Проверка наличия папку caches (для карты ios 15)
        let path = NSSearchPathForDirectoriesInDomains(.cachesDirectory, .userDomainMask, true)[0] as String
        var isDir: ObjCBool = true
        if !FileManager.default.fileExists(atPath: path, isDirectory: &isDir) {
            do {
            try FileManager.default.createDirectory(at: URL(string: path)!, withIntermediateDirectories: true)
            } catch let error as NSError{
                print(error.localizedDescription)
            }
        }
        
        self.registerBroadcast()
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
        /*
        if self.mainVC != nil {
            //self.openMainPage()
            return
        }
        */
        
        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        let is_authorized_notification = permissionNotificationIsAuthorized()
        if (!is_authorized_notification) {
            requestPermissionNotification(activity: self)
        }
        
        // Показываем загрузочное окно
        self.splashVC = self.storyboard?.instantiateViewController(withIdentifier: "SplashVC") as? SplashViewController
        self.splashVC!.view.alpha = 0
        self.splashVC!.parentVC = self
        UIView.transition(
            with: self.animationContainerView,
            duration: DURATION_TRANSFER,
            options: [.curveEaseIn],
            animations: {
                DispatchQueue.main.async(execute: {
                    self.animationContainerView.addSubview(self.splashVC!.view)
                    self.splashVC!.view.alpha = 1
                })
            },
            completion: { _ in
                
            }
        )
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
            selector: #selector(self.openMainPageBroadcast(notification:)),
            name: Notification.Name(rawValue: BROADCAST_OPEN_MAIN_PAGE),
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.openWelcomePageBroadcast(notification:)),
            name: Notification.Name(rawValue: BROADCAST_OPEN_WELCOME_PAGE),
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.openRealtyMainPageBroadcast(notification:)),
            name: Notification.Name(rawValue: BROADCAST_OPEN_REALTY_MAIN),
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.openEstateMainPageBroadcast(notification:)),
            name: Notification.Name(rawValue: BROADCAST_OPEN_ESTATE_MAIN_PAGE),
            object: nil
        )
    }
    
    @objc func openMainPageBroadcast(notification: NSNotification) {
        self.openMainPage()
    }
    
    @objc func openWelcomePageBroadcast(notification: NSNotification) {
        self.openWelcomePage()
    }
    
    @objc func openRealtyMainPageBroadcast(notification: NSNotification) {
//        estateMainPageVC?.parentVC = nil
//        self.openRealtyMainPage()
    }
    
    @objc func openEstateMainPageBroadcast(notification: NSNotification) {
//        self.openEstateMainPage()
    }
    // ******************************************
    // КНОПКИ (НАЧАЛО)
    // ******************************************
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func openWelcomePage() {
        DispatchQueue.main.async(execute: {
            /*
            if self.welcomeVC != nil {
                self.welcomeVC!.removeFromParent()
                self.welcomeVC!.view.layoutIfNeeded()
                self.welcomeVC = nil
            }
            */
            
            var is_nil = false
            if self.welcomeVC == nil {
                self.welcomeVC = WelcomeMapVC()
                is_nil = true
            }
            //self.welcomeVC!.parentVC = self
            let country = Country()
            self.welcomeVC?.OLD_COUNTRY = country.getCurrentCountry()
            self.welcomeVC!.view.alpha = 0

            // Показываем окно приветствия
            UIView.transition(
                with: self.animationContainerView,
                duration: DURATION_TRANSFER,
                options: [.curveEaseIn],
                animations: {
                    DispatchQueue.main.async(execute: {
                        if self.splashVC != nil {
                            self.splashVC!.view.alpha = 0
                        }
                        
                        if self.estateMainPageVC != nil {
                            self.estateMainPageVC!.view.alpha = 0
                        }
                        
                        if is_nil {
                            self.animationContainerView.addSubview(self.welcomeVC!.view)
                        }
                        
                        self.welcomeVC!.view.alpha = 1
                        self.welcomeVC!.view.isHidden = false
                    })
                },
                completion: { _ in
                    DispatchQueue.main.async(execute: {
                        if self.splashVC != nil {
                            //self.splashVC!.removeFromParent()
                            //self.splashVC!.view.layoutIfNeeded()
                            //self.splashVC = nil
                            self.splashVC!.view.isHidden = true
                        }
                        
                        if self.estateMainPageVC != nil {
                            //self.estateMainVC!.removeFromParent()
                            //self.estateMainVC!.view.layoutIfNeeded()
                            //self.estateMainVC = nil
                            self.estateMainPageVC!.view.isHidden = true
                        }

                    })
                }
            )
        })
    }

    func openMainPage() {
        DispatchQueue.main.async(execute: {
            /*
            if self.mainVC != nil {
                self.mainVC!.removeFromParent()
                self.mainVC!.view.layoutIfNeeded()
                self.mainVC = nil
                return
            }
            */
            
            
            var is_nil = false
            if self.mainVC == nil {
                self.mainVC = self.storyboard?.instantiateViewController(withIdentifier: "MainVC") as? MainViewController
                is_nil = true
            }
            self.mainVC!.view.alpha = 0
            
            if let mainVC = self.mainVC {
                mainVC.modalPresentationStyle = .fullScreen
//                if let welcomeVC = self.welcomeVC {
//                    mainVC.loadMainPage()
//                    welcomeVC.present(mainVC, animated: true)
//                }
//                else {
                    
                    UIView.transition(
                                    with: self.animationContainerView,
                                    duration: DURATION_TRANSFER,
                                    options: [.curveEaseIn],
                                    animations: {
//                                        if self.welcomeVC != nil {
//                                            self.welcomeVC!.view.alpha = 0
//                                        }
                    
                                        if is_nil {
                                            self.animationContainerView.addSubview(self.mainVC!.view)
                                        }
                                        self.mainVC!.view.alpha = 1
                                        self.mainVC!.view.isHidden = false
                                    },
                                    completion: { _ in
                                        if self.welcomeVC != nil {
                                            //self.welcomeVC!.removeFromParent()
                                            //self.welcomeVC!.view.layoutIfNeeded()
                                            //self.welcomeVC = nil
                                            self.welcomeVC!.view.isHidden = true
                                        }
                    
                                        self.mainVC!.loadMainPage()
                                    }
                                )
//                }
                
            }

            // Показываем главное окно
//            UIView.transition(
//                with: self.animationContainerView,
//                duration: DURATION_TRANSFER,
//                options: [.curveEaseIn],
//                animations: {
//                    if self.welcomeVC != nil {
//                        self.welcomeVC!.view.alpha = 0
//                    }
//                    
//                    if is_nil {
//                        self.animationContainerView.addSubview(self.mainVC!.view)
//                    }
//                    self.mainVC!.view.alpha = 1
//                    self.mainVC!.view.isHidden = false
//                },
//                completion: { _ in
//                    if self.welcomeVC != nil {
//                        //self.welcomeVC!.removeFromParent()
//                        //self.welcomeVC!.view.layoutIfNeeded()
//                        //self.welcomeVC = nil
//                        self.welcomeVC!.view.isHidden = true
//                    }
//                    
//                    self.mainVC!.loadMainPage()
//                }
//            )
        })
    }

    func openEstateMainPage() {
        DispatchQueue.main.async(execute: {
            /*
            if self.estateMainVC != nil {
                self.estateMainVC!.removeFromParent()
                self.estateMainVC!.view.layoutIfNeeded()
                self.estateMainVC = nil
                return
            }
            */
            
            var is_nil = false
            if self.estateMainVC == nil {
                self.estateMainVC = self.storyboard?.instantiateViewController(withIdentifier: "EstateMainVC") as? EstateMainViewController
                is_nil = true
            }
            self.estateMainVC!.view.alpha = 0
            
            // Показываем главное окно
            UIView.transition(
                with: self.animationContainerView,
                duration: DURATION_TRANSFER,
                options: [.curveEaseIn],
                animations: {
                    if self.welcomeVC != nil {
                        self.welcomeVC!.view.alpha = 0
                    }
                    
                    if self.mainVC != nil {
                        self.mainVC!.view.alpha = 0
                    }
                    
                    if self.estateMainPageVC != nil {
                        self.estateMainPageVC!.view.alpha = 0
                    }
                    
                    if is_nil {
                        self.animationContainerView.addSubview(self.estateMainVC!.view)
                    } else {
//                        self.present(
//                            self.estateMainVC!,
//                            animated: true,
//                            completion: {
//                                ProgressHUD.dismiss()
//                            }
//                        )
                    }
                    self.estateMainVC!.view.alpha = 1
                    self.estateMainVC!.view.isHidden = false
                },
                completion: { _ in
                    if self.welcomeVC != nil {
                        //self.welcomeVC!.removeFromParent()
                        //self.welcomeVC!.parentVC = nil
                        //self.welcomeVC!.view.layoutIfNeeded()
                        //self.welcomeVC = nil
                        self.welcomeVC!.view.isHidden = true
                    }
                    
                    if self.mainVC != nil {
                        //self.mainVC!.removeFromParent()
                        //self.mainVC!.view.layoutIfNeeded()
                        //self.mainVC = nil
                        self.mainVC!.view.isHidden = true
                    }
                    
                    if self.estateMainPageVC != nil {
                        self.estateMainPageVC!.view.isHidden = true
                    }

                }
            )
        })
    }
    
    func openRealtyMainPage() {
        DispatchQueue.main.async(execute: {
            /*
            if self.estateMainPageVC != nil {
                self.estateMainPageVC!.removeFromParent()
                self.estateMainPageVC!.view.layoutIfNeeded()
                self.estateMainPageVC = nil
                return
            }
            */
            
            var is_nil = false
            if self.estateMainPageVC == nil {
                self.estateMainPageVC = RealtyMainPageViewController(nibName: "RealtyMainPageViewController", bundle: nil)
                self.estateMainPageVC?.parentVC = self
                is_nil = true
            }
            self.estateMainPageVC?.view.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: self.view.bounds.height)
            self.estateMainPageVC!.view.alpha = 0
            self.estateMainPageVC!.fromMainYaberry = true
            // Показываем главное окно
            UIView.transition(
                with: self.animationContainerView,
                duration: DURATION_TRANSFER,
                options: [.curveEaseIn],
                animations: {
                    if self.welcomeVC != nil {
                        self.welcomeVC!.view.alpha = 0
                    }
                    
                    if self.mainVC != nil {
                        self.mainVC!.view.alpha = 0
                    }
                    
                    if self.estateMainVC != nil {
                        self.estateMainVC!.view.alpha = 0
                    }
                    
                    if is_nil {
                        self.animationContainerView.addSubview(self.estateMainPageVC!.view)
                    }
                    self.estateMainPageVC!.view.alpha = 1
                    self.estateMainPageVC!.view.isHidden = false
                },
                completion: { _ in
                    if self.welcomeVC != nil {
                        //self.welcomeVC!.removeFromParent()
                        //self.welcomeVC!.parentVC = nil
                        //self.welcomeVC!.view.layoutIfNeeded()
                        //self.welcomeVC = nil
                        self.welcomeVC!.view.isHidden = true
                    }
                    
                    if self.mainVC != nil {
                        //self.mainVC!.removeFromParent()
                        //self.mainVC!.view.layoutIfNeeded()
                        //self.mainVC = nil
                        self.mainVC!.view.isHidden = true
                    }
                    
                    if self.estateMainVC != nil {
                        //self.mainVC!.removeFromParent()
                        //self.mainVC!.view.layoutIfNeeded()
                        //self.mainVC = nil
                        self.estateMainVC!.view.isHidden = true
                    }
                    
                    self.estateMainPageVC!.loadMain()
                }
            )
        })
    }
    
    // ******************************************
    // СПИСОК (КОНЕЦ)
    // ******************************************
}
