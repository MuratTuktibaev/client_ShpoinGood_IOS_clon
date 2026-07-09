//
//  FullPhotoGalleryViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 31.07.2023.
//

import UIKit
import ProgressHUD

class FullPhotoGalleryViewController: UIViewController {

    var imageScrollView: ImageScrollView!
    var photoCount: PaddingUILabel!
    var backButton: UIButton!
    var LARGE_PHOTO: String = ""
    var PHOTO_INDEX: Int = 0
    var PHOTO_COUNT: Int = 0
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "FullPhotoGalleryVC"
    
    var IS_SHOWN = false
    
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
            self.imageScrollView = ImageScrollView(frame: self.view.bounds)
            self.view.addSubview(self.imageScrollView)
            self.setupImageScrollView()
            
            self.photoCount = PaddingUILabel()
            self.view.addSubview(self.photoCount)
            self.setupPhotoCount()
            self.photoCount.text = String(self.PHOTO_INDEX + 1) + "/" + String(self.PHOTO_COUNT)
            
            self.backButton = UIButton()
            self.view.addSubview(self.backButton)
            self.setupBackButton()
            
            self.imageScrollView.set(link: self.LARGE_PHOTO, default_image: "no_photo_point.jpg")
        })
        //let image = UIImage(named: "no_photo.jpg")
        //self.imageScrollView.set(image: image!)
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(true)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(true)
        
        if GloVar.shared.go_to_main_from_basket {
            ProgressHUD.animate()
            self.performSegueToReturnBack()
            return
        }
        
        if GloVar.shared.go_to_estate_main_from_booking {
            ProgressHUD.animate()
            self.performSegueToReturnBack()
            return
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        self.IS_SHOWN = false
        super.viewWillDisappear(true)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(true)
        ProgressHUD.dismiss()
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
            selector: #selector(self.closeActivity(notification:)),
            name: Notification.Name(rawValue: BROADCAST_CLOSE_ACTIVITY),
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
    // ******************************************
    // BROADCAST (КОНЕЦ)
    // ******************************************
    
    // ******************************************
    // КАРТИНКА (НАЧАЛО)
    // ******************************************
    func setupImageScrollView() {
        DispatchQueue.main.async(execute: {
            self.imageScrollView.translatesAutoresizingMaskIntoConstraints = false
            self.imageScrollView.topAnchor.constraint(equalTo: self.view.topAnchor).isActive = true
            self.imageScrollView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor).isActive = true
            self.imageScrollView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor).isActive = true
            self.imageScrollView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor).isActive = true
        })
    }
    
    func setupPhotoCount() {
        DispatchQueue.main.async(execute: {
            self.photoCount.translatesAutoresizingMaskIntoConstraints = false
            self.photoCount.topInset = 4
            self.photoCount.bottomInset = 4
            self.photoCount.leftInset = 8
            self.photoCount.rightInset = 8
            self.photoCount.backgroundColor = COLOR_BLACK_TRANSPARENT
            self.photoCount.textColor = COLOR_APP_WHITE
            self.photoCount.font = UIFont(name: "Rubik-Regular", size: 20)
            self.photoCount.heightAnchor.constraint(equalToConstant: 22).isActive = true
            self.photoCount.topAnchor.constraint(equalTo: self.view.topAnchor, constant: 60).isActive = true
            self.photoCount.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: 20).isActive = true
        })
    }
    
    func setupBackButton() {
        DispatchQueue.main.async(execute: {
            self.backButton.translatesAutoresizingMaskIntoConstraints = false
            self.backButton.titleLabel?.text = ""
            self.backButton.setImage(UIImage(named: "icon_close_white.png"), for: .normal)
            self.backButton.imageEdgeInsets.top = 12
            self.backButton.imageEdgeInsets.bottom = 12
            self.backButton.imageEdgeInsets.left = 12
            self.backButton.imageEdgeInsets.right = 12
            //backButton.backgroundColor = COLOR_BLACK_TRANSPARENT
            self.backButton.topAnchor.constraint(equalTo: self.view.topAnchor, constant: 50).isActive = true
            self.backButton.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -20).isActive = true
            self.backButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
            self.backButton.widthAnchor.constraint(equalToConstant: 50).isActive = true
            self.backButton.addTarget(self, action: #selector(self.back), for: .touchUpInside)
        })
    }
    // ******************************************
    // КАРТИНКА (КОНЕЦ)
    // ******************************************

    // ******************************************
    // КНОПКИ (НАЧАЛО)
    // ******************************************
    @objc private func back(_ sender: Any) {
        DispatchQueue.main.async(execute: {
            ProgressHUD.animate()
            self.performSegueToReturnBack()
        })
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************
}

