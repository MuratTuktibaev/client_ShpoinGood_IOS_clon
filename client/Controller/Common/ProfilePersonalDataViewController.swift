//
//  ProfilePersonalDataViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 13.08.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import PanModal

class ProfilePersonalDataLabelCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfilePersonalDataViewController) {
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = field["label"] as? String
            self.nameLabel.text = field["text"] as? String
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: ProfilePersonalDataViewController?
}

class ProfilePersonalDataFieldCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var textField: UITextField!
    @IBAction func textField_Change(_ sender: Any) {
        self.vc?.LIST[self.index]["text"] = self.textField.text
    }
    
    func refreshField(field: [String: Any], index: Int, vc: ProfilePersonalDataViewController) {
            
            DispatchQueue.main.async(execute: {
                setKeyboard(field: self.textField, keyboard: field["keyboard"] as! UIKeyboardType, capitalize: field["capitalize"] as! Bool)
                
                self.headerLabel.text = field["label"] as? String
                
                self.textField.text = field["text"] as? String
                self.textField.attributedPlaceholder = NSAttributedString(string: field["hint"] as! String, attributes: [NSAttributedString.Key.foregroundColor: UIColor.appColorTextDark.withAlphaComponent(0.6)])
                
                let paddingView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.textField.frame.height))
                self.textField.rightView = paddingView
                self.textField.rightViewMode = .always
                self.textField.leftView = paddingView
                self.textField.leftViewMode = .always
                self.textField.layer.cornerRadius = 12
                self.textField.layer.masksToBounds = true
                self.textField.clipsToBounds = true
                
                let nameHint = field["name"] as? String ?? ""
                
                if nameHint == "gender" || nameHint == "children" {
                    if let data = field["data"] as? [String: Any] {
                        self.textField.addTapGesture { [weak self] in
                            self?.vc?.showPan(data: data, selectedKey: data["key"] as? String)
                            
                            self?.vc?.didSelected = { [weak self] selected, key in
                                guard let self = self else { return }
                                self.textField.text = selected
                                self.vc?.LIST[self.index]["text"] = selected
                                self.vc?.LIST[self.index]["key"] = String(key)
                                self.field?["key"] = String(key)
                                
                                DispatchQueue.main.async {
                                    self.vc?.table_view.reloadData()
                                }
                                
                            }
                        }
                    }
                } else if nameHint == "birth_date" {
                    let datePicker = UIDatePicker()
                    datePicker.datePickerMode = .date
                    datePicker.timeZone = TimeZone.current
                    
                    if #available(iOS 13.4, *) {
                        datePicker.preferredDatePickerStyle = .wheels
                    }
                    
                    datePicker.addTarget(self, action: #selector(self.dateChanged(_:)), for: .valueChanged)
                    self.textField.inputView = datePicker
                }
                
                
                self.field = field
                self.index = index
                self.vc = vc
            })
        }
    
    @objc func dateChanged(_ sender: UIDatePicker) {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy"
        self.textField.text = formatter.string(from: sender.date)
        self.vc?.LIST[self.index]["text"] = self.textField.text
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: ProfilePersonalDataViewController?
}

class ProfilePersonalDataVerificationCell: UITableViewCell {
    
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfilePersonalDataViewController) {
        
        DispatchQueue.main.async(execute: {
            if let verification = (field["data"] as! [String: Any])["verification"] as? String {
                let fullText = setLocale(name: "VERIFICATION") + " " + setLocale(name: verification.uppercased())
                let attributedString = NSMutableAttributedString(string: fullText)
                let range = (fullText as NSString).range(of: setLocale(name: verification.uppercased()))
                
                var color: UIColor = UIColor.appColorRed
                switch verification {
                case "passed":
                    color = UIColor.appColorGreen
                case "pending":
                    color = UIColor.appColorYellow
                case "failed":
                    color = UIColor.appColorRed
                default:
                    break
                }
                
                attributedString.addAttributes([
                    NSAttributedString.Key.foregroundColor: color,
                    NSAttributedString.Key.font: UIFont.init(name: "Rubik-Regular", size: 14)!
                ], range: range)
                self.titleLabel.textColor = .appColorTextDark
                
                self.titleLabel.attributedText = attributedString
                
                if verification == "pending" || verification == "passed" {
                    self.backView.isUserInteractionEnabled = true
                    let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.handleTapVerificationPending))
                    self.backView.addGestureRecognizer(tapGesture)
                    return
                }
                self.backView.isUserInteractionEnabled = true
                let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.handleTapVerification))
                self.backView.addGestureRecognizer(tapGesture)
            }
            
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    @objc func handleTapVerification() {
        DispatchQueue.main.async(execute: {
            let verVC = VerificationPageVC()
            verVC.modalPresentationStyle = .fullScreen
            self.vc!.present(verVC, animated: true)
        })
    }
    @objc func handleTapVerificationPending() {
        DispatchQueue.main.async(execute: {
            let verVC = VerificationPagePendingVC(data: self.field!["data"] as! [String: Any])
            verVC.modalPresentationStyle = .fullScreen
            self.vc!.present(verVC, animated: true)
        })
    }
    
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: ProfilePersonalDataViewController?
}

class ProfilePersonalDataViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "ProfilePersonalDataVC"
    
    var IS_SHOWN = false
    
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
        
        DispatchQueue.main.async(execute: {
            // Устанавливаем надписи элементов
            self.setCurrentText()
            
            self.getPersonalData()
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
        
        let profile = Profile()
        let cabinet_token = profile.getCabinetToken()
        if cabinet_token == "" {
            self.backFunction()
            return
        }
        
        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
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
    
    @IBOutlet weak var saveButton: MKButton!
    @IBAction func saveButton_Click(_ sender: Any) {
        GloVar.shared.delay(saveButton.rippleDuration) {
            var error_alert = ""
            
            var name_value = ""
            var email_value = ""
            var birth_date_value = ""
            var gender_value = ""
            var children_value = ""
            
            if self.LIST.count > 0 {
                for i in 0..<self.LIST.count {
                    let fieldName = self.LIST[i]["name"] as? String
                    let fieldText = self.LIST[i]["text"] as? String ?? ""
                    
                    switch fieldName {
                    case "name":
                        name_value = fieldText
                        if name_value.isEmpty {
                            error_alert += "\n- " + setLocale(name: "EMPTY_NAME")
                        }
                        
                    case "email":
                        email_value = fieldText
                        if !email_value.isEmpty {
                            let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
                            let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
                            if !emailPred.evaluate(with: email_value) {
                                error_alert += "\n- " + setLocale(name: "INVALID_EMAIL")
                            }
                        }
                        
                    case "birth_date":
                        birth_date_value = fieldText
                        
                    case "gender":
                        gender_value = self.LIST[i]["key"] as? String ?? ""
                        
                    case "children":
                        children_value = self.LIST[i]["key"] as? String ?? ""
                        
                    default:
                        break
                    }
                }
                
                if !error_alert.isEmpty {
                    error_alert = setLocale(name: "INCOMPLETE_BID") + error_alert
                    self.showErrorAlert(error: error_alert)
                    return
                }
                
                let profile = Profile()
                var params = [String: Any]()
                params["first_name"] = name_value
                params["email"] = email_value
                params["birth_date"] = birth_date_value
                params["gender"] = gender_value != "" ? Int(gender_value) : nil
                params["children"] = children_value != "" ? Int(children_value) : nil
                
                profile.sendProfilePersonalDataFromServer(
                    activity: self,
                    params: params,
                    success: { personal_data in
                        self.showErrorAlert(error: setLocale(name: "ALERT_SAVE_PERSONAL_DATA_COMPLETE"))
                    },
                    error: { error in
                        self.showErrorAlert(error: error)
                    }
                )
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
        self.headerLabel.text = setLocale(name: "PERSONAL_DATA")
        
        self.saveButton.setTitle(setLocale(name: "SAVE"), for: .normal)
    }
    
    var didSelected: ((String, Int) -> ())?
    
    func showPan(data: [String: Any], selectedKey: String?) {
        let vc = ProfileGenderChildrenVC(data: data, selected: selectedKey)
        
        vc.didSelected = { [weak self] selected, data in
            self?.didSelected?(selected["value"] as? String ?? setLocale(name: "NOT_SELECTED"), selected["key"] as? Int ?? 0)
            vc.dismiss(animated: true)
        }
        
        self.presentPanModal(vc)
    }

    func getPersonalData() {
        let profile = Profile()
        profile.getProfilePersonalDataFromServer(
            activity: self,
            params: "",
            success: {personal_data in
                
                var first_name = ""
                if personal_data["first_name"] is NSNull {
                    first_name = ""
                } else {
                    first_name = personal_data["first_name"] as! String
                }
                var email = ""
                if personal_data["email"] is NSNull {
                    email = ""
                } else {
                    email = personal_data["email"] as! String
                }
                
                var birth_date = ""
                if personal_data["birth_date"] is NSNull {
                    birth_date = ""
                } else {
                    birth_date = personal_data["birth_date"] as! String
                }
                
                var gender = ""
                if personal_data["gender"] is NSNull {
                    gender = setLocale(name: "NOT_SELECTED")
                } else {
                    let value = (personal_data["gender"] as! [String: Any])["value"] as? String ?? ""
                    gender = value != "" ? value : setLocale(name: "NOT_SELECTED")
                }
                
                var children = ""
                if personal_data["children"] is NSNull {
                    children = setLocale(name: "NOT_SELECTED")
                } else {
                    let value = (personal_data["children"] as! [String: Any])["value"] as? String ?? ""
                    children = value != "" ? value : setLocale(name: "NOT_SELECTED")
                }
                
                self.LIST = Array<[String: Any]>()
                
                /*
//                if let velosharingData = personal_data["velosharing"] as? [String: Any] {
//                    // Verification
//                    let verification_field = [
//                        "cell": "verification_cell",
//                        "height": CGFloat(116),
//                        "data": velosharingData
//                    ] as [String : Any]
//                    self.LIST.append(verification_field)
//                }
                */
                
                // Имя
                let name_field = [
                    "cell": "text_field_cell",
                    "height": CGFloat(90),
                    "name": "name",
                    "label": setLocale(name: "WHAT_IS_YOUR_NAME"),
                    "text": first_name,
                    "hint": setLocale(name: "NAME"),
                    "keyboard": UIKeyboardType.default,
                    "capitalize": true
                ] as [String : Any]
                self.LIST.append(name_field)

                // Номер телефона
                let phone_field = [
                    "cell": "label_field_cell",
                    "height": CGFloat(90),
                    "name": "section",
                    "label": setLocale(name: "PHONE_NUMBER"),
                    "text": personal_data["phone"] as! String
                ] as [String : Any]
                self.LIST.append(phone_field)
                
                // Email
                let email_field = [
                    "cell": "email_text_field_cell",
                    "height": CGFloat(90),
                    "name": "email",
                    "label": setLocale(name: "EMAIL"),
                    "text": email,
                    "hint": "email",
                    "keyboard": UIKeyboardType.emailAddress,
                    "capitalize": false
                ] as [String : Any]
                self.LIST.append(email_field)
                
                // Birthday
                let birthday_field = [
                    "cell": "birthday_text_field_cell",
                    "height": CGFloat(90),
                    "name": "birth_date",
                    "label": setLocale(name: "BIRTH_DATE"),
                    "text": birth_date,
                    "hint": "birthday",
                    "keyboard": UIKeyboardType.default,
                    "capitalize": false
                ] as [String : Any]
                self.LIST.append(birthday_field)
                
                // Gender
                let gender_field = [
                    "cell": "gender_text_field_cell",
                    "height": CGFloat(90),
                    "name": "gender",
                    "label": setLocale(name: "GENDER"),
                    "text": gender,
                    "hint": "gender",
                    "keyboard": UIKeyboardType.default,
                    "capitalize": false,
                    "data": (personal_data["gender"] as! [String: Any])
                ] as [String : Any]
                self.LIST.append(gender_field)
                
                // Children
                let children_field = [
                    "cell": "children_text_field_cell",
                    "height": CGFloat(90),
                    "name": "children",
                    "label": setLocale(name: "CHILDREN"),
                    "text": children,
                    "hint": "children",
                    "keyboard": UIKeyboardType.default,
                    "capitalize": false,
                    "data": (personal_data["children"] as! [String: Any])
                ] as [String : Any]
                self.LIST.append(children_field)

                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                })
            },
            error: {error in
                self.showErrorAlert(error: error)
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
        case "label_field_cell":
            (cell as! ProfilePersonalDataLabelCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "text_field_cell":
            (cell as! ProfilePersonalDataFieldCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "email_text_field_cell":
            (cell as! ProfilePersonalDataFieldCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "birthday_text_field_cell":
            (cell as! ProfilePersonalDataFieldCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "gender_text_field_cell":
            (cell as! ProfilePersonalDataFieldCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "children_text_field_cell":
            (cell as! ProfilePersonalDataFieldCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "verification_cell":
            (cell as! ProfilePersonalDataVerificationCell).refreshField(field: row, index: indexPath.row, vc: self)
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


class ProfileGenderChildrenVC: UIViewController {
    var data: [String: Any]
    var selected: String?
    
    var optionsArray: [[String: Any]] = []
    
    
    var didSelected: (([String: Any], [String: Any]) -> ())?
    private weak var collectionView: UICollectionView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .appColorWhite
        makeCollectionView()
        
        DispatchQueue.main.async {
            self.collectionView.reloadData()
        }
    }
    
    init(data: [String: Any], selected: String?) {
        self.data = data
        self.selected = selected
        super.init(nibName: nil, bundle: nil)
        
        if let optionsDict = data["options"] as? [String: Any] {
            self.optionsArray = optionsDict
                .compactMap { key, value -> [String: Any]? in
                    guard let intKey = Int(key) else { return nil }
                    return ["key": intKey, "value": value]
                }
                .sorted { ($0["key"] as! Int) < ($1["key"] as! Int) } // Сортировка по ключу
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func makeCollectionView() {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        
        collectionView.backgroundColor = .appColorWhite
        collectionView.register(AddCardsBottomSheetCell.self, forCellWithReuseIdentifier: "AddCardsBottomSheetCell")
        
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.contentInset = .init(top: 0, left: 20, bottom: 20, right: 20)
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.height.equalTo(130)
        }
        
        
        self.collectionView = collectionView
    }
    
}

extension ProfileGenderChildrenVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return optionsArray.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "AddCardsBottomSheetCell", for: indexPath) as! AddCardsBottomSheetCell
        cell.configure(optionsArray[indexPath.item], selected: Int(self.selected ?? String(data["selected"] as? Int ?? 0)))
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        didSelected?(optionsArray[indexPath.item], data)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return .init(width: collectionView.bounds.width - 40, height: 48)
    }
}


extension ProfileGenderChildrenVC: PanModalPresentable {
    var panScrollable: UIScrollView? {
       return nil
    }
    
    
    var allowsDragToDismiss: Bool {
        return true
    }
    
    var cornerRadius: CGFloat {
        return 12
    }
    
    var longFormHeight: PanModalHeight {
        return shortFormHeight
    }
    
    var shortFormHeight: PanModalHeight {
        return .contentHeight(130)
    }
    
    var anchorModalToLongForm: Bool {
        return false
    }
    
    var showDragIndicator: Bool {
        return true
    }
    
    var isHapticFeedbackEnabled: Bool {
        return true
    }
    
}
