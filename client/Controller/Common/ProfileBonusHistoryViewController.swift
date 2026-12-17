//
//  ProfileBonusHistoryViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 22.02.2023.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import SnapKit

class ProfileBonusHistoryDateCell: UITableViewCell {
    let valueLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupUI()
    }
    
    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .white
        contentView.backgroundColor = .white
        
        valueLabel.font = UIFont(name: "Rubik-Regular", size: 14) ?? .systemFont(ofSize: 14)
        valueLabel.textColor = COLOR_APP_TEXT_MIDDLE
        contentView.addSubview(valueLabel)
        valueLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(20)
            make.top.equalToSuperview().offset(18)
            make.bottom.equalToSuperview().offset(-8)
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileBonusHistoryViewController) {
        self.field = field
        self.index = index
        self.vc = vc
        
        let text = (field["value"] as? String) ?? (field["date"] as? String) ?? ""
        valueLabel.text = text
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileBonusHistoryViewController?
}

class ProfileBonusHistoryEarnedCell: UITableViewCell {
    let nameLabel = UILabel()
    let descLabel = UILabel()
    let valueLabel = UILabel()
    let coinImageView = UIImageView()
    let separatorView = UIView()
    private let textStackView = UIStackView()
    private let rightStackView = UIStackView()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupUI()
    }
    
    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .white
        contentView.backgroundColor = .white
        
        // Right side: value + coin
        coinImageView.image = UIImage(named: "icon_coin")
        coinImageView.contentMode = .scaleAspectFit
        coinImageView.snp.makeConstraints { make in
            make.width.height.equalTo(16)
        }
        
        valueLabel.font = UIFont(name: "Rubik-Medium", size: 15) ?? .systemFont(ofSize: 15, weight: .medium)
        valueLabel.textColor = COLOR_APP_GREEN
        valueLabel.textAlignment = .right
        
        rightStackView.axis = .horizontal
        rightStackView.spacing = 6
        rightStackView.alignment = .center
        rightStackView.distribution = .fill
        rightStackView.addArrangedSubview(valueLabel)
        rightStackView.addArrangedSubview(coinImageView)
        
        contentView.addSubview(rightStackView)
        rightStackView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(20)
            make.centerY.equalToSuperview()
        }
        rightStackView.setContentHuggingPriority(.required, for: .horizontal)
        rightStackView.setContentCompressionResistancePriority(.required, for: .horizontal)
        valueLabel.setContentHuggingPriority(.required, for: .horizontal)
        valueLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        // Left side: title + subtitle
        nameLabel.font = UIFont(name: "Rubik-Medium", size: 15) ?? .systemFont(ofSize: 15, weight: .medium)
        nameLabel.textColor = COLOR_APP_TEXT_DARK
        nameLabel.numberOfLines = 0
        
        descLabel.font = UIFont(name: "Rubik-Regular", size: 13) ?? .systemFont(ofSize: 13)
        descLabel.textColor = COLOR_APP_TEXT_MIDDLE
        descLabel.numberOfLines = 0
        
        textStackView.axis = .vertical
        textStackView.spacing = 4
        textStackView.alignment = .leading
        textStackView.distribution = .fill
        textStackView.addArrangedSubview(nameLabel)
        textStackView.addArrangedSubview(descLabel)
        
        contentView.addSubview(textStackView)
        textStackView.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(20)
            make.top.equalToSuperview().offset(14)
            make.bottom.equalToSuperview().offset(-14)
            make.trailing.lessThanOrEqualTo(rightStackView.snp.leading).offset(-12)
        }
        
        // Bottom separator (0.5pt, #EBEDF0)
        separatorView.backgroundColor = UIColor(hexString: "#EBEDF0")
        contentView.addSubview(separatorView)
        separatorView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(20)
            make.bottom.equalToSuperview()
            make.height.equalTo(0.5)
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileBonusHistoryViewController) {
        self.field = field
        self.index = index
        self.vc = vc
        
        let name = (field["name"] as? String) ?? ""
        let desc = (field["desc"] as? String) ?? ""
        let val = (field["value"] as? String) ?? ""
        
        nameLabel.text = name
        if desc.isEmpty {
            descLabel.isHidden = true
            descLabel.text = nil
        } else {
            descLabel.isHidden = false
            descLabel.text = desc
        }
        valueLabel.text = val
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileBonusHistoryViewController?
}

class ProfileBonusHistorySpentCell: UITableViewCell {
    let nameLabel = UILabel()
    let descLabel = UILabel()
    let valueLabel = UILabel()
    let coinImageView = UIImageView()
    let separatorView = UIView()
    private let textStackView = UIStackView()
    private let rightStackView = UIStackView()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupUI()
    }
    
    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .white
        contentView.backgroundColor = .white
        
        // Right side: value + coin
        coinImageView.image = UIImage(named: "icon_coin")
        coinImageView.contentMode = .scaleAspectFit
        coinImageView.snp.makeConstraints { make in
            make.width.height.equalTo(16)
        }
        
        valueLabel.font = UIFont(name: "Rubik-Medium", size: 15) ?? .systemFont(ofSize: 15, weight: .medium)
        valueLabel.textColor = UIColor(hexString: "#FD0000", alpha: 1)
        valueLabel.textAlignment = .right
        
        rightStackView.axis = .horizontal
        rightStackView.spacing = 6
        rightStackView.alignment = .center
        rightStackView.distribution = .fill
        rightStackView.addArrangedSubview(valueLabel)
        rightStackView.addArrangedSubview(coinImageView)
        
        contentView.addSubview(rightStackView)
        rightStackView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(20)
            make.centerY.equalToSuperview()
        }
        rightStackView.setContentHuggingPriority(.required, for: .horizontal)
        rightStackView.setContentCompressionResistancePriority(.required, for: .horizontal)
        valueLabel.setContentHuggingPriority(.required, for: .horizontal)
        valueLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        // Left side: title + subtitle
        nameLabel.font = UIFont(name: "Rubik-Medium", size: 15) ?? .systemFont(ofSize: 15, weight: .medium)
        nameLabel.textColor = COLOR_APP_TEXT_DARK
        nameLabel.numberOfLines = 0
        
        descLabel.font = UIFont(name: "Rubik-Regular", size: 13) ?? .systemFont(ofSize: 13)
        descLabel.textColor = COLOR_APP_TEXT_MIDDLE
        descLabel.numberOfLines = 0
        
        textStackView.axis = .vertical
        textStackView.spacing = 4
        textStackView.alignment = .leading
        textStackView.distribution = .fill
        textStackView.addArrangedSubview(nameLabel)
        textStackView.addArrangedSubview(descLabel)
        
        contentView.addSubview(textStackView)
        textStackView.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(20)
            make.top.equalToSuperview().offset(14)
            make.bottom.equalToSuperview().offset(-14)
            make.trailing.lessThanOrEqualTo(rightStackView.snp.leading).offset(-12)
        }
        
        // Bottom separator (0.5pt, #EBEDF0)
        separatorView.backgroundColor = UIColor(hexString: "#EBEDF0")
        contentView.addSubview(separatorView)
        separatorView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(20)
            make.bottom.equalToSuperview()
            make.height.equalTo(0.5)
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileBonusHistoryViewController) {
        self.field = field
        self.index = index
        self.vc = vc
        
        let name = (field["name"] as? String) ?? ""
        let desc = (field["desc"] as? String) ?? ""
        let val = (field["value"] as? String) ?? ""
        
        nameLabel.text = name
        if desc.isEmpty {
            descLabel.isHidden = true
            descLabel.text = nil
        } else {
            descLabel.isHidden = false
            descLabel.text = desc
        }
        valueLabel.text = val
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileBonusHistoryViewController?
}

class ProfileBonusHistoryViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "ProfileBonusHistoryVC"
    
    var IS_SHOWN = false
    
    @IBOutlet weak var headerLabel: UILabel!
    
    @IBOutlet weak var availableHeaderLabel: UILabel!
    @IBOutlet weak var availableValueLabel: UILabel!
    
    @IBOutlet weak var periodHeaderLabel: UILabel!
    @IBOutlet weak var periodValueLabel: UILabel!
    
    @IBOutlet weak var balanceBackView: UIView!
    @IBOutlet weak var balanceHeaderLabel: UILabel!
    @IBOutlet weak var balabceValueLabel: UILabel!
    
    @IBOutlet weak var selectPeriodBackView: UIView!
    @IBOutlet weak var selectPeriodHeaderLabel: UILabel!
    @IBOutlet weak var selectPeriodBeginValueLabel: UILabel!
    @IBOutlet weak var selectPeriodEndValueLabel: UILabel!
    
    @IBOutlet weak var backButton: MKButton!
    @IBOutlet weak var periodSelectButton: MKButton!
    @IBOutlet weak var selectPeriodBeginButton: MKButton!
    @IBOutlet weak var selectPeriodEndButton: MKButton!
    @IBOutlet weak var selectPeriodCancelButton: UIButton!
    @IBOutlet weak var selectPeriodSelectButton: UIButton!
    @IBOutlet weak var table_view: UITableView!
    
    var LIST = Array<[String: Any]>()
    
    var date_from = ""
    var date_to = ""
    
    var datePicker = UIDatePicker()
    var toolBar = UIToolbar()
    var toolBarLabel: UIBarButtonItem!
    
    // MARK: - Custom Warning Alert Modal
    private let alertOverlayView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        view.isHidden = true
        return view
    }()

    private let alertCardView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 16
        view.clipsToBounds = true
        return view
    }()

    private let alertTitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: "Rubik-Medium", size: 16) ?? .systemFont(ofSize: 16, weight: .medium)
        label.textColor = COLOR_APP_TEXT_DARK
        return label
    }()

    private let alertMessageLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: "Rubik-Regular", size: 14) ?? .systemFont(ofSize: 14)
        label.textColor = COLOR_APP_TEXT_MIDDLE
        label.numberOfLines = 0
        return label
    }()

    private let alertOkButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Ок", for: .normal)
        button.setTitleColor(.appColorPurple, for: .normal)
        button.titleLabel?.font = UIFont(name: "Rubik-Medium", size: 15) ?? .systemFont(ofSize: 15, weight: .medium)
        return button
    }()
    
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (НАЧАЛО)
    // ******************************************
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if #available(iOS 13.0, *) {
            self.overrideUserInterfaceStyle = .light
            self.view.overrideUserInterfaceStyle = .light
        }
        
        GloVar.shared.CUR_ACTIVITY = ACTIVITY_NAME
    
        // Скрываем клавиатуру при нажатии на любое место
        self.hideKeyboardWhenTappedAround()

        // BROADCAST
        self.registerBroadcast()
        
        setupTopUI()
        setupSelectPeriodModal()
        setupCustomAlert()
        
        DispatchQueue.main.async {
            self.setCurrentText()
            self.selectPeriodBackView.isHidden = true
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if GloVar.shared.go_to_main_from_basket {
            self.backFunction()
            return
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        self.refreshBonusHistory()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        super.viewWillDisappear(animated)
        self.toolBar.removeFromSuperview()
        self.datePicker.removeFromSuperview()
    }
    
    // ******************************************
    // НАСТРОЙКА UI
    // ******************************************
    private func setupTopUI() {
        view.backgroundColor = .white
        
        headerLabel.text = setLocale(name: "HISTORY")
        headerLabel.font = UIFont(name: "Rubik-Medium", size: 20) ?? .systemFont(ofSize: 20, weight: .medium)
        headerLabel.textColor = COLOR_APP_TEXT_DARK
        
        availableHeaderLabel.text = setLocale(name: "AVAILABLE")
        availableHeaderLabel.font = UIFont(name: "Rubik-Medium", size: 16) ?? .systemFont(ofSize: 16, weight: .medium)
        availableHeaderLabel.textColor = COLOR_APP_TEXT_DARK
        
        availableValueLabel.font = UIFont(name: "Rubik-Medium", size: 16) ?? .systemFont(ofSize: 16, weight: .medium)
        availableValueLabel.textColor = COLOR_APP_TEXT_DARK
        
        periodHeaderLabel.text = setLocale(name: "PERIOD")
        periodHeaderLabel.font = UIFont(name: "Rubik-Medium", size: 16) ?? .systemFont(ofSize: 16, weight: .medium)
        periodHeaderLabel.textColor = COLOR_APP_TEXT_DARK
        
        periodValueLabel.font = UIFont(name: "Rubik-Regular", size: 13) ?? .systemFont(ofSize: 13)
        periodValueLabel.text = setLocale(name: "SELECT_PERIOD")
        periodValueLabel.textColor = COLOR_APP_TEXT_MIDDLE
        
        // Remove balanceBackView as it's not present in the new design
        balanceBackView?.isHidden = true
        balanceBackView?.removeFromSuperview()
        
        // Add separator under period container
        if let periodContainer = periodHeaderLabel.superview {
            let separator = UIView()
            separator.backgroundColor = UIColor(hexString: "#EBEDF0")
            periodContainer.superview?.addSubview(separator)
            separator.snp.makeConstraints { make in
                make.leading.trailing.equalToSuperview().inset(20)
                make.top.equalTo(periodContainer.snp.bottom)
                make.height.equalTo(0.5)
            }
            
            table_view.snp.remakeConstraints { make in
                make.top.equalTo(separator.snp.bottom)
                make.leading.trailing.bottom.equalToSuperview()
            }
        }
        
        table_view.backgroundColor = .white
        table_view.separatorStyle = .none
        table_view.estimatedRowHeight = 64
        table_view.rowHeight = UITableView.automaticDimension
        table_view.register(ProfileBonusHistoryDateCell.self, forCellReuseIdentifier: "date_cell")
        table_view.register(ProfileBonusHistoryEarnedCell.self, forCellReuseIdentifier: "earned_cell")
        table_view.register(ProfileBonusHistorySpentCell.self, forCellReuseIdentifier: "spent_cell")
    }
    
    private func setupSelectPeriodModal() {
        if #available(iOS 13.0, *) {
            selectPeriodBackView.overrideUserInterfaceStyle = .light
        }
        selectPeriodBackView.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        
        if let card = selectPeriodHeaderLabel.superview {
            card.layer.cornerRadius = 16
            card.clipsToBounds = true
            card.backgroundColor = .white
            card.addGestureRecognizer(UITapGestureRecognizer(target: nil, action: nil))
        }
        
        selectPeriodHeaderLabel.font = UIFont(name: "Rubik-Medium", size: 18) ?? .systemFont(ofSize: 18, weight: .medium)
        selectPeriodHeaderLabel.textColor = COLOR_APP_TEXT_DARK
        
        if let field1 = selectPeriodBeginValueLabel.superview {
            field1.layer.cornerRadius = 12
            field1.layer.borderWidth = 1
            field1.layer.borderColor = UIColor(hexString: "#EBEDF0").cgColor
            field1.backgroundColor = .white
        }
        
        selectPeriodBeginValueLabel.font = UIFont(name: "Rubik-Regular", size: 14) ?? .systemFont(ofSize: 14)
        selectPeriodBeginValueLabel.textColor = COLOR_APP_TEXT_MIDDLE
        
        if let field2 = selectPeriodEndValueLabel.superview {
            field2.layer.cornerRadius = 12
            field2.layer.borderWidth = 1
            field2.layer.borderColor = UIColor(hexString: "#EBEDF0").cgColor
            field2.backgroundColor = .white
        }
        
        selectPeriodEndValueLabel.font = UIFont(name: "Rubik-Regular", size: 14) ?? .systemFont(ofSize: 14)
        selectPeriodEndValueLabel.textColor = COLOR_APP_TEXT_MIDDLE
        
        selectPeriodCancelButton.setTitleColor(.appColorPurple, for: .normal)
        selectPeriodCancelButton.titleLabel?.font = UIFont(name: "Rubik-Medium", size: 15) ?? .systemFont(ofSize: 15, weight: .medium)
        selectPeriodSelectButton.setTitleColor(.appColorPurple, for: .normal)
        selectPeriodSelectButton.titleLabel?.font = UIFont(name: "Rubik-Medium", size: 15) ?? .systemFont(ofSize: 15, weight: .medium)
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(onModalOutsideTapped))
        selectPeriodBackView.addGestureRecognizer(tap)
    }

    @objc private func onModalOutsideTapped() {
        DispatchQueue.main.async {
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
            self.selectPeriodBackView.isHidden = true
        }
    }
    
    private func setupCustomAlert() {
        if #available(iOS 13.0, *) {
            alertOverlayView.overrideUserInterfaceStyle = .light
            alertCardView.overrideUserInterfaceStyle = .light
        }
        view.addSubview(alertOverlayView)
        alertOverlayView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        alertOverlayView.addSubview(alertCardView)
        alertCardView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(24)
            make.centerY.equalToSuperview()
        }
        
        alertCardView.addSubview(alertTitleLabel)
        alertTitleLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(20)
            make.top.equalToSuperview().offset(20)
        }
        
        alertCardView.addSubview(alertMessageLabel)
        alertMessageLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(20)
            make.top.equalTo(alertTitleLabel.snp.bottom).offset(12)
        }
        
        alertCardView.addSubview(alertOkButton)
        alertOkButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(20)
            make.top.equalTo(alertMessageLabel.snp.bottom).offset(20)
            make.bottom.equalToSuperview().offset(-16)
        }
        alertOkButton.addTarget(self, action: #selector(onAlertOkClicked), for: .touchUpInside)
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(onAlertOkClicked))
        alertOverlayView.addGestureRecognizer(tap)
        alertCardView.addGestureRecognizer(UITapGestureRecognizer(target: nil, action: nil))
    }

    @objc private func onAlertOkClicked() {
        DispatchQueue.main.async {
            UIView.animate(withDuration: 0.2, animations: {
                self.alertOverlayView.alpha = 0
            }) { _ in
                self.alertOverlayView.isHidden = true
            }
        }
    }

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
            selector: #selector(self.resetLanguage(notification:)),
            name: Notification.Name(rawValue: BROADCAST_CHANGE_LANGUAGE),
            object: nil
        )
    }

    @objc func closeActivity(notification: NSNotification) {
        let answer: String = notification.userInfo?["answer"] as! String
        if answer == self.ACTIVITY_NAME {
            self.dismiss(animated: true, completion: nil)
        }
    }
    
    @objc func resetLanguage(notification: NSNotification) {
        DispatchQueue.main.async {
            self.setCurrentText()
            ProgressHUD.dismiss()
        }
    }

    // ******************************************
    // КНОПКИ (НАЧАЛО)
    // ******************************************
    @IBAction func backButton_Click(_ sender: Any) {
        GloVar.shared.delay(backButton.rippleDuration) {
            self.backFunction()
        }
    }
    
    func backFunction() {
        self.performSegueToReturnBack()
    }

    @IBAction func periodSelectButton_Click(_ sender: Any) {
        GloVar.shared.delay(periodSelectButton.rippleDuration) {
            DispatchQueue.main.async {
                self.toolBar.removeFromSuperview()
                self.datePicker.removeFromSuperview()
                
                if !self.date_from.isEmpty, let dt = getDateFromFormatString(date_str: self.date_from, format_string: "yyyy-MM-dd") {
                    self.selectPeriodBeginValueLabel.text = getFormatStringFromDate(date: dt, format_string: "dd.MM.yyyy")
                    self.selectPeriodBeginValueLabel.textColor = COLOR_APP_TEXT_DARK
                } else {
                    self.selectPeriodBeginValueLabel.text = setLocale(name: "BEGIN")
                    self.selectPeriodBeginValueLabel.textColor = COLOR_APP_TEXT_MIDDLE
                }
                
                if !self.date_to.isEmpty, let dt = getDateFromFormatString(date_str: self.date_to, format_string: "yyyy-MM-dd") {
                    self.selectPeriodEndValueLabel.text = getFormatStringFromDate(date: dt, format_string: "dd.MM.yyyy")
                    self.selectPeriodEndValueLabel.textColor = COLOR_APP_TEXT_DARK
                } else {
                    self.selectPeriodEndValueLabel.text = setLocale(name: "END")
                    self.selectPeriodEndValueLabel.textColor = COLOR_APP_TEXT_MIDDLE
                }
                
                self.selectPeriodBackView.isHidden = false
            }
        }
    }
    
    @IBAction func selectPeriodBeginButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectPeriodBeginButton.rippleDuration) {
            DispatchQueue.main.async {
                self.toolBar.removeFromSuperview()
                self.datePicker.removeFromSuperview()
                
                var begin_date = Date()
                if let val = self.selectPeriodBeginValueLabel.text, val != setLocale(name: "BEGIN"),
                   let parsed = getDateFromFormatString(date_str: val, format_string: "dd.MM.yyyy") {
                    begin_date = parsed
                }
                let date_show_str = getFormatStringFromDate(date: begin_date, format_string: "dd.MM.yyyy")
                self.selectPeriodBeginValueLabel.text = date_show_str
                self.selectPeriodBeginValueLabel.textColor = COLOR_APP_TEXT_DARK
                let week_day_str = getFormatStringFromDate(date: begin_date, format_string: "EEEE")
                
                self.datePicker = UIDatePicker()
                if #available(iOS 13.0, *) {
                    self.datePicker.overrideUserInterfaceStyle = .light
                }
                self.datePicker.backgroundColor = COLOR_APP_BACK
                self.datePicker.layer.backgroundColor = COLOR_APP_BACK.cgColor

                if #available(iOS 13.4, *) {
                    self.datePicker.preferredDatePickerStyle = .wheels
                }

                self.datePicker.autoresizingMask = .flexibleWidth
                self.datePicker.datePickerMode = .date
                self.datePicker.locale = Locale(identifier: GloVar.shared.getCurrentLocale())
                self.datePicker.date = begin_date
                self.datePicker.addTarget(
                    self,
                    action: #selector(self.dateBeginChanged(_:)),
                    for: .valueChanged
                )
                self.datePicker.frame = CGRect(x: 0, y: UIScreen.main.bounds.height - 300, width: self.view.frame.width, height: 300)
                self.view.addSubview(self.datePicker)
                
                self.toolBar = UIToolbar(frame: CGRect(x: 0, y: UIScreen.main.bounds.height - 300, width: self.view.frame.width, height: 50))
                self.toolBar.barTintColor = COLOR_APP_BACK
                if #available(iOS 13.0, *) {
                    self.toolBar.overrideUserInterfaceStyle = .light
                }
                let cancel_button = UIBarButtonItem(
                    title: setLocale(name: "CANCEL"),
                    style: .done,
                    target: self,
                    action: #selector(self.onDateBeginCancelButtonClick)
                )
                cancel_button.tintColor = COLOR_APP_PURPLE
                self.toolBarLabel = UIBarButtonItem(
                    title: week_day_str,
                    style: .plain,
                    target: nil,
                    action: nil
                )
                self.toolBarLabel.tintColor = COLOR_APP_TEXT_DARK
                let done_button = UIBarButtonItem(
                    title: setLocale(name: "TO_SELECT"),
                    style: .done,
                    target: self,
                    action: #selector(self.onDateBeginDoneButtonClick)
                )
                done_button.tintColor = COLOR_APP_PURPLE
                self.toolBar.items = [
                    cancel_button,
                    UIBarButtonItem(
                        barButtonSystemItem: .flexibleSpace,
                        target: nil,
                        action: nil
                    ),
                    self.toolBarLabel,
                    UIBarButtonItem(
                        barButtonSystemItem: .flexibleSpace,
                        target: nil,
                        action: nil
                    ),
                    done_button
                ]
                self.toolBar.sizeToFit()
                self.view.addSubview(self.toolBar)
            }
        }
    }
    
    @objc func dateBeginChanged(_ sender: UIDatePicker?) {
        DispatchQueue.main.async {
            if let date = sender?.date {
                let date_show_str = getFormatStringFromDate(date: date, format_string: "dd.MM.yyyy")
                let week_day_str = getFormatStringFromDate(date: date, format_string: "EEEE")
                self.toolBarLabel?.title = week_day_str
                
                self.selectPeriodBeginValueLabel.text = date_show_str
                self.selectPeriodBeginValueLabel.textColor = COLOR_APP_TEXT_DARK
            }
        }
    }
    
    @objc func onDateBeginDoneButtonClick() {
        DispatchQueue.main.async {
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
        }
    }
    
    @objc func onDateBeginCancelButtonClick() {
        DispatchQueue.main.async {
            if self.date_from.isEmpty {
                self.selectPeriodBeginValueLabel.text = setLocale(name: "BEGIN")
                self.selectPeriodBeginValueLabel.textColor = COLOR_APP_TEXT_MIDDLE
            }
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
        }
    }

    @IBAction func selectPeriodEndButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectPeriodEndButton.rippleDuration) {
            DispatchQueue.main.async {
                self.toolBar.removeFromSuperview()
                self.datePicker.removeFromSuperview()
                
                var end_date = Date()
                if let val = self.selectPeriodEndValueLabel.text, val != setLocale(name: "END"),
                   let parsed = getDateFromFormatString(date_str: val, format_string: "dd.MM.yyyy") {
                    end_date = parsed
                }
                let date_show_str = getFormatStringFromDate(date: end_date, format_string: "dd.MM.yyyy")
                self.selectPeriodEndValueLabel.text = date_show_str
                self.selectPeriodEndValueLabel.textColor = COLOR_APP_TEXT_DARK
                let week_day_str = getFormatStringFromDate(date: end_date, format_string: "EEEE")
                
                self.datePicker = UIDatePicker()
                if #available(iOS 13.0, *) {
                    self.datePicker.overrideUserInterfaceStyle = .light
                }
                self.datePicker.backgroundColor = COLOR_APP_BACK
                self.datePicker.layer.backgroundColor = COLOR_APP_BACK.cgColor

                if #available(iOS 13.4, *) {
                    self.datePicker.preferredDatePickerStyle = .wheels
                }

                self.datePicker.autoresizingMask = .flexibleWidth
                self.datePicker.datePickerMode = .date
                self.datePicker.locale = Locale(identifier: GloVar.shared.getCurrentLocale())
                self.datePicker.date = end_date
                self.datePicker.addTarget(
                    self,
                    action: #selector(self.dateEndChanged(_:)),
                    for: .valueChanged
                )
                self.datePicker.frame = CGRect(x: 0, y: UIScreen.main.bounds.height - 300, width: self.view.frame.width, height: 300)
                self.view.addSubview(self.datePicker)
                
                self.toolBar = UIToolbar(frame: CGRect(x: 0, y: UIScreen.main.bounds.height - 300, width: self.view.frame.width, height: 50))
                self.toolBar.barTintColor = COLOR_APP_BACK
                if #available(iOS 13.0, *) {
                    self.toolBar.overrideUserInterfaceStyle = .light
                }
                let cancel_button = UIBarButtonItem(
                    title: setLocale(name: "CANCEL"),
                    style: .done,
                    target: self,
                    action: #selector(self.onDateEndCancelButtonClick)
                )
                cancel_button.tintColor = COLOR_APP_PURPLE
                self.toolBarLabel = UIBarButtonItem(
                    title: week_day_str,
                    style: .plain,
                    target: nil,
                    action: nil
                )
                self.toolBarLabel.tintColor = COLOR_APP_TEXT_DARK
                let done_button = UIBarButtonItem(
                    title: setLocale(name: "TO_SELECT"),
                    style: .done,
                    target: self,
                    action: #selector(self.onDateEndDoneButtonClick)
                )
                done_button.tintColor = COLOR_APP_PURPLE
                self.toolBar.items = [
                    cancel_button,
                    UIBarButtonItem(
                        barButtonSystemItem: .flexibleSpace,
                        target: nil,
                        action: nil
                    ),
                    self.toolBarLabel,
                    UIBarButtonItem(
                        barButtonSystemItem: .flexibleSpace,
                        target: nil,
                        action: nil
                    ),
                    done_button
                ]
                self.toolBar.sizeToFit()
                self.view.addSubview(self.toolBar)
            }
        }
    }
    
    @objc func dateEndChanged(_ sender: UIDatePicker?) {
        DispatchQueue.main.async {
            if let date = sender?.date {
                let date_show_str = getFormatStringFromDate(date: date, format_string: "dd.MM.yyyy")
                let week_day_str = getFormatStringFromDate(date: date, format_string: "EEEE")
                self.toolBarLabel?.title = week_day_str
                
                self.selectPeriodEndValueLabel.text = date_show_str
                self.selectPeriodEndValueLabel.textColor = COLOR_APP_TEXT_DARK
            }
        }
    }
    
    @objc func onDateEndDoneButtonClick() {
        DispatchQueue.main.async {
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
        }
    }
    
    @objc func onDateEndCancelButtonClick() {
        DispatchQueue.main.async {
            if self.date_to.isEmpty {
                self.selectPeriodEndValueLabel.text = setLocale(name: "END")
                self.selectPeriodEndValueLabel.textColor = COLOR_APP_TEXT_MIDDLE
            }
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
        }
    }

    @IBAction func selectPeriodCancelButton_Click(_ sender: Any) {
        DispatchQueue.main.async {
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
            self.selectPeriodBackView.isHidden = true
        }
    }
    
    @IBAction func selectPeriodSelectButton_Click(_ sender: Any) {
        DispatchQueue.main.async {
            self.toolBar.removeFromSuperview()
            self.datePicker.removeFromSuperview()
            
            let period_begin_text = self.selectPeriodBeginValueLabel.text ?? ""
            let period_end_text = self.selectPeriodEndValueLabel.text ?? ""
            
            if period_begin_text == setLocale(name: "BEGIN") || period_begin_text.isEmpty {
                self.showErrorAlert(error: setLocale(name: "NO_PERIOD_BEGIN_ALERT"))
                return
            }
            
            if period_end_text == setLocale(name: "END") || period_end_text.isEmpty {
                self.showErrorAlert(error: setLocale(name: "NO_PERIOD_END_ALERT"))
                return
            }
            
            guard let begin_dt = getDateFromFormatString(date_str: period_begin_text, format_string: "dd.MM.yyyy"),
                  let end_dt = getDateFromFormatString(date_str: period_end_text, format_string: "dd.MM.yyyy") else {
                return
            }
            
            if end_dt < begin_dt {
                self.showErrorAlert(error: setLocale(name: "INCORRECT_PERIOD"))
                return
            }
            
            let days = Calendar.current.dateComponents([.day], from: begin_dt, to: end_dt).day ?? 0
            if days > 365 {
                self.showErrorAlert(error: setLocale(name: "PERIOD_LIMIT_ALERT"))
                return
            }
            
            self.selectPeriodBackView.isHidden = true
            
            self.date_from = getFormatStringFromDate(date: begin_dt, format_string: "yyyy-MM-dd")
            self.date_to = getFormatStringFromDate(date: end_dt, format_string: "yyyy-MM-dd")
            
            self.refreshBonusHistoryList()
        }
    }

    // ******************************************
    // ДАННЫЕ И ТЕКСТЫ
    // ******************************************
    func setCurrentText() {
        DispatchQueue.main.async {
            self.headerLabel.text = setLocale(name: "HISTORY")
            self.availableHeaderLabel.text = setLocale(name: "AVAILABLE")
            self.periodHeaderLabel.text = setLocale(name: "PERIOD")
            
            if self.date_from.isEmpty || self.date_to.isEmpty {
                self.periodValueLabel.text = setLocale(name: "SELECT_PERIOD")
                self.periodValueLabel.textColor = COLOR_APP_TEXT_MIDDLE
            } else {
                let dt_from = getDateFromFormatString(date_str: self.date_from, format_string: "yyyy-MM-dd")
                let dt_from_show = dt_from != nil ? getFormatStringFromDate(date: dt_from!, format_string: "dd.MM.yyyy") : self.date_from

                let dt_to = getDateFromFormatString(date_str: self.date_to, format_string: "yyyy-MM-dd")
                let dt_to_show = dt_to != nil ? getFormatStringFromDate(date: dt_to!, format_string: "dd.MM.yyyy") : self.date_to
                self.periodValueLabel.text = dt_from_show + " - " + dt_to_show
                self.periodValueLabel.textColor = COLOR_APP_TEXT_DARK
            }
            
            self.selectPeriodHeaderLabel.text = setLocale(name: "SELECT_PERIOD")
            if !self.date_from.isEmpty, let dt = getDateFromFormatString(date_str: self.date_from, format_string: "yyyy-MM-dd") {
                self.selectPeriodBeginValueLabel.text = getFormatStringFromDate(date: dt, format_string: "dd.MM.yyyy")
                self.selectPeriodBeginValueLabel.textColor = COLOR_APP_TEXT_DARK
            } else {
                self.selectPeriodBeginValueLabel.text = setLocale(name: "BEGIN")
                self.selectPeriodBeginValueLabel.textColor = COLOR_APP_TEXT_MIDDLE
            }
            
            if !self.date_to.isEmpty, let dt = getDateFromFormatString(date_str: self.date_to, format_string: "yyyy-MM-dd") {
                self.selectPeriodEndValueLabel.text = getFormatStringFromDate(date: dt, format_string: "dd.MM.yyyy")
                self.selectPeriodEndValueLabel.textColor = COLOR_APP_TEXT_DARK
            } else {
                self.selectPeriodEndValueLabel.text = setLocale(name: "END")
                self.selectPeriodEndValueLabel.textColor = COLOR_APP_TEXT_MIDDLE
            }
            
            self.selectPeriodCancelButton.setTitle(setLocale(name: "CANCEL"), for: .normal)
            self.selectPeriodCancelButton.setTitleColor(.appColorPurple, for: .normal)
            self.selectPeriodSelectButton.setTitle(setLocale(name: "TO_SELECT"), for: .normal)
            self.selectPeriodSelectButton.setTitleColor(.appColorPurple, for: .normal)
        }
    }
    
    func refreshBonusHistory() {
        DispatchQueue.main.async {
            ProgressHUD.show()
            
            let profile = Profile()
            profile.getProfileBonusFromServer(
                activity: self,
                params: "",
                success: { bonus_data in
                    DispatchQueue.main.async {
                        // Доступно
                        if let balance = bonus_data["balance"] as? [String: Any] {
                            if let current = balance["current"] as? Double {
                                self.availableValueLabel.text = String(format: "%g", current)
                            } else if let currentInt = balance["current"] as? Int {
                                self.availableValueLabel.text = "\(currentInt)"
                            } else if let currentStr = balance["current"] as? String {
                                self.availableValueLabel.text = currentStr
                            }
                        }
                        
                        // Список истории
                        self.refreshBonusHistoryList()
                    }
                },
                error: { error in
                    self.showErrorAlert(error: error)
                    ProgressHUD.dismiss()
                }
            )
        }
    }
    
    func refreshBonusHistoryList() {
        DispatchQueue.main.async {
            ProgressHUD.show()
            
            var params = [String: Any]()
            if !self.date_from.isEmpty && !self.date_to.isEmpty {
                let dt_from = getDateFromFormatString(date_str: self.date_from, format_string: "yyyy-MM-dd")
                let dt_from_show = dt_from != nil ? getFormatStringFromDate(date: dt_from!, format_string: "dd.MM.yyyy") : self.date_from

                let dt_to = getDateFromFormatString(date_str: self.date_to, format_string: "yyyy-MM-dd")
                let dt_to_show = dt_to != nil ? getFormatStringFromDate(date: dt_to!, format_string: "dd.MM.yyyy") : self.date_to
                self.periodValueLabel.text = dt_from_show + " - " + dt_to_show
                self.periodValueLabel.textColor = COLOR_APP_TEXT_DARK
                
                params["date_from"] = self.date_from
                params["date_to"] = self.date_to
            } else {
                self.periodValueLabel.text = setLocale(name: "SELECT_PERIOD")
                self.periodValueLabel.textColor = COLOR_APP_TEXT_MIDDLE
            }
            
            let profile = Profile()
            profile.getProfileBonusHistoryFromServer(
                activity: self,
                params: params,
                success: { history_data in
                    DispatchQueue.main.async {
                        self.LIST = Array<[String: Any]>()
                        
                        for entry in history_data {
                            // Check if entry has "items" array (grouped format)
                            if let items = entry["items"] as? Array<[String: Any]>, !items.isEmpty {
                                var date_show_str = entry["date"] as? String ?? ""
                                if let dt = getDateFromFormatString(date_str: date_show_str, format_string: "yyyy-MM-dd") {
                                    date_show_str = getFormatStringFromDate(date: dt, format_string: "dd.MM.yyyy")
                                } else if let dt = getDateFromFormatString(date_str: date_show_str, format_string: "yyyy-MM-dd HH:mm:ss") {
                                    date_show_str = getFormatStringFromDate(date: dt, format_string: "dd.MM.yyyy")
                                }
                                
                                if !date_show_str.isEmpty {
                                    let date_cell: [String: Any] = [
                                        "cell": "date_cell",
                                        "height": CGFloat(0),
                                        "value": date_show_str
                                    ]
                                    self.LIST.append(date_cell)
                                }
                                
                                for item in items {
                                    self.appendHistoryItem(item)
                                }
                            } else {
                                // Flat format (entry is a direct transaction item)
                                let rawDate = (entry["date"] as? String) ?? (entry["created_at"] as? String) ?? ""
                                var date_show_str = rawDate
                                if let dt = getDateFromFormatString(date_str: rawDate, format_string: "yyyy-MM-dd") {
                                    date_show_str = getFormatStringFromDate(date: dt, format_string: "dd.MM.yyyy")
                                } else if let dt = getDateFromFormatString(date_str: rawDate, format_string: "yyyy-MM-dd HH:mm:ss") {
                                    date_show_str = getFormatStringFromDate(date: dt, format_string: "dd.MM.yyyy")
                                }
                                
                                if !date_show_str.isEmpty {
                                    let lastDate = (self.LIST.last(where: { ($0["cell"] as? String) == "date_cell" })?["value"] as? String) ?? ""
                                    if lastDate != date_show_str {
                                        let date_cell: [String: Any] = [
                                            "cell": "date_cell",
                                            "height": CGFloat(0),
                                            "value": date_show_str
                                        ]
                                        self.LIST.append(date_cell)
                                    }
                                }
                                
                                self.appendHistoryItem(entry)
                            }
                        }
                        
                        self.table_view.reloadData()
                        ProgressHUD.dismiss()
                    }
                },
                error: { error in
                    self.showErrorAlert(error: error)
                    ProgressHUD.dismiss()
                }
            )
        }
    }
    
    private func appendHistoryItem(_ item: [String: Any]) {
        let type = (item["type"] as? String) ?? "earning"
        
        let rawName = (item["name"] as? String) ?? (item["title"] as? String) ?? (item["comment"] as? String) ?? (item["text"] as? String) ?? (item["operation"] as? String) ?? ""
        let rawDesc = (item["desc"] as? String) ?? (item["description"] as? String) ?? (item["subtitle"] as? String) ?? ""
        
        let defaultName = (type == "earning") ? "Начисление бонусов" : "Оплата заказа"
        let name = !rawName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? rawName : defaultName
        let desc = rawDesc.trimmingCharacters(in: .whitespacesAndNewlines)
        
        var costDbl = 0.0
        if let c = item["cost"] as? Double {
            costDbl = c
        } else if let c = item["cost"] as? Int {
            costDbl = Double(c)
        } else if let c = item["cost"] as? String, let d = Double(c) {
            costDbl = d
        } else if let c = item["amount"] as? Double {
            costDbl = c
        } else if let c = item["amount"] as? Int {
            costDbl = Double(c)
        } else if let c = item["amount"] as? String, let d = Double(c) {
            costDbl = d
        }
        
        let costStr = String(format: "%g", abs(costDbl))
        
        if type == "earning" {
            let earned_cell: [String: Any] = [
                "cell": "earned_cell",
                "height": CGFloat(0),
                "name": name,
                "desc": desc,
                "value": "+" + costStr
            ]
            self.LIST.append(earned_cell)
        } else {
            let spent_cell: [String: Any] = [
                "cell": "spent_cell",
                "height": CGFloat(0),
                "name": name,
                "desc": desc,
                "value": "-" + costStr
            ]
            self.LIST.append(spent_cell)
        }
    }

    // ******************************************
    // TABLE VIEW
    // ******************************************
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 0.001
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        return UIView(frame: CGRect(x: 0, y: 0, width: tableView.bounds.width, height: 0.001))
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 0.001
    }

    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return UIView(frame: CGRect(x: 0, y: 0, width: tableView.bounds.width, height: 0.001))
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.LIST.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if let h = self.LIST[indexPath.row]["height"] as? CGFloat, h > 0 {
            return h
        }
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let row = self.LIST[indexPath.row]
        let cellId = row["cell"] as? String ?? ""
        let cell = tableView.dequeueReusableCell(withIdentifier: cellId, for: indexPath)
        
        switch cellId {
        case "date_cell":
            (cell as? ProfileBonusHistoryDateCell)?.refreshField(field: row, index: indexPath.row, vc: self)
        case "earned_cell":
            (cell as? ProfileBonusHistoryEarnedCell)?.refreshField(field: row, index: indexPath.row, vc: self)
        case "spent_cell":
            (cell as? ProfileBonusHistorySpentCell)?.refreshField(field: row, index: indexPath.row, vc: self)
        default:
            break
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
    }

    // ******************************************
    // ПОКАЗ СООБЩЕНИЙ
    // ******************************************
    func showErrorAlert(error: String) {
        DispatchQueue.main.async {
            self.alertTitleLabel.text = setLocale(name: "WARNING")
            self.alertMessageLabel.text = error
            self.alertOverlayView.alpha = 0
            self.alertOverlayView.isHidden = false
            self.view.bringSubviewToFront(self.alertOverlayView)
            UIView.animate(withDuration: 0.2) {
                self.alertOverlayView.alpha = 1
            }
        }
    }
}
