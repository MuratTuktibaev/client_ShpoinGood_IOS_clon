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
import SnapKit

// MARK: - WaveProgressView (Dynamic S-Curve Bezier matching SVG)
class WaveProgressView: UIView {
    private let gradientLayer = CAGradientLayer()
    private let shapeMask = CAShapeLayer()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        isUserInteractionEnabled = false
        clipsToBounds = true
        layer.addSublayer(gradientLayer)
        gradientLayer.mask = shapeMask
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1.0)
    }
    
    var gradientColors: [UIColor] = [] {
        didSet {
            gradientLayer.colors = gradientColors.map { $0.cgColor }
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
        updatePath()
    }
    
    private func updatePath() {
        guard bounds.width > 0, bounds.height > 0 else {
            shapeMask.path = nil
            return
        }
        let w = bounds.width * (222.0 / 335.0)
        let h = bounds.height
        let scaleY = h / 120.0
        
        // Exact cubic Bezier curve matching SVG M0 120 H198 C... H0 V120Z
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: max(0, w - 5.31 * scaleY), y: 0))
        
        path.addCurve(
            to: CGPoint(x: w + 6.51 * scaleY, y: 34.1538 * scaleY),
            controlPoint1: CGPoint(x: w - 5.31 * scaleY, y: 0),
            controlPoint2: CGPoint(x: w + 9.508 * scaleY, y: 10.1538 * scaleY)
        )
        path.addCurve(
            to: CGPoint(x: w - 11.01 * scaleY, y: 89.5385 * scaleY),
            controlPoint1: CGPoint(x: w + 3.503 * scaleY, y: 58.1538 * scaleY),
            controlPoint2: CGPoint(x: w - 9.509 * scaleY, y: 65.2527 * scaleY)
        )
        path.addCurve(
            to: CGPoint(x: w, y: h),
            controlPoint1: CGPoint(x: w - 12.512 * scaleY, y: 113.824 * scaleY),
            controlPoint2: CGPoint(x: w, y: h)
        )
        
        path.addLine(to: CGPoint(x: 0, y: h))
        path.close()
        
        shapeMask.path = path.cgPath
    }
}

// MARK: - ProfileBonusBannerCell (1:1 Loyalty Program Banners)
class ProfileBonusBannerCell: UITableViewCell {
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileBonusViewController?
    
    weak var bannerView: UIView?
    weak var bannerImageView: UIImageView?
    weak var waveProgressView: WaveProgressView?
    weak var countLabel: UILabel?
    weak var firstLevelDescLabel: UILabel?
    weak var levelBackView: UIView?
    weak var levelLabel: UILabel?
    weak var cashbackLabel: UILabel?
    weak var rightCountLabel: UILabel?
    
    // Double tap gesture cycles through states for instant preview:
    // 0: real data, 1: purple base, 2: silver, 3: gold, 4: platinum
    private var previewMode: Int = 0
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        makeUIForView()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func makeUIForView() {
        contentView.backgroundColor = .clear
        backgroundColor = .clear
        selectionStyle = .none
        
        let bannerView = UIView()
        bannerView.backgroundColor = .clear
        bannerView.layer.cornerRadius = 16
        bannerView.layer.masksToBounds = true
        bannerView.clipsToBounds = true
        bannerView.isUserInteractionEnabled = true
        
        contentView.addSubview(bannerView)
        bannerView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(20)
            make.top.equalToSuperview().inset(8)
            make.bottom.equalToSuperview().inset(8)
            make.height.equalTo(120)
        }
        
        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(handleBannerDoubleTap))
        doubleTap.numberOfTapsRequired = 2
        bannerView.addGestureRecognizer(doubleTap)
        
        let bannerImageView = UIImageView()
        bannerImageView.image = UIImage(named: "bonus_banner_clear")
        bannerImageView.contentMode = .scaleToFill
        bannerImageView.clipsToBounds = true
        
        bannerView.addSubview(bannerImageView)
        bannerImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(120)
        }
        
        let waveProgressView = WaveProgressView()
        bannerView.addSubview(waveProgressView)
        waveProgressView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // Base Level Views
        let countLabel = UILabel()
        countLabel.font = UIFont(name: "Rubik-Medium", size: 20) ?? UIFont.boldSystemFont(ofSize: 20)
        countLabel.textColor = .appColorWhite
        countLabel.textAlignment = .left
        
        bannerView.addSubview(countLabel)
        countLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(16)
            make.leading.equalToSuperview().inset(16)
            make.trailing.lessThanOrEqualToSuperview().inset(20)
        }
        
        let firstLevelDescLabel = UILabel()
        firstLevelDescLabel.font = UIFont(name: "Rubik-Regular", size: 12) ?? UIFont.systemFont(ofSize: 12)
        firstLevelDescLabel.textColor = .appColorWhite
        firstLevelDescLabel.numberOfLines = 2
        firstLevelDescLabel.textAlignment = .left
        
        bannerView.addSubview(firstLevelDescLabel)
        firstLevelDescLabel.snp.makeConstraints { make in
            make.top.equalTo(countLabel.snp.bottom).offset(4)
            make.leading.equalToSuperview().inset(16)
            make.trailing.lessThanOrEqualToSuperview().inset(20)
        }
        
        // Tier Level Views: Pill Badge
        let levelBackView = UIView()
        levelBackView.layer.cornerRadius = 11
        levelBackView.clipsToBounds = true
        
        let levelLabel = UILabel()
        levelLabel.font = UIFont(name: "Rubik-Regular", size: 12) ?? UIFont.systemFont(ofSize: 12)
        levelLabel.textColor = .appColorTextDark
        levelLabel.textAlignment = .center
        
        bannerView.addSubview(levelBackView)
        levelBackView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(14)
            make.leading.equalToSuperview().inset(16)
            make.height.equalTo(22)
            make.trailing.lessThanOrEqualToSuperview().inset(60)
        }
        
        levelBackView.addSubview(levelLabel)
        levelLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(10)
        }
        
        // Tier Level Views: Bottom-Left Cashback
        let cashbackLabel = UILabel()
        cashbackLabel.numberOfLines = 2
        cashbackLabel.textAlignment = .left
        
        bannerView.addSubview(cashbackLabel)
        cashbackLabel.snp.makeConstraints { make in
            make.bottom.equalToSuperview().inset(14)
            make.leading.equalToSuperview().inset(16)
            make.trailing.lessThanOrEqualToSuperview().inset(100)
        }
        
        // Tier Level Views: Bottom-Right Progress / Max level
        let rightCountLabel = UILabel()
        rightCountLabel.numberOfLines = 2
        rightCountLabel.textAlignment = .right
        
        bannerView.addSubview(rightCountLabel)
        rightCountLabel.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(16)
            make.bottom.equalToSuperview().inset(14)
            make.leading.greaterThanOrEqualTo(cashbackLabel.snp.trailing).offset(8)
        }
        
        self.bannerView = bannerView
        self.bannerImageView = bannerImageView
        self.waveProgressView = waveProgressView
        self.countLabel = countLabel
        self.firstLevelDescLabel = firstLevelDescLabel
        self.levelBackView = levelBackView
        self.levelLabel = levelLabel
        self.cashbackLabel = cashbackLabel
        self.rightCountLabel = rightCountLabel
    }
    
    @objc private func handleBannerDoubleTap() {
        previewMode = (previewMode + 1) % 5
        applyState()
    }
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileBonusViewController) {
        self.field = field
        self.index = index
        self.vc = vc
        applyState()
    }
    
    func applyState() {
        let bonus_data = field?["bonus_data"] as? [String: Any] ?? [:]
        
        var level = bonus_data["level"] as? [String: Any]
        var progress = bonus_data["progress"] as? [String: Any] ?? [:]
        var cost_current = progress["cost_current"] as? Int ?? 0
        var cost_next = progress["cost_next"] as? Int ?? 0
        var levelColor = level?["color"] as? String ?? ""
        var levelName = level?["name"] as? String ?? ""
        var cashbackPercent = level?["percent"] as? Int ?? 5
        
        // Handle developer double-tap preview states:
        if previewMode == 1 { // Purple Base
            level = nil
            cost_current = 7500
            cost_next = 10000
        } else if previewMode == 2 { // Silver
            level = ["name": "Серебряный уровень", "color": "silver", "percent": 5]
            levelColor = "silver"
            levelName = "Серебряный уровень"
            cashbackPercent = 5
            cost_current = 40000
            cost_next = 50000
        } else if previewMode == 3 { // Gold
            level = ["name": "Золотой уровень", "color": "gold", "percent": 10]
            levelColor = "gold"
            levelName = "Золотой уровень"
            cashbackPercent = 10
            cost_current = 70000
            cost_next = 100000
        } else if previewMode == 4 { // Platinum
            level = ["name": "Платиновый уровень", "color": "blue", "percent": 15]
            levelColor = "blue"
            levelName = "Платиновый уровень"
            cashbackPercent = 15
            cost_current = 150000
            cost_next = 150000
        }
        
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        let currentStr = formatter.string(from: NSNumber(value: cost_current)) ?? "\(cost_current)"
        let nextStr = formatter.string(from: NSNumber(value: cost_next)) ?? "\(cost_next)"
        
        let updateUI = { [weak self] in
            guard let self = self else { return }
            
            if let _ = level {
                // Tier Level reached (Silver, Gold, or Platinum)
                self.levelBackView?.isHidden = false
                let localizedBadge: String
                switch levelColor.lowercased() {
                case "gray", "silver":
                    localizedBadge = setLocale(name: "SILVER_LEVEL")
                case "gold", "yellow":
                    localizedBadge = setLocale(name: "GOLD_LEVEL")
                case "blue", "platinum":
                    localizedBadge = setLocale(name: "PLATINUM_LEVEL")
                default:
                    localizedBadge = levelName
                }
                self.levelLabel?.text = localizedBadge.isEmpty ? levelName : localizedBadge
                self.rightCountLabel?.isHidden = false
                self.countLabel?.isHidden = true
                self.firstLevelDescLabel?.isHidden = true
                self.cashbackLabel?.isHidden = false
                
                // Formatted Cashback label
                let pStyle = NSMutableParagraphStyle()
                pStyle.lineSpacing = 1
                let cashbackAttr = NSMutableAttributedString(
                    string: "\(setLocale(name: "CASHBACK"))\n",
                    attributes: [
                        .font: UIFont(name: "Rubik-Regular", size: 14) ?? UIFont.systemFont(ofSize: 14),
                        .foregroundColor: UIColor.appColorTextDark,
                        .paragraphStyle: pStyle
                    ]
                )
                cashbackAttr.append(NSAttributedString(
                    string: "\(cashbackPercent)%",
                    attributes: [
                        .font: UIFont(name: "Rubik-Medium", size: 28) ?? UIFont.boldSystemFont(ofSize: 28),
                        .foregroundColor: UIColor.appColorTextDark
                    ]
                ))
                self.cashbackLabel?.attributedText = cashbackAttr
                
                switch levelColor.lowercased() {
                case "gray", "silver":
                    self.bannerImageView?.image = UIImage(named: "bonus_banner_gray")
                    self.levelBackView?.backgroundColor = UIColor(red: 217/255, green: 217/255, blue: 217/255, alpha: 1.0) // #D9D9D9
                    self.waveProgressView?.isHidden = false
                    self.waveProgressView?.gradientColors = [
                        UIColor(red: 220/255, green: 222/255, blue: 225/255, alpha: 0.6),
                        UIColor(red: 195/255, green: 198/255, blue: 202/255, alpha: 0.6)
                    ]
                    
                    let rightAttr = NSMutableAttributedString(
                        string: "\(setLocale(name: "ACCUMULATED"))\n",
                        attributes: [
                            .font: UIFont(name: "Rubik-Regular", size: 11) ?? UIFont.systemFont(ofSize: 11),
                            .foregroundColor: UIColor.appColorTextDark
                        ]
                    )
                    rightAttr.append(NSAttributedString(
                        string: "\(currentStr) / \(nextStr)",
                        attributes: [
                            .font: UIFont(name: "Rubik-Medium", size: 14) ?? UIFont.boldSystemFont(ofSize: 14),
                            .foregroundColor: UIColor.appColorTextDark
                        ]
                    ))
                    self.rightCountLabel?.attributedText = rightAttr
                    
                case "gold", "yellow":
                    self.bannerImageView?.image = UIImage(named: "bonus_banner_gold")
                    self.levelBackView?.backgroundColor = UIColor(red: 255/255, green: 209/255, blue: 91/255, alpha: 1.0) // #FFD15B
                    self.waveProgressView?.isHidden = false
                    self.waveProgressView?.gradientColors = [
                        UIColor(red: 254/255, green: 215/255, blue: 118/255, alpha: 0.75),
                        UIColor(red: 245/255, green: 190/255, blue: 71/255, alpha: 0.75)
                    ]
                    
                    let rightAttr = NSMutableAttributedString(
                        string: "\(setLocale(name: "ACCUMULATED"))\n",
                        attributes: [
                            .font: UIFont(name: "Rubik-Regular", size: 11) ?? UIFont.systemFont(ofSize: 11),
                            .foregroundColor: UIColor.appColorTextDark
                        ]
                    )
                    rightAttr.append(NSAttributedString(
                        string: "\(currentStr) / \(nextStr)",
                        attributes: [
                            .font: UIFont(name: "Rubik-Medium", size: 14) ?? UIFont.boldSystemFont(ofSize: 14),
                            .foregroundColor: UIColor.appColorTextDark
                        ]
                    ))
                    self.rightCountLabel?.attributedText = rightAttr
                    
                case "blue", "platinum":
                    self.bannerImageView?.image = UIImage(named: "bonus_banner_platinum")
                    self.levelBackView?.backgroundColor = UIColor(red: 203/255, green: 227/255, blue: 255/255, alpha: 1.0) // #CBE3FF
                    self.waveProgressView?.isHidden = true
                    
                    let pStyleRight = NSMutableParagraphStyle()
                    pStyleRight.alignment = .right
                    pStyleRight.lineSpacing = 2
                    self.rightCountLabel?.attributedText = NSAttributedString(
                        string: setLocale(name: "MAXIMUM_LEVEL_DESC"),
                        attributes: [
                            .font: UIFont(name: "Rubik-Regular", size: 12) ?? UIFont.systemFont(ofSize: 12),
                            .foregroundColor: UIColor.appColorTextDark,
                            .paragraphStyle: pStyleRight
                        ]
                    )
                    
                default:
                    self.bannerImageView?.image = UIImage(named: "bonus_banner_clear")
                    self.levelBackView?.backgroundColor = UIColor(white: 1.0, alpha: 0.4)
                    self.waveProgressView?.isHidden = true
                }
                
            } else {
                // Base / Purple card (No level achieved yet)
                self.bannerImageView?.image = UIImage(named: "bonus_banner_clear")
                self.levelBackView?.isHidden = true
                self.cashbackLabel?.isHidden = true
                self.rightCountLabel?.isHidden = true
                
                self.countLabel?.isHidden = false
                self.countLabel?.text = "\(currentStr) / \(nextStr)"
                
                self.firstLevelDescLabel?.isHidden = false
                self.firstLevelDescLabel?.text = setLocale(name: "FIRST_LEVEL_DESC")
                
                self.waveProgressView?.isHidden = true
            }
            
            self.setNeedsLayout()
            self.layoutIfNeeded()
        }
        
        if Thread.isMainThread {
            updateUI()
        } else {
            DispatchQueue.main.async(execute: updateUI)
        }
    }
}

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

        // Регистрация ячеек баннера программы лояльности
        self.table_view.register(ProfileBonusBannerCell.self, forCellReuseIdentifier: "bonus_banner_cell")
        self.table_view.rowHeight = UITableView.automaticDimension
        self.table_view.estimatedRowHeight = 150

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
            
            // Баланс
            let balanceFormatter = NumberFormatter()
            balanceFormatter.numberStyle = .decimal
            balanceFormatter.groupingSeparator = " "
            let balanceCurrentStr = balanceFormatter.string(from: NSNumber(value: balance_current)) ?? String(format: "%g", balance_current)
            let balance_cell = [
                "cell": "balance_cell" as Any,
                "height": CGFloat(0) as Any,
                "current": balanceCurrentStr
            ] as! [String: Any]
            self.LIST.append(balance_cell)
            
            // Баннер программы лояльности
            let bonus_banner_cell = [
                "cell": "bonus_banner_cell" as Any,
                "height": CGFloat(0) as Any,
                "bonus_data": bonus_data
            ] as! [String: Any]
            self.LIST.append(bonus_banner_cell)
            
            // До уровня ... осталось сделать покупки на ... ₽ (только до достижения серебряного уровня)
            if level == nil || level is NSNull {
                let progress_body_cell = [
                    "cell": "progress_body_cell" as Any,
                    "height": CGFloat(0) as Any,
                    "info": (progress as? [String: Any])?["info"] as? String ?? "",
                    "desc": (progress as? [String: Any])?["desc"] as? String ?? ""
                ] as [String: Any]
                self.LIST.append(progress_body_cell)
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
        let row = self.LIST[indexPath.row]
        let cellType = row["cell"] as? String ?? ""
        if cellType == "bonus_banner_cell" {
            let screenWidth = tableView.bounds.width > 0 ? tableView.bounds.width : UIScreen.main.bounds.width
            let cardWidth = max(0, screenWidth - 40.0)
            let cardHeight = cardWidth * (120.0 / 335.0)
            return ceil(cardHeight + 16.0)
        }
        
        if self.LIST[indexPath.row]["height"] as! CGFloat > 0 {
            return self.LIST[indexPath.row]["height"] as! CGFloat
        } else {
            return UITableView.automaticDimension
        }
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        let row = self.LIST[indexPath.row]
        let cellType = row["cell"] as? String ?? ""
        if cellType == "bonus_banner_cell" {
            let screenWidth = tableView.bounds.width > 0 ? tableView.bounds.width : UIScreen.main.bounds.width
            let cardWidth = max(0, screenWidth - 40.0)
            let cardHeight = cardWidth * (120.0 / 335.0)
            return ceil(cardHeight + 16.0)
        }
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let row = self.LIST[indexPath.row]
        
        let cell = tableView.dequeueReusableCell(
            withIdentifier: row["cell"] as! String,
            for: indexPath
        )
        
        switch row["cell"] as! String {
        case "bonus_banner_cell":
            (cell as! ProfileBonusBannerCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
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

