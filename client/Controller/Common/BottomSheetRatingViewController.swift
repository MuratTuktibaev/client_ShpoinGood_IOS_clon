//
//  BottomSheetRatingViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 25.08.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class BottomSheetRatingViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "BottomSheetRatingVC"
    
    var IS_SHOWN = false
    
    var parentVC: ProfileMyOrderItemViewController?
    
    var order_id = ""
    var point_name: String = ""
    var rating: String = "0"
    
    @IBOutlet weak var backView: UIView!
    
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var pointNameLabel: UILabel!
    
    @IBOutlet weak var star1Image: UIImageView!
    @IBOutlet weak var star2Image: UIImageView!
    @IBOutlet weak var star3Image: UIImageView!
    @IBOutlet weak var star4Image: UIImageView!
    @IBOutlet weak var star5Image: UIImageView!
    
    @IBOutlet weak var ratingNameLabel: UILabel!
    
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
        
        DispatchQueue.main.async(execute: {
            // Фон всплывающего окна
            self.backView.layer.masksToBounds = true
            self.backView.layer.cornerRadius = 12
            self.backView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
            
            self.pointNameLabel.text = self.point_name
            self.ratingNameLabel.text = buildRatingText(str_rating: self.rating)
            self.setStars()
        })
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
        if GloVar.shared.go_to_main_from_basket {
            DispatchQueue.main.async(execute: {
                self.performSegueToReturnBack()
                self.parentVC?.backFunction()
                self.parentVC = nil
            })
            return
        }
        
        /*
         let profile = Profile()
         let cabinet_token = profile.getCabinetToken()
         if cabinet_token == "" {
         DispatchQueue.main.async(execute: {
         self.performSegueToReturnBack()
         self.parentVC?.backFunction()
         self.parentVC = nil
         })
         return
         }
         */
        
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
    @IBOutlet weak var star1Button: MKButton!
    @IBAction func star1Button_Click(_ sender: Any) {
        GloVar.shared.delay(star1Button.rippleDuration) {
            self.rating = "1"
            self.ratingNameLabel.text = buildRatingText(str_rating: self.rating)
            self.setStars()
        }
    }
    
    @IBOutlet weak var star2Button: MKButton!
    @IBAction func star2Button_Click(_ sender: Any) {
        GloVar.shared.delay(star2Button.rippleDuration) {
            self.rating = "2"
            self.ratingNameLabel.text = buildRatingText(str_rating: self.rating)
            self.setStars()
        }
    }
    
    @IBOutlet weak var star3Button: MKButton!
    @IBAction func star3Button_Click(_ sender: Any) {
        GloVar.shared.delay(star3Button.rippleDuration) {
            self.rating = "3"
            self.ratingNameLabel.text = buildRatingText(str_rating: self.rating)
            self.setStars()
        }
    }
    
    @IBOutlet weak var star4Button: MKButton!
    @IBAction func star4Button_Click(_ sender: Any) {
        GloVar.shared.delay(star4Button.rippleDuration) {
            self.rating = "4"
            self.ratingNameLabel.text = buildRatingText(str_rating: self.rating)
            self.setStars()
        }
    }
    
    @IBOutlet weak var star5Button: MKButton!
    @IBAction func star5Button_Click(_ sender: Any) {
        GloVar.shared.delay(star5Button.rippleDuration) {
            self.rating = "5"
            self.ratingNameLabel.text = buildRatingText(str_rating: self.rating)
            self.setStars()
        }
    }
    
    @IBOutlet weak var applyRateButton: MKButton!
    @IBAction func applyRateButton_Click(_ sender: Any) {
        GloVar.shared.delay(applyRateButton.rippleDuration) {
            if self.rating == "0" {
                self.showErrorAlert(error: setLocale(name: "RATE_ORDER"))
                return
            }
            
            let profile = Profile()
            var params = [String: Any]()
            params["rate"] = self.rating
            profile.ratingProfileOrderItemToServer(
                activity: self,
                order_id: self.order_id,
                params: params,
                success: {rating_data in
                    
//                    // AppMetrica - Отправка оценки заказа
//                    GloVar.shared.sendAppMetrica(
//                        activity: self,
//                        event_name: "Rating order",
//                        point: [String: Any](),
//                        offer: [String: Any](),
//                        order: rating_data
//                    )
//                    // Facebook - Отправка оценки заказа
//                    GloVar.shared.sendFacebook(
//                        activity: self,
//                        event_name: "Rating order",
//                        point: [String: Any](),
//                        offer: [String: Any](),
//                        order: rating_data
//                    )
                    
                    self.parentVC!.rating = "0"
                    self.parentVC!.getMyOrderItem()
                    self.performSegueToReturnBack()
                },
                error: {error in
                    self.showErrorAlert(error: error)
                }
            )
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
            self.headerLabel.text = setLocale(name: "RATE_ORDER")
            
            self.applyRateButton.setTitle(setLocale(name: "READY"), for: .normal)
        })
    }
    
    func setStars() {
        switch self.rating {
        case "0":
            self.star1Image.image = UIImage(named: "star_grey.png")
            self.star2Image.image = UIImage(named: "star_grey.png")
            self.star3Image.image = UIImage(named: "star_grey.png")
            self.star4Image.image = UIImage(named: "star_grey.png")
            self.star5Image.image = UIImage(named: "star_grey.png")
            break
        case "1":
            self.star1Image.image = UIImage(named: "star_yellow.png")
            self.star2Image.image = UIImage(named: "star_grey.png")
            self.star3Image.image = UIImage(named: "star_grey.png")
            self.star4Image.image = UIImage(named: "star_grey.png")
            self.star5Image.image = UIImage(named: "star_grey.png")
            break
        case "2":
            self.star1Image.image = UIImage(named: "star_yellow.png")
            self.star2Image.image = UIImage(named: "star_yellow.png")
            self.star3Image.image = UIImage(named: "star_grey.png")
            self.star4Image.image = UIImage(named: "star_grey.png")
            self.star5Image.image = UIImage(named: "star_grey.png")
            break
        case "3":
            self.star1Image.image = UIImage(named: "star_yellow.png")
            self.star2Image.image = UIImage(named: "star_yellow.png")
            self.star3Image.image = UIImage(named: "star_yellow.png")
            self.star4Image.image = UIImage(named: "star_grey.png")
            self.star5Image.image = UIImage(named: "star_grey.png")
            break
        case "4":
            self.star1Image.image = UIImage(named: "star_yellow.png")
            self.star2Image.image = UIImage(named: "star_yellow.png")
            self.star3Image.image = UIImage(named: "star_yellow.png")
            self.star4Image.image = UIImage(named: "star_yellow.png")
            self.star5Image.image = UIImage(named: "star_grey.png")
            break
        case "5":
            self.star1Image.image = UIImage(named: "star_yellow.png")
            self.star2Image.image = UIImage(named: "star_yellow.png")
            self.star3Image.image = UIImage(named: "star_yellow.png")
            self.star4Image.image = UIImage(named: "star_yellow.png")
            self.star5Image.image = UIImage(named: "star_yellow.png")
            break
        case "6":
            break
        default:
            break
        }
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
