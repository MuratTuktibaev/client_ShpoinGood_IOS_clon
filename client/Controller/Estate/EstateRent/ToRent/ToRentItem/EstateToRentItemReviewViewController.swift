//
//  EstateToRentItemReviewViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 01.08.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class EstateToRentItemReviewItemCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var ratingStar1: UIImageView!
    @IBOutlet weak var ratingStar2: UIImageView!
    @IBOutlet weak var ratingStar3: UIImageView!
    @IBOutlet weak var ratingStar4: UIImageView!
    @IBOutlet weak var ratingStar5: UIImageView!
    @IBOutlet weak var createdLabel: UILabel!
    @IBOutlet weak var reviewLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: EstateToRentItemReviewViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Имя
            self.nameLabel.text = self.field!["name"] as? String
            
            // Оценка
            let rating = self.field!["rating"] as! Double
            self.ratingStar1.image = UIImage(named: "star_grey.png")
            self.ratingStar2.image = UIImage(named: "star_grey.png")
            self.ratingStar3.image = UIImage(named: "star_grey.png")
            self.ratingStar4.image = UIImage(named: "star_grey.png")
            self.ratingStar5.image = UIImage(named: "star_grey.png")
            if rating <= 1.0 {
                self.ratingStar1.image = UIImage(named: "star_yellow.png")
                self.ratingStar2.image = UIImage(named: "star_grey.png")
                self.ratingStar3.image = UIImage(named: "star_grey.png")
                self.ratingStar4.image = UIImage(named: "star_grey.png")
                self.ratingStar5.image = UIImage(named: "star_grey.png")
            } else if rating <= 2.0 {
                self.ratingStar1.image = UIImage(named: "star_yellow.png")
                self.ratingStar2.image = UIImage(named: "star_yellow.png")
                self.ratingStar3.image = UIImage(named: "star_grey.png")
                self.ratingStar4.image = UIImage(named: "star_grey.png")
                self.ratingStar5.image = UIImage(named: "star_grey.png")
            } else if rating <= 3.0 {
                self.ratingStar1.image = UIImage(named: "star_yellow.png")
                self.ratingStar2.image = UIImage(named: "star_yellow.png")
                self.ratingStar3.image = UIImage(named: "star_yellow.png")
                self.ratingStar4.image = UIImage(named: "star_grey.png")
                self.ratingStar5.image = UIImage(named: "star_grey.png")
            } else if rating <= 4.0 {
                self.ratingStar1.image = UIImage(named: "star_yellow.png")
                self.ratingStar2.image = UIImage(named: "star_yellow.png")
                self.ratingStar3.image = UIImage(named: "star_yellow.png")
                self.ratingStar4.image = UIImage(named: "star_yellow.png")
                self.ratingStar5.image = UIImage(named: "star_grey.png")
            } else if rating <= 5.0 {
                self.ratingStar1.image = UIImage(named: "star_yellow.png")
                self.ratingStar2.image = UIImage(named: "star_yellow.png")
                self.ratingStar3.image = UIImage(named: "star_yellow.png")
                self.ratingStar4.image = UIImage(named: "star_yellow.png")
                self.ratingStar5.image = UIImage(named: "star_yellow.png")
            }
            
            // Когда сделан отзыв
            self.createdLabel.text = self.field!["created"] as? String
            
            // Oтзыв
            self.reviewLabel.text = self.field!["text"] as? String
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: EstateToRentItemReviewViewController?
}

class EstateToRentItemReviewViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "EstateToRentItemReviewVC"
    
    var IS_SHOWN = false
    
    var total_count = 0
    var page_count = 0
    var page_current = 1
    var page_size = TO_RENT_LIST_CNT
    
    var item_id: Int?
    
    var can_refresh = true
    
    @IBOutlet weak var headerLabel: UILabel!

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
        
        if GloVar.shared.go_to_estate_main_from_booking {
            self.backFunction()
            return
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        DispatchQueue.main.async(execute: {
            self.refreshList(clear: true)
        })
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
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setEstateLocale(name: "REVIEWS")
        })
    }

    func refreshList(clear: Bool) {
        if self.can_refresh == false {
            return
        }
        
        ProgressHUD.show()

        self.can_refresh = false
        
        if clear {
            self.LIST = Array<[String: Any]>()
            self.total_count = 0
            self.page_count = 0
            self.page_current = 1
            self.page_size = TO_RENT_LIST_CNT
            DispatchQueue.main.async(execute: {
                self.table_view.reloadData()
            })
        }
        
        var json_request = [String: Any]()
        json_request["page_size"] = self.page_size
        json_request["page"] = self.page_current
        
        let estate = Estate()
        estate.getToRentItemReviewFromServer(
            activity: self,
            id: String(self.item_id!),
            params: json_request,
            success: { estate_data in
                DispatchQueue.main.async(execute: {
                    let review_list = estate_data["items"] as! Array<[String: Any]>
                    
                    self.total_count = estate_data["total_count"] as! Int
                    self.page_count = estate_data["page_count"] as! Int
                    self.page_current = estate_data["page_current"] as! Int
                    self.page_size = estate_data["page_size"] as! Int
                    
                    if review_list.count > 0 {
                        for i in 0...review_list.count - 1 {
                            var review_cell = review_list[i]
                            review_cell["cell"] = "review_cell"
                            review_cell["height"] = CGFloat(0)
                            self.LIST.append(review_cell)
                        }
                    }
                    
                    ProgressHUD.dismiss()
                    DispatchQueue.main.async(execute: {
                        self.table_view.reloadData()
                        self.can_refresh = true
                    })
                })
            },
            error: { error in
                self.showErrorAlert(error: error)
                ProgressHUD.dismiss()
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                    self.can_refresh = true
                })
            }
        )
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
        case "review_cell":
            (cell as! EstateToRentItemReviewItemCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        default:
            break
        }
        
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if self.can_refresh == false {
            return
        }

        let currentOffset = self.table_view.contentOffset.y
        let maximumOffset = self.table_view.contentSize.height - self.table_view.frame.size.height
        let deltaOffset = maximumOffset - currentOffset
        
        if deltaOffset <= 0 && self.table_view.contentOffset.y > 0 {
            if self.page_current < self.page_count {
                self.page_current = self.page_current + 1
                self.refreshList(clear: false)
            }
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
