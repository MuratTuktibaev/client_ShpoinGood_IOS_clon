//
//  CatalogPageViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 02.07.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class SectionTwoItemCell: UITableViewCell, UIViewControllerTransitioningDelegate {
    @IBOutlet weak var back_1: UIView!
    @IBOutlet weak var image_1: UIImageView!
    @IBOutlet weak var title_1: UILabel!
    @IBOutlet weak var desc_1: UILabel!
    @IBOutlet weak var button_1: MKButton!
    @IBAction func button_1_Click(_ sender: Any) {
        GloVar.shared.delay(button_1.rippleDuration) {
            // Аренда недвижимости - Если нажатый раздел
            if self.field_1!["key"] as! String == "rent" {
                
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "EstateMainVC") as! EstateMainViewController
                    vc.modalPresentationStyle = .overFullScreen
//                        vc.parentVC = self.vc?.parentVC
                    vc.transitioningDelegate = self
                    self.vc?.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
                
                return
            }
            
            // Аренда недвижимости - Если нажатый раздел
            if self.field_1!["key"] as! String == "estate" {
                
//                if self.field_1!["has_estate"] as! Bool {
                    DispatchQueue.main.async(execute: {
                        let vc = RealtyMainPageViewController(nibName: "RealtyMainPageViewController", bundle: nil)
                        vc.modalPresentationStyle = .overFullScreen
//                        vc.parentVC = self.vc?.parentVC
                        vc.transitioningDelegate = self
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
//                }
                /*
                 else {
                    DispatchQueue.main.async(execute: {
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "ExtraCountryListVC") as! ExtraCountryListViewController
                        vc.mode_type = "estate"
                        vc.from_activity = self.vc!.ACTIVITY_NAME
                        let country = Country()
                        vc.OLD_COUNTRY = country.getCurrentCountry()
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                }
                */
                return
            }
            
            if self.field_1!["key"] as! String == "velosharing" {
                
//                if self.field!["has_estate"] as! Bool {
                    DispatchQueue.main.async(execute: {
                        let vc = MainVelosharingVC()
                        let navVC = UINavigationController(rootViewController: vc)
                        navVC.modalPresentationStyle = .overFullScreen
                        self.vc!.present(
                            navVC,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                
                return
            }

            if self.field_1!["tags_count"] as! Int == 0 {
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointListFilterVC") as! PointListFilterViewController
                    vc.modalPresentationStyle = .overFullScreen
                    vc.current_section = self.field_1
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
            } else {
                if self.field_1!["tags_type"] as! String == "with_points" {
                    DispatchQueue.main.async(execute: {
                        // Поиск тега
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "SectionTagsWithPointsVC") as! SectionTagsWithPointsViewController
                        vc.modalPresentationStyle = .overFullScreen
                        vc.current_section = self.field_1
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                } else {
                    DispatchQueue.main.async(execute: {
                        // Поиск тега
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "SectionTagVC") as! SectionTagViewController
                        vc.modalPresentationStyle = .overFullScreen
                        vc.current_section = self.field_1
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                }
            }
        }
    }
    func refreshField_1(field: [String: Any], index: Int, vc: SectionPageViewController) {
        
        self.field_1 = field
        self.index_1 = index
        self.vc = vc
        
        self.image_1.downloaded(
            from: self.field_1!["image"] as! String,
            contentMode: .scaleAspectFill,
            no_photo: "no_photo_offer.png"
        )
        DispatchQueue.main.async(execute: {
            self.image_1.layer.cornerRadius = 12
            self.image_1.layer.masksToBounds = true
            
            self.title_1.text = self.field_1!["name"] as? String
            self.desc_1.text = self.field_1!["description"] as? String
            
            self.back_2.isHidden = true
        })
    }
    var field_1: [String: Any]?
    var index_1: Int = -1
    
    @IBOutlet weak var back_2: UIView!
    @IBOutlet weak var image_2: UIImageView!
    @IBOutlet weak var title_2: UILabel!
    @IBOutlet weak var desc_2: UILabel!
    @IBOutlet weak var button_2: MKButton!
    @IBAction func button_2_Click(_ sender: Any) {
        GloVar.shared.delay(button_2.rippleDuration) {
            // Аренда недвижимости - Если нажатый раздел
            if self.field_2!["key"] as! String == "estate" {
                
                if self.field_2!["has_estate"] as! Bool {
                    DispatchQueue.main.async(execute: {
                        let vc = RealtyMainPageViewController(nibName: "RealtyMainPageViewController", bundle: nil)
                        vc.parentVC = nil
                        vc.modalPresentationStyle = .overFullScreen
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                } else {
                    DispatchQueue.main.async(execute: {
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "ExtraCountryListVC") as! ExtraCountryListViewController
                        vc.mode_type = "estate"
                        vc.modalPresentationStyle = .overFullScreen
                        vc.from_activity = self.vc!.ACTIVITY_NAME
                        let country = Country()
                        vc.OLD_COUNTRY = country.getCurrentCountry()
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                }
                
                return
            }
            
            
            if self.field_2!["key"] as! String == "velosharing" {
                
//                if self.field!["has_estate"] as! Bool {
                    DispatchQueue.main.async(execute: {
                        let vc = MainVelosharingVC()
                        let navVC = UINavigationController(rootViewController: vc)
                        navVC.modalPresentationStyle = .overFullScreen
                        self.vc!.present(
                            navVC,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                
                return
            }


            if self.field_2!["tags_count"] as! Int == 0 {
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointListFilterVC") as! PointListFilterViewController
                    vc.modalPresentationStyle = .overFullScreen
                    vc.current_section = self.field_2
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                })
            } else {
                if self.field_2!["tags_type"] as! String == "with_points" {
                    DispatchQueue.main.async(execute: {
                        // Поиск тега
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "SectionTagsWithPointsVC") as! SectionTagsWithPointsViewController
                        vc.modalPresentationStyle = .overFullScreen
                        vc.current_section = self.field_2
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                } else {
                    DispatchQueue.main.async(execute: {
                        // Поиск тега
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "SectionTagVC") as! SectionTagViewController
                        vc.modalPresentationStyle = .overFullScreen
                        vc.current_section = self.field_2
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                }
            }
        }
    }
    func refreshField_2(field: [String: Any], index: Int) {
        
        self.field_2 = field
        self.index_2 = index
        
        self.image_2.downloaded(
            from: self.field_2!["image"] as! String,
            contentMode: .scaleAspectFill,
            no_photo: "no_photo_offer.png"
        )
        DispatchQueue.main.async(execute: {
            self.image_2.layer.cornerRadius = 12
            self.image_2.layer.masksToBounds = true
            
            self.title_2.text = self.field_2!["name"] as? String
            self.desc_2.text = self.field_2!["description"] as? String
            
            self.back_2.isHidden = false
        })
    }
    var field_2: [String: Any]?
    var index_2: Int = -1

    weak var vc: SectionPageViewController?
}

class SectionPageViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "SectionPageVC"
    
    var IS_SHOWN = false
    
    @IBOutlet weak var searchLabel: UILabel!
    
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
        DispatchQueue.main.async(execute: {
            self.setCurrentText()
        })
        
        // Обновление списка
        if #available(iOS 10.0, *) {
            self.table_view.refreshControl = self.refresh_control
        } else {
            self.table_view.addSubview(self.refresh_control)
        }
        self.refresh_control.tintColor = COLOR_APP_PURPLE
        self.refresh_control.addTarget(self, action: #selector(refreshTable), for: .valueChanged)
        
        self.refreshPage()
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
        if GloVar.shared.go_to_main_from_basket {
            let nc = NotificationCenter.default
            nc.post(name: NSNotification.Name(BROADCAST_CLOSE_SECTION_PAGE), object: nil, userInfo: nil)
            GloVar.shared.go_to_main_from_basket = false
            return
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        self.view.frame = GloVar.shared.main_frame!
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
    @IBOutlet weak var searchTagsButton: MKButton!
    @IBAction func searchTagsButton_Click(_ sender: Any) {
        GloVar.shared.delay(searchTagsButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                // Поиск тега
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "SearchHintVC") as! SearchHintViewController
                vc.parentVC = self
                self.present(
                    vc,
                    animated: true,
                    completion: {
                        ProgressHUD.dismiss()
                    }
                )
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
        self.searchLabel.text = setLocale(name: "WHAT_YOU_LOOKING_FOR")
    }

    func refreshPage() {
        let section = Section()
        
        let country = Country()
        self.current_country = country.getCurrentCountry()
        
        let geo = Geo()
        let current_default_delivery_address = geo.getDefaultDeliveryAddress()
        var params = [String: Any]()
        if let cityId = current_default_delivery_address["city_id"] {
            params["city_id"] = cityId
        }
        
        section.getSectionListMobileFromServer(
            activity: self,
            params: params,
            success: { section_data in
                self.LIST = section_data
                if let has_velosharing = self.current_country["has_velosharing"] as? Bool, !has_velosharing {
                    if let index = self.LIST.firstIndex(where: { $0["key"] as! String == "velosharing"}) {
                        self.LIST.remove(at: index)
                    }
                }
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                    self.refresh_control.endRefreshing()
                })
            },
            error: { error in
                self.LIST = Array<[String: Any]>()
                DispatchQueue.main.async(execute: {
                    self.showErrorAlert(error: error)
                    self.table_view.reloadData()
                    self.refresh_control.endRefreshing()
                })
            }
        )
    }
    
    @IBOutlet weak var table_view: UITableView!
    var LIST = Array<[String: Any]>()
    var current_country = [String: Any]()
    let refresh_control = UIRefreshControl()

    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        let div = self.LIST.count % 2 > 0 ? 1 : 0
        let mod = Int(self.LIST.count / 2)
        
        return mod + div
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = self.table_view.dequeueReusableCell(
            withIdentifier: "section_two_cell",
            for: indexPath
        ) as! SectionTwoItemCell
        
        let index_1 = indexPath.row * 2
        var index_2 = indexPath.row * 2 + 1
        if index_2 >= self.LIST.count {
            index_2 = -1
        }
        
        cell.refreshField_1(
            field: self.LIST[index_1], index: index_1, vc: self)
        
        if index_2 > -1 {
            cell.refreshField_2(field: self.LIST[index_2], index: index_2)
        }
        
        cell.selectionStyle = .none
        return cell

    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

    }
    
    @objc private func refreshTable(_ sender: Any) {
        self.refreshPage()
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

