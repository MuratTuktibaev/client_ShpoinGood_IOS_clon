//
//  PhotoCropViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 31.10.2023.
//

import UIKit

class PhotoCropViewController: UIViewController, ImageRefinerDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    @IBOutlet weak fileprivate var imageView: UIImageView?
    @IBOutlet weak var hint_label: UILabel!
    
    fileprivate var image: UIImage!
    var loadedImage: UIImage!
    var BROADCAST: String = ""
    
    var imagePicker: UIImagePickerController!
    
    let ACTIVITY_NAME = "PhotoCropVC"
    
    var ASPECT = "2:1"
    
    var IS_SHOWN = false

    // ******************************************
    // СОБЫТИЯ ФОРМЫ (НАЧАЛО)
    // ******************************************
    override func viewDidLoad() {
        super.viewDidLoad()
        
        GloVar.shared.CUR_ACTIVITY = ACTIVITY_NAME
        
        DispatchQueue.main.async(execute: {
            if self.loadedImage != nil {
                self.imageView?.image = self.loadedImage
            }
            
            self.hint_label.text = NSLocalizedString("SELECT_PHOTO_OR_GALLERY", comment: "")
            
            // BROADCAST
            self.registerBroadcast()
            
            self.saveButton.setTitle(setEstateLocale(name: "SAVE"), for: .normal)
            self.cancelButton.setTitle(setEstateLocale(name: "CANCEL"), for: .normal)
        })
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(true)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(true)
        IS_SHOWN = true
        //GloVar.shared.checkPermissions(activity: self)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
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
        let state: UIApplication.State = UIApplication.shared.applicationState
        if state != .active {
            self.dismiss(animated: true, completion: nil)
        }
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
    // КНОПКИ (НАЧАЛО)
    // ******************************************
    @IBAction func photo_Click(_ sender: Any) {
        let is_authorized = permissionCameraIsAuthorized()
        let is_denied = permissionCameraIsDenied()
        if (!is_authorized && !is_denied) {
            requestPermissionCamera(activity: self)
            return
        }
        if is_denied {
            showPermissionSettingsAlert(activity: self, access_for: "camera")
            return
        }

        imagePicker = UIImagePickerController()
        imagePicker.delegate = self
        imagePicker.sourceType = .camera
        present(imagePicker, animated: true, completion: nil)
    }
    
    @IBAction func library_Click(_ sender: Any) {
        let is_authorized = permissionPhotoLibraryIsAuthorized()
        let is_denied = permissionPhotoLibraryIsDenied()
        if (!is_authorized && !is_denied) {
            requestPermissionPhotoLibrary(activity: self)
            return
        }
        if is_denied {
            showPermissionSettingsAlert(activity: self, access_for: "photo library")
            return
        }

        imagePicker = UIImagePickerController()
        imagePicker.delegate = self
        imagePicker.sourceType = .photoLibrary
        present(imagePicker, animated: true, completion: nil)
    }
    
    @IBAction func edit_Click(_ sender: Any) {
        if self.imageView!.image != nil {
            self.edit(image: self.imageView!.image!)
        } else {
            DispatchQueue.main.async(execute: {
                let alert = UIAlertController(
                    title: setEstateLocale(name: "WARNING"),
                    message: setEstateLocale(name: "NO_SELECTED_IMAGE"),
                    preferredStyle: .alert
                )
                
                alert.addAction(
                    UIAlertAction(
                        title: "OK",
                        style: .default,
                        handler: { action in
                            
                        }
                    )
                )
                self.present(alert, animated: true)
            })
        }
    }
    
    @IBOutlet weak var saveButton: UIButton!
    @IBAction func save(_ sender: Any) {
        if self.imageView?.image == nil {
            DispatchQueue.main.async(execute: {
                let alert = UIAlertController(
                    title: setEstateLocale(name: "WARNING"),
                    message: setEstateLocale(name: "NO_SELECTED_IMAGE"),
                    preferredStyle: .alert
                )
                
                alert.addAction(
                    UIAlertAction(
                        title: "OK",
                        style: .default,
                        handler: { action in
                            
                        }
                    )
                )
                self.present(alert, animated: true)
            })
            return
        }
        
        let width_half = Int(self.imageView!.image!.size.width / 2)
        let height = Int(self.imageView!.image!.size.height)
        if width_half - height > 1 || height - width_half > 1 {
            self.edit(image: (self.imageView!.image)!)
            print("\(width_half) = \(height)")
            return
        }
        
        let nc = NotificationCenter.default
        let dataToSend = [
            "image": self.imageView?.image as Any
            ] as [String : Any]
        nc.post(name: NSNotification.Name(self.BROADCAST), object: nil, userInfo: dataToSend)
        self.performSegueToReturnBack()
    }
    
    @IBOutlet weak var cancelButton: UIButton!
    @IBAction func cancel(_ sender: Any) {
        self.performSegueToReturnBack()
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // РЕЗУЛЬТАТ ВЫБОРА КАРТИНОК (НАЧАЛО)
    // ******************************************
    public func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        let image = info[UIImagePickerController.InfoKey.originalImage] as! UIImage
        
        DispatchQueue.main.async{
            self.imageView?.image = image
            picker.dismiss(animated: true)
            self.edit(image: (self.imageView!.image)!)
        }
        
        /*
        picker.dismiss(animated: true) {
            self.edit(image: (self.imageView!.image)!)
        }
        */
    }
    
    public func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        dismiss(animated: true, completion: nil)
        
        picker.dismiss(animated: true)
    }
    // ******************************************
    // РЕЗУЛЬТАТ ВЫБОРА КАРТИНОК (КОНЕЦ)
    // ******************************************
    
    // ******************************************
    // ОБРЕЗКА КАРТИНОК (НАЧАЛО)
    // ******************************************
    func edit(image: UIImage) {
        let storyboard = UIStoryboard(name: ImageRefinerViewController.storyboardName, bundle: nil)
        
        if let _imageRefiner = storyboard.instantiateViewController(withIdentifier: ImageRefinerViewController.storyboardName) as? ImageRefinerViewController {
            
            _imageRefiner.options = ImageRefinerOptions(
                cropWidth: 1000,
                cropHeight: 500)

            _imageRefiner.delegate = self
            _imageRefiner.image = image
            
            self.present(_imageRefiner, animated: true, completion: nil)
        }
    }

    public func imageUpdated(image: UIImage, thumbnail: UIImage?, scaleFactor: Int) {
        self.imageView?.image = image
        
    }
    
    public func imageCanceled() {
        self.imageView?.image = nil
        self.imageView?.layoutIfNeeded()
    }
    // ******************************************
    // ОБРЕЗКА КАРТИНОК (КОНЕЦ)
    // ******************************************
}
