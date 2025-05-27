//
//  UnderConstructionViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 22.06.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
 
class UnderConstructionViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "UnderConstructionVC"
    
    var IS_SHOWN = false
    
    @IBOutlet weak var underConstructionTitileLabel: UILabel!
    @IBOutlet weak var underConstructionDescriptionLabel: UILabel!

    @IBOutlet weak var ExitButton: MKButton!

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
            self.underConstructionTitileLabel.text = setLocale(name: "UNDER_CONSTRUCTION_TITLE")
            self.underConstructionDescriptionLabel.text = setLocale(name: "UNDER_CONSTRUCTION_DESCRIPTION")
            
            self.ExitButton.setTitle(setLocale(name: "UNDER_CONSTRUCTION_EXIT"), for: .normal)
        })
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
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
    // КНОПКИ (НАЧАЛО)
    // ******************************************
    @IBAction func ExitButton_Click(_ sender: Any) {
        exit(0)
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    // ******************************************
    // СПИСОК (КОНЕЦ)
    // ******************************************
}

/*

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD

class UnderConstructionViewController: UIViewController {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "UnderConstructionVC"
    
    var IS_SHOWN = false
    
    private let underConstructionTitileLabel: UILabel = {
        let label = UILabel()
        label.contentMode = .left
        label.text = "Label Label Label Label Label Label Label Label"
        label.textAlignment = .center
        label.lineBreakMode = .byTruncatingTail
        label.numberOfLines = 0
        label.baselineAdjustment = .alignBaselines
        label.adjustsFontSizeToFitWidth = false
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 20)
        label.textColor = UIColor(named: "AppColorTextDark")
        return label
    }()

    private let underConstructionDescriptionLabel: UILabel = {
        let label = UILabel()
        label.contentMode = .left
        label.text = " Label Label Label Label Label Label Label Label Label Label Label Label Label Label Label Label Label Label Label Label"
        label.textAlignment = .center
        label.lineBreakMode = .byTruncatingTail
        label.numberOfLines = 0
        label.baselineAdjustment = .alignBaselines
        label.adjustsFontSizeToFitWidth = false
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 14)
        label.textColor = UIColor(named: "AppColorTextMiddle")
        return label
    }()


    private let ExitButton: MKButton = {
        let button = MKButton()
        button.contentMode = .scaleToFill
        button.contentHorizontalAlignment = .center
        button.contentVerticalAlignment = .center
        button.translatesAutoresizingMaskIntoConstraints = false
        button.backgroundColor = UIColor(named: "AppColorPurple")
        button.tintColor = UIColor(named: "AppColorWhite")
        button.setTitle("", for: .normal)
        button.configuration = .plain()
        button.setTitle("", for: .normal)
        button.cornerRadius = 12
        button.elevation = 2
        button.rippleLayerColor = UIColor(named: "AppRippleColor")!
        button.addTarget(self, action: #selector(ExitButton_Click), for: .touchUpInside)
        return button
    }()
    
    // MARK: - Additional UI Elements
    private let imageView__2N4_oA_vyE: UIImageView = {
        let imageView = UIImageView()
        imageView.clipsToBounds = true
        imageView.contentMode = .scaleAspectFit
        imageView.image = UIImage(named: "under_construction_image.png")
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let imageView__UeD_fH_pWR: UIImageView = {
        let imageView = UIImageView()
        imageView.clipsToBounds = true
        imageView.contentMode = .scaleAspectFit
        imageView.image = UIImage(named: "logo.jpg")
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let refreshButton: MKButton = {
        let button = MKButton()
        button.hidden = true
        button.contentMode = .scaleToFill
        button.contentHorizontalAlignment = .center
        button.contentVerticalAlignment = .center
        button.translatesAutoresizingMaskIntoConstraints = false
        button.backgroundColor = UIColor(named: "AppColorPurple")
        button.tintColor = UIColor(named: "AppColorWhite")
        button.setTitle("", for: .normal)
        button.configuration = .plain()
        button.setTitle("", for: .normal)
        button.cornerRadius = 12
        button.elevation = 2
        button.rippleLayerColor = UIColor(named: "AppRippleColor")!
        button.addTarget(self, action: #selector(refreshButton_Click), for: .touchUpInside)
        return button
    }()
    
    private let view__Mhe_jH_OGe: UIView = {
        let view = UIView()
        view.contentMode = .scaleToFill
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor(named: "AppClearColor")
        return view
    }()
    
    private let imageView__ayJ_gj_Qrn: UIImageView = {
        let imageView = UIImageView()
        imageView.clipsToBounds = true
        imageView.contentMode = .scaleAspectFit
        imageView.image = UIImage(named: "welcome_image.png")
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let view__HTK_FM_4i3: UIView = {
        let view = UIView()
        view.isHidden = true
        view.contentMode = .scaleToFill
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor(named: "AppColorWhite")
        return view
    }()
    
    private let welcomeTitleLabel: UILabel = {
        let label = UILabel()
        label.contentMode = .left
        label.text = " "
        label.textAlignment = .center
        label.lineBreakMode = .byTruncatingTail
        label.numberOfLines = 0
        label.baselineAdjustment = .alignBaselines
        label.adjustsFontSizeToFitWidth = false
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 20)
        label.textColor = UIColor(named: "AppColorTextDark")
        return label
    }()
    
    private let welcomeDescriptionLabel: UILabel = {
        let label = UILabel()
        label.contentMode = .left
        label.text = " "
        label.textAlignment = .center
        label.lineBreakMode = .byTruncatingTail
        label.numberOfLines = 0
        label.baselineAdjustment = .alignBaselines
        label.adjustsFontSizeToFitWidth = false
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 14)
        label.textColor = UIColor(named: "AppColorTextMiddle")
        return label
    }()
    
    private let selectLanguageButton: MKButton = {
        let button = MKButton()
        button.contentMode = .scaleToFill
        button.contentHorizontalAlignment = .center
        button.contentVerticalAlignment = .center
        button.translatesAutoresizingMaskIntoConstraints = false
        button.backgroundColor = UIColor(named: "AppColorWhite")
        button.tintColor = UIColor(named: "AppColorTextDark")
        button.setTitle("", for: .normal)
        button.configuration = .plain()
        button.setTitle("", for: .normal)
        button.cornerRadius = 12
        button.elevation = 2
        button.rippleLayerColor = UIColor(named: "AppRippleColor")!
        button.addTarget(self, action: #selector(selectLanguageButton_Click), for: .touchUpInside)
        return button
    }()
    
    private let selectCountryButton: MKButton = {
        let button = MKButton()
        button.contentMode = .scaleToFill
        button.contentHorizontalAlignment = .center
        button.contentVerticalAlignment = .center
        button.translatesAutoresizingMaskIntoConstraints = false
        button.backgroundColor = UIColor(named: "AppColorPurple")
        button.tintColor = UIColor(named: "AppColorWhite")
        button.setTitle("", for: .normal)
        button.configuration = .plain()
        button.setTitle("", for: .normal)
        button.cornerRadius = 12
        button.elevation = 2
        button.rippleLayerColor = UIColor(named: "AppRippleColor")!
        button.addTarget(self, action: #selector(selectCountryButton_Click), for: .touchUpInside)
        return button
    }()
    
    private let selectAddressButton: MKButton = {
        let button = MKButton()
        button.contentMode = .scaleToFill
        button.contentHorizontalAlignment = .center
        button.contentVerticalAlignment = .center
        button.translatesAutoresizingMaskIntoConstraints = false
        button.backgroundColor = UIColor(named: "AppColorPurple")
        button.tintColor = UIColor(named: "AppColorWhite")
        button.setTitle("", for: .normal)
        button.configuration = .plain()
        button.setTitle("", for: .normal)
        button.cornerRadius = 12
        button.elevation = 2
        button.rippleLayerColor = UIColor(named: "AppRippleColor")!
        button.addTarget(self, action: #selector(selectAddressButton_Click), for: .touchUpInside)
        return button
    }()
    
    private let topFlagImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.clipsToBounds = true
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let topFlagNameLabel: UILabel = {
        let label = UILabel()
        label.contentMode = .left
        label.text = "Label"
        label.textAlignment = .natural
        label.lineBreakMode = .byTruncatingTail
        label.baselineAdjustment = .alignBaselines
        label.adjustsFontSizeToFitWidth = false
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 14)
        label.textColor = UIColor(named: "AppColorTextDark")
        return label
    }()
    
    private let view__lMl_3k_BrS: UIView = {
        let view = UIView()
        view.contentMode = .scaleToFill
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor(named: "AppColorGrey")
        view.layer.cornerRadius = 12
        view.layer.borderColor = UIColor(cgColor: CGColor(genericGrayGamma2_2Gray: 0.66666666666666663, alpha: 1))
        view.layer.borderWidth = 0.5
        return view
    }()
    
    private let langImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.clipsToBounds = true
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let langNameLabel: UILabel = {
        let label = UILabel()
        label.contentMode = .left
        label.text = "Label"
        label.textAlignment = .natural
        label.lineBreakMode = .byTruncatingTail
        label.baselineAdjustment = .alignBaselines
        label.adjustsFontSizeToFitWidth = false
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 12)
        label.textColor = UIColor(named: "AppColorTextDark")
        return label
    }()
    
    private let imageView__2Cn_YN_kSq: UIImageView = {
        let imageView = UIImageView()
        imageView.clipsToBounds = true
        imageView.contentMode = .scaleAspectFit
        imageView.image = UIImage(named: "icon_call_black.png")
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let callOperatorButton: MKButton = {
        let button = MKButton()
        button.contentMode = .scaleToFill
        button.contentHorizontalAlignment = .center
        button.contentVerticalAlignment = .center
        button.translatesAutoresizingMaskIntoConstraints = false
        button.backgroundColor = UIColor(named: "AppClearColor")
        button.tintColor = UIColor(named: "AppClearColor")
        button.setTitle("", for: .normal)
        button.configuration = .plain()
        button.setTitle("", for: .normal)
        button.cornerRadius = 12
        button.rippleLayerColor = UIColor(named: "AppRippleColor")!
        button.elevation = 2
        button.addTarget(self, action: #selector(callOperatorButton_Click), for: .touchUpInside)
        return button
    }()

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
            self.underConstructionTitileLabel.text = setLocale(name: "UNDER_CONSTRUCTION_TITLE")
            self.underConstructionDescriptionLabel.text = setLocale(name: "UNDER_CONSTRUCTION_DESCRIPTION")
            
            self.ExitButton.setTitle(setLocale(name: "UNDER_CONSTRUCTION_EXIT"), for: .normal)
        })
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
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
    // КНОПКИ (НАЧАЛО)
    // ******************************************
    @objc func ExitButton_Click(_ sender: Any) {
        exit(0)
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    // ******************************************
    // СПИСОК (КОНЕЦ)
    // ******************************************
}

// TODO: Dont forget to add setupViews func in init, viewDidLoad
// TODO: Incase any indentation error, use shortcut Cmd A + Ctrl I to fix
extension UnderConstructionViewController {
    func setupGeneratedViews() {
        view.backgroundColor = UIColor(named: "AppColorWhite")
        
        addSubViews()
        setupConstraints()
    }

    func addSubViews() {
        view.addSubview(underConstructionTitileLabel)
        view.addSubview(underConstructionDescriptionLabel)
        view.addSubview(ExitButton)
        view.addSubview(imageView__2N4_oA_vyE)
        view__eot_8Y_WHJ.addSubview(imageView__UeD_fH_pWR)
        view__eot_8Y_WHJ.addSubview(refreshButton)
        view__DTf_IW_pdD.addSubview(view__Mhe_jH_OGe)
        view__DTf_IW_pdD.addSubview(imageView__ayJ_gj_Qrn)
        view__DTf_IW_pdD.addSubview(view__HTK_FM_4i3)
        view__DTf_IW_pdD.addSubview(welcomeTitleLabel)
        view__DTf_IW_pdD.addSubview(welcomeDescriptionLabel)
        view__DTf_IW_pdD.addSubview(selectLanguageButton)
        view__DTf_IW_pdD.addSubview(selectCountryButton)
        view__DTf_IW_pdD.addSubview(selectAddressButton)
        view__Mhe_jH_OGe.addSubview(topFlagImageView)
        view__Mhe_jH_OGe.addSubview(topFlagNameLabel)
        view__Mhe_jH_OGe.addSubview(view__lMl_3k_BrS)
        view__lMl_3k_BrS.addSubview(langImageView)
        view__lMl_3k_BrS.addSubview(langNameLabel)
        view__HTK_FM_4i3.addSubview(imageView__2Cn_YN_kSq)
        view__HTK_FM_4i3.addSubview(callOperatorButton)
        
    }

    func setupConstraints() {
        NSLayoutConstraint.activate([
            ExitButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -50),
            ExitButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 40),
            ExitButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -40),
            ExitButton.heightAnchor.constraint(equalToConstant: 44),
        
            imageView__2N4_oA_vyE.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 80),
            imageView__2N4_oA_vyE.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            imageView__2N4_oA_vyE.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            imageView__2N4_oA_vyE.heightAnchor.constraint(equalToConstant: 200),
        
            underConstructionDescriptionLabel.topAnchor.constraint(equalTo: underConstructionTitileLabel.bottomAnchor, constant: 4),
            underConstructionDescriptionLabel.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            underConstructionDescriptionLabel.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
        
            underConstructionTitileLabel.topAnchor.constraint(equalTo: imageView__2N4_oA_vyE.bottomAnchor, constant: 8),
            underConstructionTitileLabel.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            underConstructionTitileLabel.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
        
            refreshButton.topAnchor.constraint(equalTo: imageView__UeD_fH_pWR.bottomAnchor, constant: -100),
            refreshButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 50),
            refreshButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -50),
            refreshButton.centerXAnchor.constraint(equalTo: view__eot_8Y_WHJ.centerXAnchor),
            refreshButton.heightAnchor.constraint(equalToConstant: 44),
        
            imageView__UeD_fH_pWR.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            imageView__UeD_fH_pWR.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            imageView__UeD_fH_pWR.centerXAnchor.constraint(equalTo: view__eot_8Y_WHJ.centerXAnchor),
            imageView__UeD_fH_pWR.centerYAnchor.constraint(equalTo: view__eot_8Y_WHJ.centerYAnchor),
        
            topFlagImageView.topAnchor.constraint(equalTo: view__Mhe_jH_OGe.topAnchor, constant: 16),
            topFlagImageView.bottomAnchor.constraint(equalTo: view__Mhe_jH_OGe.bottomAnchor, constant: -16),
            topFlagImageView.leadingAnchor.constraint(equalTo: view__Mhe_jH_OGe.leadingAnchor, constant: 20),
            topFlagImageView.widthAnchor.constraint(equalToConstant: 24),
            topFlagImageView.heightAnchor.constraint(equalToConstant: 24),
        
            langImageView.topAnchor.constraint(equalTo: view__lMl_3k_BrS.topAnchor, constant: 8),
            langImageView.bottomAnchor.constraint(equalTo: view__lMl_3k_BrS.bottomAnchor, constant: -8),
            langImageView.leadingAnchor.constraint(equalTo: view__lMl_3k_BrS.leadingAnchor, constant: 8),
            langImageView.centerYAnchor.constraint(equalTo: view__lMl_3k_BrS.centerYAnchor),
            langImageView.widthAnchor.constraint(equalToConstant: 16),
            langImageView.heightAnchor.constraint(equalToConstant: 16),
        
            view__lMl_3k_BrS.topAnchor.constraint(equalTo: view__Mhe_jH_OGe.topAnchor, constant: 12),
            view__lMl_3k_BrS.bottomAnchor.constraint(equalTo: view__Mhe_jH_OGe.bottomAnchor, constant: -12),
            view__lMl_3k_BrS.trailingAnchor.constraint(equalTo: view__Mhe_jH_OGe.trailingAnchor, constant: -16),
            view__lMl_3k_BrS.centerYAnchor.constraint(equalTo: view__Mhe_jH_OGe.centerYAnchor),
            view__lMl_3k_BrS.heightAnchor.constraint(equalToConstant: 32),
        
            langNameLabel.leadingAnchor.constraint(equalTo: langImageView.trailingAnchor, constant: 4),
            langNameLabel.trailingAnchor.constraint(equalTo: view__lMl_3k_BrS.trailingAnchor, constant: -8),
            langNameLabel.centerYAnchor.constraint(equalTo: view__lMl_3k_BrS.centerYAnchor),
        
            view__Mhe_jH_OGe.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            view__Mhe_jH_OGe.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            view__Mhe_jH_OGe.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            view__Mhe_jH_OGe.heightAnchor.constraint(equalToConstant: 56),
        
            topFlagNameLabel.leadingAnchor.constraint(equalTo: topFlagImageView.trailingAnchor, constant: 8),
            topFlagNameLabel.centerYAnchor.constraint(equalTo: view__Mhe_jH_OGe.centerYAnchor),
        
            imageView__ayJ_gj_Qrn.topAnchor.constraint(equalTo: view__Mhe_jH_OGe.bottomAnchor),
            imageView__ayJ_gj_Qrn.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            imageView__ayJ_gj_Qrn.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            imageView__ayJ_gj_Qrn.heightAnchor.constraint(equalToConstant: 200),
        
            view__HTK_FM_4i3.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 50),
            view__HTK_FM_4i3.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            view__HTK_FM_4i3.widthAnchor.constraint(equalToConstant: 50),
            view__HTK_FM_4i3.heightAnchor.constraint(equalToConstant: 50),
        
            callOperatorButton.topAnchor.constraint(equalTo: view__HTK_FM_4i3.topAnchor),
            callOperatorButton.bottomAnchor.constraint(equalTo: view__HTK_FM_4i3.bottomAnchor),
            callOperatorButton.leadingAnchor.constraint(equalTo: view__HTK_FM_4i3.leadingAnchor),
            callOperatorButton.trailingAnchor.constraint(equalTo: view__HTK_FM_4i3.trailingAnchor),
        
            imageView__2Cn_YN_kSq.topAnchor.constraint(equalTo: view__HTK_FM_4i3.topAnchor, constant: 10),
            imageView__2Cn_YN_kSq.bottomAnchor.constraint(equalTo: view__HTK_FM_4i3.bottomAnchor, constant: -10),
            imageView__2Cn_YN_kSq.leadingAnchor.constraint(equalTo: view__HTK_FM_4i3.leadingAnchor, constant: 10),
            imageView__2Cn_YN_kSq.trailingAnchor.constraint(equalTo: view__HTK_FM_4i3.trailingAnchor, constant: -10),
        
            selectLanguageButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            selectLanguageButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            selectLanguageButton.heightAnchor.constraint(equalToConstant: 51),
        
            selectCountryButton.topAnchor.constraint(equalTo: selectLanguageButton.bottomAnchor, constant: 16),
            selectCountryButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -83),
            selectCountryButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            selectCountryButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            selectCountryButton.heightAnchor.constraint(equalToConstant: 51),
        
            selectAddressButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            selectAddressButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            selectAddressButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            selectAddressButton.heightAnchor.constraint(equalToConstant: 51),
        
            welcomeDescriptionLabel.topAnchor.constraint(equalTo: welcomeTitleLabel.bottomAnchor, constant: 8),
            welcomeDescriptionLabel.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            welcomeDescriptionLabel.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
        
            welcomeTitleLabel.topAnchor.constraint(equalTo: imageView__ayJ_gj_Qrn.bottomAnchor, constant: 16),
            welcomeTitleLabel.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            welcomeTitleLabel.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
        
        ])
        
    }
}
*/
