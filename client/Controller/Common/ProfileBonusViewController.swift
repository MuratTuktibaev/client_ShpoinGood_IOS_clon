//
//  ProfileBonusViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 19.02.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class ProfileBonusLevelNameCell: UITableViewCell {
    @IBOutlet weak var backView: RoundedUIView!
    @IBOutlet weak var nameLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileBonusViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.field!["name"] as? String
            switch self.field!["color"] as! String {
            case "gray":
                self.backView.backgroundColor = COLOR_APP_BACK
                break
            case "blue":
                self.backView.backgroundColor = COLOR_APP_BACK_BLUE
                break
            case "yellow":
                self.backView.backgroundColor = COLOR_APP_BACK_ORANGE
                break
            default:
                break
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileBonusViewController?
}

class ProfileBonusBalanceCell: UITableViewCell {
    @IBOutlet weak var balanceLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileBonusViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.balanceLabel.text = self.field!["current"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileBonusViewController?
}

class ProfileBonusTextH1Cell: UITableViewCell {
    @IBOutlet weak var descLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileBonusViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.descLabel.text = self.field!["label"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileBonusViewController?
}

class ProfileBonusTextH2Cell: UITableViewCell {
    @IBOutlet weak var descLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileBonusViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.descLabel.text = self.field!["label"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileBonusViewController?
}

class ProfileBonusTextPCell: UITableViewCell {
    @IBOutlet weak var descLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileBonusViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.descLabel.text = self.field!["label"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileBonusViewController?
}

class ProfileBonusProgressButtonCell: UITableViewCell {
    @IBOutlet weak var progressLabel: UILabel!
    @IBOutlet weak var arrowImage: UIImageView!
    @IBOutlet weak var progressButton: MKButton!
    @IBAction func progressButton_Click(_ sender: Any) {
        GloVar.shared.delay(progressButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.vc!.show_progress = !self.vc!.show_progress
                self.vc!.refreshBonusProgram()
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileBonusViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.progressLabel.text = setLocale(name: "YOUR_PROGRESS")
            if self.vc!.show_progress {
                self.arrowImage.image = UIImage(named: "icon_arrow_up_black.png")
            } else {
                self.arrowImage.image = UIImage(named: "icon_arrow_down_black.png")
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileBonusViewController?
}

class ProfileBonusProgressBodyCell: UITableViewCell {
    @IBOutlet weak var infoLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: ProfileBonusViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.infoLabel.text = self.field!["info"] as? String
            self.descLabel.text = self.field!["desc"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileBonusViewController?
}

class ProfileBonusReferralCodeCell: UITableViewCell {
    @IBOutlet weak var codeLabel: UILabel!
    @IBOutlet weak var infoLabel: UILabel!
    
    @IBOutlet weak var copyCodeToClipboardButton: MKButton!
    @IBAction func copyCodeToClipboardButton(_ sender: Any) {
        GloVar.shared.delay(copyCodeToClipboardButton.rippleDuration) {
            UIPasteboard.general.string = self.codeLabel.text
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: ProfileBonusViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.codeLabel.text = (self.field!["code"] as? String)?.uppercased()
            self.infoLabel.text = self.field!["info"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileBonusViewController?
}

class ProfileBonusPurpleButtonCell: UITableViewCell {
    @IBOutlet weak var buttonLabel: UILabel!
    @IBOutlet weak var purpleButton: MKButton!
    @IBAction func purpleButton_Click(_ sender: Any) {
        GloVar.shared.delay(purpleButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                // Если сервер вернул готовый текст приглашения — используем его напрямую,
                // иначе формируем текст по старому шаблону с подстановкой {code}
                let text: String
                if let shareText = self.vc?.referral_share_text, !shareText.isEmpty {
                    text = shareText.replacingOccurrences(of: "\\n", with: "\n")
                } else {
                    var templateText = setLocale(name: "REFERRAL_CODE_MESSAGE")
                    templateText = templateText.replacingOccurrences(of: "{code}", with: self.vc!.referral_code.uppercased())
                    text = templateText
                }

                let textToShare = [ text ]
                let activityViewController = UIActivityViewController(activityItems: textToShare, applicationActivities: nil)
                activityViewController.popoverPresentationController?.sourceView = self.vc!.view

                activityViewController.excludedActivityTypes = [
                    UIActivity.ActivityType.airDrop,
                    UIActivity.ActivityType.postToFacebook,
                    UIActivity.ActivityType.message
                ]

                self.vc!.present(activityViewController, animated: true, completion: nil)
            })
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileBonusViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.buttonLabel.text = setLocale(name: "SEND_INVITATION")
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileBonusViewController?
}

class ProfileBonusDetailCell: UITableViewCell {
    @IBOutlet weak var earnedLabel: UILabel!
    @IBOutlet weak var earnedValueLabel: UILabel!

    @IBOutlet weak var spentLabel: UILabel!
    @IBOutlet weak var spentValueLabel: UILabel!

    @IBOutlet weak var currentLabel: UILabel!
    @IBOutlet weak var currentValueLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: ProfileBonusViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.earnedLabel.text = setLocale(name: "ACCRUED")
            self.spentLabel.text = setLocale(name: "SPENT")
            self.currentLabel.text = setLocale(name: "AVAILABLE")
            
            self.earnedValueLabel.text = self.field!["earned"] as? String
            self.spentValueLabel.text = self.field!["spent"] as? String
            self.currentValueLabel.text = self.field!["current"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileBonusViewController?
}

class ProfileBonusWhiteButtonCell: UITableViewCell {
    @IBOutlet weak var buttonLabel: UILabel!
    @IBOutlet weak var whiteButton: MKButton!
    @IBAction func whiteButton_Click(_ sender: Any) {
        GloVar.shared.delay(whiteButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "ProfileBonusHistoryVC") as! ProfileBonusHistoryViewController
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
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileBonusViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.buttonLabel.text = setLocale(name: "VIEW_DETAILS")
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileBonusViewController?
}

class ProfileBonusViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "ProfileBonusVC"
    
    var IS_SHOWN = false
    
    @IBOutlet weak var headerLabel: UILabel!
    var show_level = false
    var show_progress = false
    var referral_code = ""
    var referral_share_text: String? = nil  // Готовый текст приглашения от сервера (share_text)
    var bonus_json: [String: Any]?
    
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
        
        self.refreshBonusProgram()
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
    @IBOutlet weak var backButton: MKButton!
    @IBAction func backButton_Click(_ sender: Any) {
        GloVar.shared.delay(backButton.rippleDuration) {
            self.backFunction()
        }
    }
    
    func backFunction() {
        self.performSegueToReturnBack()
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        self.headerLabel.text = setLocale(name: "BONUS_PROGRAM")
    }

    func refreshBonusProgram() {
        let profile = Profile()
        profile.getProfileBonusFromServer(
            activity: self,
            params: "",
            success: { bonus_data in
                self.bonus_json = bonus_data
                self.reloadBonusProgram(bonus_data: bonus_data)
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func reloadBonusProgram(bonus_data: [String: Any]) {
        DispatchQueue.main.async(execute: {
            self.LIST = Array<[String: Any]>()

            let balance = bonus_data["balance"] as! [String: Any]
            let balance_current = balance["current"] as! Double
            let balance_spent = balance["spent"] as! Double
            let balance_earned = balance["earned"] as! Double

            let level = bonus_data["level"]
            let progress = bonus_data["progress"]
            let referral = bonus_data["referral"]
            let info = bonus_data["info"] as! [String: Any]
            let info_questions = info["questions"] as! Array<[String: Any]>
            
            // Наименование уровня
            if level is NSNull {
                
            } else {
                let level_name_cell = [
                    "cell": "level_name_cell" as Any,
                    "height": CGFloat(0) as Any,
                    "name": (level as! [String: Any])["name"] as! String,
                    "color": (level as! [String: Any])["color"] as! String
                ] as! [String: Any]
                self.LIST.append(level_name_cell)
            }
            
            // Баланс
            let balance_cell = [
                "cell": "balance_cell" as Any,
                "height": CGFloat(0) as Any,
                "current": String(format: "%g", balance_current)
            ] as! [String: Any]
            self.LIST.append(balance_cell)
            
            // Описание уровня
            if level is NSNull {
                
            } else {
                let level_info_cell = [
                    "cell": "text_p_cell" as Any,
                    "height": CGFloat(0) as Any,
                    "label": (level as! [String: Any])["info"] as! String
                ] as! [String: Any]
                self.LIST.append(level_info_cell)
            }
            
            // Кнопка прогресса
            if progress is NSNull {
                
            } else {
                let progress_button_cell = [
                    "cell": "progress_button_cell" as Any,
                    "height": CGFloat(0) as Any
                ] as! [String: Any]
                self.LIST.append(progress_button_cell)
            }
            
            // Тело прогресса
            if progress is NSNull {
                
            } else {
                if self.show_progress {
                    let progress_body_cell = [
                        "cell": "progress_body_cell" as Any,
                        "height": CGFloat(0) as Any,
                        "info": (progress as! [String: Any])["info"] as! String,
                        "desc": (progress as! [String: Any])["desc"] as! String
                    ] as! [String: Any]
                    self.LIST.append(progress_body_cell)
                }
            }
            
            // Приведи друга
            let bring_friend_cell = [
                "cell": "text_h1_cell" as Any,
                "height": CGFloat(0) as Any,
                "label": setLocale(name: "BRING_FRIEND")
            ] as! [String: Any]
            self.LIST.append(bring_friend_cell)
            
            // Код рефералки с описанием
            let referralDict = referral as! [String: Any]
            self.referral_code = referralDict["code"] as! String
            // Готовый текст приглашения от сервера (если есть)
            self.referral_share_text = referralDict["share_text"] as? String
            let referral_code_cell = [
                "cell": "referral_code_cell" as Any,
                "height": CGFloat(0) as Any,
                "code": self.referral_code,
                "info": referralDict["info"] as! String
            ] as! [String: Any]
            self.LIST.append(referral_code_cell)
            
            // Отправить приглашение
            let purple_button_cell = [
                "cell": "purple_button_cell" as Any,
                "height": CGFloat(0) as Any,
                "name": "invitation"
            ] as! [String: Any]
            self.LIST.append(purple_button_cell)
            
            // Бонусы
            let bonuses_cell = [
                "cell": "text_h1_cell" as Any,
                "height": CGFloat(0) as Any,
                "label": setLocale(name: "BONUSES")
            ] as! [String: Any]
            self.LIST.append(bonuses_cell)
            
            // Начислено/Потрачено/Доступно
            let bonus_detail_cell = [
                "cell": "bonus_detail_cell" as Any,
                "height": CGFloat(0) as Any,
                "earned": String(format: "%g", balance_earned),
                "spent": String(format: "%g", balance_spent),
                "current": String(format: "%g", balance_current)
            ] as! [String: Any]
            self.LIST.append(bonus_detail_cell)
            
            // Посмотреть подробнее
            let white_button_cell = [
                "cell": "white_button_cell" as Any,
                "height": CGFloat(0) as Any,
                "name": "bonus_details"
            ] as! [String: Any]
            self.LIST.append(white_button_cell)
            
            // Частые вопросы
            if info_questions.count > 0 {
                for i in 0...info_questions.count - 1 {
                    switch info_questions[i]["type"] as! String {
                    case "h1":
                        let h1_cell = [
                            "cell": "text_h1_cell" as Any,
                            "height": CGFloat(0) as Any,
                            "label": info_questions[i]["value"] as! String
                        ] as! [String: Any]
                        self.LIST.append(h1_cell)
                        break
                    case "h2":
                        let h1_cell = [
                            "cell": "text_h2_cell" as Any,
                            "height": CGFloat(0) as Any,
                            "label": info_questions[i]["value"] as! String
                        ] as! [String: Any]
                        self.LIST.append(h1_cell)
                        break
                    case "p":
                        let h1_cell = [
                            "cell": "text_p_cell" as Any,
                            "height": CGFloat(0) as Any,
                            "label": info_questions[i]["value"] as! String
                        ] as! [String: Any]
                        self.LIST.append(h1_cell)
                        break
                    default:
                        break
                    }
                }
            }
            
            self.table_view.reloadData()
        })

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
        
        switch row["cell"] as! String {
        case "level_name_cell":
            (cell as! ProfileBonusLevelNameCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "balance_cell":
            (cell as! ProfileBonusBalanceCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "text_h1_cell":
            (cell as! ProfileBonusTextH1Cell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "text_h2_cell":
            (cell as! ProfileBonusTextH2Cell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "text_p_cell":
            (cell as! ProfileBonusTextPCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "progress_button_cell":
            (cell as! ProfileBonusProgressButtonCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "progress_body_cell":
            (cell as! ProfileBonusProgressBodyCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "referral_code_cell":
            (cell as! ProfileBonusReferralCodeCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "purple_button_cell":
            (cell as! ProfileBonusPurpleButtonCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "white_button_cell":
            (cell as! ProfileBonusWhiteButtonCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "bonus_detail_cell":
            (cell as! ProfileBonusDetailCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        default:
            break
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

