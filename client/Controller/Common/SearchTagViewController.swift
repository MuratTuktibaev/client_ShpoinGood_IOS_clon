//
//  SearchTagViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 08.07.2022.
//


import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class SearchPointCell: UITableViewCell {
    @IBOutlet weak var pointImage: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var tagsLabel: UILabel!
    @IBOutlet weak var pointButton: MKButton!
    @IBAction func pointButton_Click(_ sender: Any) {
        GloVar.shared.delay(pointButton.rippleDuration) {
            let point_id = self.field!["id"] as! Int
            if self.field!["level"] as! Int == 1 {
                if (
                    self.field!["offers_type"] as! String == "products" ||
                    self.field!["offers_type"] as! String == "events"
                ) {
                    DispatchQueue.main.async(execute: {
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointOneLevelVC") as! PointOneLevelViewController
                        vc.point_id = point_id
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
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointOneLevelCouponVC") as! PointOneLevelCouponViewController
                        vc.point_id = point_id
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    })
                }
            } else {
                DispatchQueue.main.async(execute: {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointTwoLevelVC") as! PointTwoLevelViewController
                    vc.point_id = point_id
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
    
    func refreshField(field: [String: Any], index: Int, vc: SearchTagViewController) {
        self.field = field
        self.vc = vc
        
        // Картинка
        self.pointImage.downloaded(
            from: self.field!["image"] as! String,
            contentMode: .scaleAspectFill,
            no_photo: "no_photo_point.png"
        )
        
        DispatchQueue.main.async(execute: {
            self.pointImage.layer.cornerRadius = 32
            self.pointImage.layer.masksToBounds = true
            // Наименование
            self.nameLabel.text = self.field!["name"] as? String
            
            // Список тегов
            var tags = ""
            let tag_arr = self.field!["tags"] as! Array<[String: Any]>
            if tag_arr.count > 0 {
                for i in 0...tag_arr.count - 1 {
                    if i == 0 {
                        tags = tag_arr[i]["name"] as! String
                    } else {
                        tags = tags + ", " + (tag_arr[i]["name"] as! String)
                    }
                }
            }
            self.tagsLabel.text = tags
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: SearchTagViewController?
}

class SearchTagCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var openFilterPointButton: MKButton!
    @IBAction func openFilterPointButton_Click(_ sender: Any) {
        GloVar.shared.delay(openFilterPointButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                // Окно списка заведений с фильтром
                let section = Section()
                section.getSectionListFromServer(
                    activity: self.vc!,
                    params: "",
                    success: { section_data in
                        var current_section = [String: Any]()
                        for i in 0...section_data.count - 1 {
                            if self.field!["section_id"] as! Int == section_data[i]["id"] as! Int {
                                
                                current_section = section_data[i]
                                break
                            }
                        }
                        
                        DispatchQueue.main.async(execute: {
                            let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointListFilterVC") as! PointListFilterViewController
                            vc.current_section = current_section
                            vc.current_tag = self.field
                            self.vc!.present(
                                vc,
                                animated: true,
                                completion: {
                                    ProgressHUD.dismiss()
                                }
                            )
                        })
                        
                        self.vc!.searchTimer?.invalidate()
                        self.vc!.searchTimer = nil
                    },
                    error: { error in
                        self.vc!.showErrorAlert(error: error)
                    }
                )
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: SearchTagViewController) {
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = field["name"] as? String
        })
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: SearchTagViewController?
}

class SearchTagViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "SearchTagVC"
    
    var IS_SHOWN = false
    
    var parentVC: UIViewController?

    var timer_is_busy = false
    var text_changed = false
    
    var searchTimer: Timer?
    
    var current_default_delivery_address = [String: Any]()
    var current_search = "tags" // points
    
    @IBOutlet weak var findTagTextField: UITextField!
    @IBAction func findTagTextField_BeginChange(_ sender: Any) {
        DispatchQueue.main.async(execute: {
            self.LIST = Array<[String: Any]>()
            self.table_view.reloadData()
            self.text_changed = true
        })
    }
    @IBAction func findTagTextField_Change(_ sender: Any) {
        DispatchQueue.main.async(execute: {
            if self.current_search == "tags" {
                self.showTagListButton.setBackgroundColor(COLOR_APP_PURPLE, for: .normal)
                self.showTagListButton.layer.backgroundColor = COLOR_APP_PURPLE.cgColor
                self.showTagListButton.layer.masksToBounds = true
                
                self.showPointListButton.setBackgroundColor(COLOR_APP_WHITE, for: .normal)
                self.showPointListButton.layer.backgroundColor = COLOR_APP_WHITE.cgColor
                self.showPointListButton.layer.masksToBounds = true
            } else {
                self.showTagListButton.setBackgroundColor(COLOR_APP_WHITE, for: .normal)
                self.showTagListButton.layer.backgroundColor = COLOR_APP_WHITE.cgColor
                self.showTagListButton.layer.masksToBounds = true
                
                self.showPointListButton.setBackgroundColor(COLOR_APP_PURPLE, for: .normal)
                self.showPointListButton.layer.backgroundColor = COLOR_APP_PURPLE.cgColor
                self.showPointListButton.layer.masksToBounds = true
            }
        })
    }
    
    @IBOutlet weak var statusTextLabel: UILabel!
    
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
            self.LIST = Array<[String: Any]>()
            self.table_view.reloadData()

            // Статус поиска
            self.statusTextLabel.text = ""
            
            // Поиск адреса
            let paddingLeftView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.findTagTextField.frame.height))
            let paddingRightView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 40, height: self.findTagTextField.frame.height))
            self.findTagTextField.leftView = paddingLeftView
            self.findTagTextField.leftViewMode = .always
            self.findTagTextField.rightView = paddingRightView
            self.findTagTextField.rightViewMode = .always
            self.findTagTextField.layer.cornerRadius = 12
            self.findTagTextField.layer.masksToBounds = true
            self.findTagTextField.clipsToBounds = true
            
            let geo = Geo()
            self.current_default_delivery_address = geo.getDefaultDeliveryAddress()
            
            // Устанавливаем надписи элементов
            self.setCurrentText()
            
            if self.searchTimer == nil {
                self.searchTimer = Timer.scheduledTimer(
                    timeInterval: TIMER_SEARCH_DURATION,
                    target: self,
                    selector: #selector(self.timerShedule(theTimer:)),
                    userInfo: 0,
                    repeats: true
                )
            }

            self.showTagListButton.layer.borderWidth = 0.5
            self.showTagListButton.layer.cornerRadius = 12

            self.showTagListButton.setBackgroundColor(COLOR_APP_PURPLE, for: .normal)
            self.showTagListButton.backgroundColor = COLOR_APP_PURPLE
            self.showTagListButton.layer.backgroundColor = COLOR_APP_PURPLE.cgColor
            self.showTagListButton.layer.masksToBounds = true
            let tag_title = NSAttributedString(string: setLocale(name: "SECTIONS"), attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_WHITE])
            self.showTagListButton.setAttributedTitle(tag_title, for: .normal)

            self.showPointListButton.layer.borderWidth = 0.5
            self.showPointListButton.layer.cornerRadius = 12

            self.showPointListButton.setBackgroundColor(COLOR_APP_WHITE, for: .normal)
            self.showPointListButton.backgroundColor = COLOR_APP_WHITE
            self.showPointListButton.layer.backgroundColor = COLOR_APP_WHITE.cgColor
            self.showPointListButton.layer.masksToBounds = true
            let point_title = NSAttributedString(string: setLocale(name: "POINTS"), attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_DARK])
            self.showPointListButton.setAttributedTitle(point_title, for: .normal)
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

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        // GloVar.shared.FOREGROUND_VC = nil
        self.parentVC = nil
        super.viewWillDisappear(animated)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
    }
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // ТАЙМЕР (НАЧАЛО)
    // ******************************************
    @objc func timerShedule(theTimer: Timer) {
        if self.timer_is_busy == false && self.text_changed {
            if self.findTagTextField.text!.count >= TAG_MIN_SYMBOLS {
                
                self.timer_is_busy = true
                self.text_changed = false
                DispatchQueue.main.async(execute: {
                    self.statusTextLabel.text = setLocale(name: "IN_SEARCH")
                })
                
                if self.current_search == "tags" {
                    self.getTagFromServer()
                } else {
                    self.getPointFromServer()
                }
            }
        }
    }
    // ******************************************
    // ТАЙМЕР (КОНЕЦ)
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
            self.searchTimer?.invalidate()
            self.searchTimer = nil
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
    @IBOutlet weak var backButton: MKButton!
    @IBAction func backButton_Click(_ sender: Any) {
        GloVar.shared.delay(backButton.rippleDuration) {
            self.backFunction()
        }
    }
    
    func backFunction() {
        self.searchTimer?.invalidate()
        self.searchTimer = nil
        self.performSegueToReturnBack()
    }

    @IBOutlet weak var findTagClearButton: MKButton!
    @IBAction func findTagClearButton_Click(_ sender: Any) {
        GloVar.shared.delay(findTagClearButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.statusTextLabel.text = ""
                self.findTagTextField.text = ""
            })
            self.timer_is_busy = false
            self.LIST = Array<[String: Any]>()
            DispatchQueue.main.async(execute: {
                self.table_view.reloadData()
            })
        }
    }
    
    @IBOutlet weak var showTagListButton: MKButton!
    @IBAction func showTagListButton_Click(_ sender: Any) {
        GloVar.shared.delay(showTagListButton.rippleDuration) {
            self.current_search = "tags"

            DispatchQueue.main.async(execute: {
                self.showTagListButton.setBackgroundColor(COLOR_APP_PURPLE, for: .normal)
                self.showTagListButton.backgroundColor = COLOR_APP_PURPLE
                self.showTagListButton.layer.backgroundColor = COLOR_APP_PURPLE.cgColor
                self.showTagListButton.layer.masksToBounds = true
                let tag_title = NSAttributedString(string: (self.showTagListButton.titleLabel?.text)!, attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_WHITE])
                self.showTagListButton.setAttributedTitle(tag_title, for: .normal)

                self.showPointListButton.setBackgroundColor(COLOR_APP_WHITE, for: .normal)
                self.showPointListButton.backgroundColor = COLOR_APP_WHITE
                self.showPointListButton.layer.backgroundColor = COLOR_APP_WHITE.cgColor
                self.showPointListButton.layer.masksToBounds = true
                let point_title = NSAttributedString(string: (self.showPointListButton.titleLabel?.text)!, attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_DARK])
                self.showPointListButton.setAttributedTitle(point_title, for: .normal)

                self.LIST = Array<[String: Any]>()
                self.table_view.reloadData()
            })
            self.text_changed = true
        }
    }
    
    @IBOutlet weak var showPointListButton: MKButton!
    @IBAction func showPointListButton_Click(_ sender: Any) {
        GloVar.shared.delay(showPointListButton.rippleDuration) {
            self.current_search = "points"
            
            DispatchQueue.main.async(execute: {
                self.showTagListButton.setBackgroundColor(COLOR_APP_WHITE, for: .normal)
                self.showTagListButton.layer.backgroundColor = COLOR_APP_WHITE.cgColor
                self.showTagListButton.layer.masksToBounds = true
                let tag_title = NSAttributedString(string: (self.showTagListButton.titleLabel?.text)!, attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_DARK])
                self.showTagListButton.setAttributedTitle(tag_title, for: .normal)
                self.showTagListButton.layoutSubviews()

                self.showPointListButton.setBackgroundColor(COLOR_APP_PURPLE, for: .normal)
                self.showPointListButton.layer.backgroundColor = COLOR_APP_PURPLE.cgColor
                self.showPointListButton.layer.masksToBounds = true
                let point_title = NSAttributedString(string: (self.showPointListButton.titleLabel?.text)!, attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_WHITE])
                self.showPointListButton.setAttributedTitle(point_title, for: .normal)
                self.showPointListButton.layoutSubviews()

                self.LIST = Array<[String: Any]>()
                self.table_view.reloadData()
            })
            self.text_changed = true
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
            self.findTagTextField.attributedPlaceholder = NSAttributedString(string: setLocale(name: "WHAT_YOU_LOOKING_FOR"), attributes: [NSAttributedString.Key.foregroundColor: COLOR_APP_TEXT_MIDDLE])
            
            self.showTagListButton.setTitle(setLocale(name: "SECTIONS"), for: .normal)
            self.showPointListButton.setTitle(setLocale(name: "POINTS"), for: .normal)
        })
    }
    
    func setSearchTypeTabs() {
        DispatchQueue.main.async(execute: {
            if self.current_search == "tags" {
                //self.showTagListButton.titleLabel?.textColor = COLOR_APP_WHITE
                self.showTagListButton.setTitleColor(COLOR_APP_WHITE, for: .selected)
                self.showTagListButton.setNeedsLayout()

                //self.showPointListButton.titleLabel?.textColor = COLOR_APP_TEXT_DARK
                self.showPointListButton.setTitleColor(COLOR_APP_TEXT_DARK, for: .normal)
                self.showPointListButton.setNeedsLayout()
            } else {
                //self.showTagListButton.titleLabel?.textColor = COLOR_APP_TEXT_DARK
                self.showTagListButton.setTitleColor(COLOR_APP_TEXT_DARK, for: .normal)
                self.showTagListButton.setNeedsLayout()

                //self.showPointListButton.titleLabel?.textColor = COLOR_APP_WHITE
                self.showPointListButton.setTitleColor(COLOR_APP_WHITE, for: .selected)
                self.showPointListButton.setNeedsLayout()
            }
        })
    }
    
    func getTagFromServer() {
        if self.findTagTextField.text == "" {
            self.timer_is_busy = false
            DispatchQueue.main.async(execute: {
                self.statusTextLabel.text = setLocale(name: "")
            })
            return
        }

        let tag = Tag()
        var params = [String: Any]()
        params["name"] = self.findTagTextField.text as Any
        tag.getTagListFromServer(
            activity: self,
            params: params,
            success: { data in
                self.refreshTagList(data: data)
            },
            error: { error in
                self.showErrorAlert(error: error)
                self.timer_is_busy = false
                self.text_changed = false
                self.LIST = Array<[String: Any]>()
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                })
            }
        )
    }
    
    func refreshTagList(data: Array<[String: Any]>) {
        var NEW_LIST = Array<[String: Any]>()
        
        if data.count > 0 {
            DispatchQueue.main.async(execute: {
                for i in 0...data.count - 1 {
                    var tag = data[i]
                    tag["cell"] = "tag_cell" as Any
                    tag["height"] = CGFloat(50) as Any
                    NEW_LIST.append(tag)
                }
                
                self.LIST = NEW_LIST
                self.table_view.reloadData()
                
                if self.LIST.count == 0 {
                    self.statusTextLabel.text = setLocale(name: "NOTHING_FOUND")
                } else {
                    self.statusTextLabel.text = ""
                }
            })
            
        } else {
            DispatchQueue.main.async(execute: {
                self.statusTextLabel.text = setLocale(name: "NOTHING_FOUND")
            })
        }
        
        self.timer_is_busy = false
        self.text_changed = false
    }
    
    func getPointFromServer() {
        if self.findTagTextField.text == "" {
            self.timer_is_busy = false
            DispatchQueue.main.async(execute: {
                self.statusTextLabel.text = setLocale(name: "")
            })
            return
        }
        
        let point = Point()
        
        var params = [String: Any]()
        params["tag_id"] = ""
        params["section_id"] = ""
        params["name"] = self.findTagTextField.text as Any
        params["city_id"] = self.current_default_delivery_address["city_id"]
        params["page_size"] = POINT_LIST_CNT
        params["page"] = 1
        params["lat"] = ""
        params["lng"] = ""
        point.getPointListFromServer(
            activity: self,
            params: params,
            success: { point_data in
                
                DispatchQueue.main.async(execute: {
                    self.refreshPointList(data: point_data["items"] as! Array<[String: Any]>)
                })
            },
            error: { error in
                self.showErrorAlert(error: error)
                self.timer_is_busy = false
                self.text_changed = false
                self.LIST = Array<[String: Any]>()
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                })
            }
        )

    }
    
    func refreshPointList(data: Array<[String: Any]>) {
        var NEW_LIST = Array<[String: Any]>()
        
        if data.count > 0 {
            DispatchQueue.main.async(execute: {
                for i in 0...data.count - 1 {
                    var point = data[i]
                    point["cell"] = "point_cell" as Any
                    point["height"] = CGFloat(80) as Any
                    NEW_LIST.append(point)
                }
                
                self.LIST = NEW_LIST
                self.table_view.reloadData()
                
                if self.LIST.count == 0 {
                    self.statusTextLabel.text = setLocale(name: "NOTHING_FOUND")
                } else {
                    self.statusTextLabel.text = ""
                }
            })
            
        } else {
            DispatchQueue.main.async(execute: {
                self.statusTextLabel.text = setLocale(name: "NOTHING_FOUND")
            })
        }
        
        self.timer_is_busy = false
        self.text_changed = false
    }

    @IBOutlet weak var table_view: UITableView!
    var LIST = Array<[String: Any]>()
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return self.LIST.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        if self.LIST[indexPath.row]["height"] as! CGFloat > 0 {
            return self.LIST[indexPath.row]["height"] as! CGFloat
        } else {
            return UITableView.automaticDimension
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let row = self.LIST[indexPath.row]
        
        let cell = tableView.dequeueReusableCell(
            withIdentifier: row["cell"] as! String,
            for: indexPath
        )
      
        if self.current_search == "tags" {
            (cell as! SearchTagCell).refreshField(
                field: row,
                index: indexPath.row,
                vc: self
            )
        } else {
            (cell as! SearchPointCell).refreshField(
                field: row,
                index: indexPath.row,
                vc: self
            )
        }
        
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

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

