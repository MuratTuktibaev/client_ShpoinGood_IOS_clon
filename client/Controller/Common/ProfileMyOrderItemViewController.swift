//
//  ProfileMyOrderItemViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 13.08.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import SafariServices
import BonsaiController
import AuthenticationServices

class MyOrderItemCell: UITableViewCell {
    @IBOutlet weak var orderNumberLabel: UILabel!
    @IBOutlet weak var orderDateTimeLabel: UILabel!
    
    private var separatorLine: UIView?
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        if (self.field!["name"] as? String) == "address_field" {
            let addressTitle = self.field!["label"] as? String ?? ""
            let addressValue = self.field!["value"] as? String ?? ""
            
            let titleFont = UIFont(name: "Rubik-Medium", size: 16) ?? UIFont.systemFont(ofSize: 16, weight: .medium)
            let valueFont = UIFont(name: "Rubik-Regular", size: 14) ?? UIFont.systemFont(ofSize: 14)
            let textColor = self.orderNumberLabel.textColor ?? .black
            let valueColor = self.orderDateTimeLabel.textColor ?? .black
            
            self.orderNumberLabel.numberOfLines = 1
            self.orderNumberLabel.attributedText = NSAttributedString(
                string: addressTitle,
                attributes: [.font: titleFont, .foregroundColor: textColor]
            )
            
            self.orderDateTimeLabel.numberOfLines = 0
            self.orderDateTimeLabel.attributedText = NSAttributedString(
                string: addressValue,
                attributes: [.font: valueFont, .foregroundColor: valueColor]
            )
        } else {
            let methodCode = self.vc!.current_order!["method"] as? String ?? "delivery"
            let methodText = methodCode == "pickup" ? setLocale(name: "PICKUP") : setLocale(name: "DELIVERY")
            let orderText = self.field!["number"] as? String ?? ""
            
            let methodFont = UIFont(name: "Rubik-Medium", size: 20) ?? UIFont.systemFont(ofSize: 20, weight: .medium)
            let orderFont = UIFont(name: "Rubik-Regular", size: 14) ?? UIFont.systemFont(ofSize: 14)
            let textColor = self.orderNumberLabel.textColor ?? .black
            
            let isRestaurantOrShop: Bool
            if let currentPoint = self.vc?.current_point {
                let section = currentPoint["section"] as? [String: Any]
                let sectionKey = section?["key"] as? String ?? ""
                isRestaurantOrShop = (sectionKey == "restaurant" || sectionKey == "shop")
            } else {
                isRestaurantOrShop = false
            }
            
            let attrString = NSMutableAttributedString()
             
            if isRestaurantOrShop {
                attrString.append(NSAttributedString(
                    string: methodText + "\n",
                    attributes: [.font: methodFont, .foregroundColor: textColor]
                ))
            }
            attrString.append(NSAttributedString(
                string: orderText,
                attributes: [.font: orderFont, .foregroundColor: textColor]
            ))
            
            self.orderNumberLabel.numberOfLines = 0
            self.orderNumberLabel.attributedText = attrString
            self.orderDateTimeLabel.text = self.field!["date"] as? String
        }
        
        if let withSeparator = field["withSeparator"] as? Bool, withSeparator {
            if separatorLine == nil {
                let line = UIView()
                line.translatesAutoresizingMaskIntoConstraints = false
                line.backgroundColor = .appColorGrey
                contentView.addSubview(line)
                NSLayoutConstraint.activate([
                    line.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
                    line.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14),
                    line.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
                    line.heightAnchor.constraint(equalToConstant: 1)
                ])
                separatorLine = line
            }
            separatorLine?.isHidden = false
        } else {
            separatorLine?.isHidden = true
        }
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemStatusCell: UITableViewCell {
    @IBOutlet weak var statusTitleLabel: UILabel!
    @IBOutlet weak var statusDescLabel: UILabel!
    
    @IBOutlet weak var statusStepsView: UIView!
    
    @IBOutlet weak var statusStepImage_1: UIImageView!
    @IBOutlet weak var statusStepImage_2: UIImageView!
    @IBOutlet weak var statusStepImage_3: UIImageView!
    @IBOutlet weak var statusStepImage_4: UIImageView!
    @IBOutlet weak var statusStepImage_5: UIImageView!
    
    @IBOutlet weak var openStatusMapButtlonLabel: UILabel!
    @IBOutlet weak var openStatusMapButton: MKButton!
    @IBOutlet weak var openStatusMapView: UIView!
    
    @IBAction func openStatusMapButton_Click(_ sender: Any) {
        GloVar.shared.delay(openStatusMapButton.rippleDuration) {
            DispatchQueue.main.async {
                let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "MapDeliveryVC") as! MapDeliveryViewController
                vc.FROM_ACTIVITY = "ProfileMyOrderItemVC"
                vc.order_id = self.vc!.order_id
                self.vc!.present(vc, animated: true) { ProgressHUD.dismiss() }
            }
        }
    }
    
    // MARK: - Refresh
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async {
            self.openStatusMapButtlonLabel.text = setLocale(name: "TRACK_COURIER")
            let statusKey = vc.current_order!["status_key"] as! String
            self.applyStatus(statusKey)
            self.updatePickupTimeBlockVisibility()
        }
    }
    
    // MARK: - Private
    
    private func applyStatus(_ key: String) {
        guard let currentOrder = vc?.current_order else { return }
        
        if let method = currentOrder["method"] as? String {
            statusTitleLabel.text = currentOrder["status_name"] as? String ?? ""
            statusDescLabel.text  = currentOrder["status_description"] as? String ?? ""
            
            if method == "delivery" {
                switch key {
                case "new", "accepted", "process", "prepared", "delivery_queue":
                    setStepImages(activeIndex: 0)
                    setMapButton(visible: false)
                    setStepsView(visible: true)

                case "delivery_assigned":
                    setStepImages(activeIndex: 1)
                    setMapButton(visible: shouldShowMapButton())
                    setStepsView(visible: true)

                case "delivery_shipping":
                    setStepImages(activeIndex: 2)
                    setMapButton(visible: shouldShowMapButton())
                    setStepsView(visible: true)

                case "delivery_arrived":
                    setStepImages(activeIndex: 3)
                    setMapButton(visible: shouldShowMapButton())
                    setStepsView(visible: true)

                case "delivered":
                    setStepImages(activeIndex: 4)
                    setMapButton(visible: false)
                    setStepsView(visible: true)

                case "canceled":
                    setMapButton(visible: false)
                    setStepsView(visible: false)

                default:
                    break
                }
            } else {
                // Самовывоз (pickup) или другие методы
                switch key {
                case "new":
                    setStepImages(activeIndex: 0)
                    setMapButton(visible: false)
                    setStepsView(visible: true)

                case "accepted":
                    setStepImages(activeIndex: 1)
                    setMapButton(visible: false)
                    setStepsView(visible: true)

                case "process":
                    setStepImages(activeIndex: 2)
                    setMapButton(visible: false)
                    setStepsView(visible: true)

                case "prepared":
                    setStepImages(activeIndex: 3)
                    setMapButton(visible: false)
                    setStepsView(visible: true)

                case "delivered":
                    setStepImages(activeIndex: 4)
                    setMapButton(visible: false)
                    setStepsView(visible: true)

                case "canceled":
                    setMapButton(visible: false)
                    setStepsView(visible: false)

                default:
                    break
                }
            }
        } else {
            switch key {
            case "new", "accepted", "process", "prepared", "delivery_queue":
                statusTitleLabel.text = setLocale(name: "IS_NEW")
                statusDescLabel.text  = setLocale(name: "APPOINT_COURIER")
                setStepImages(activeIndex: 0)
                setMapButton(visible: false)
                setStepsView(visible: true)

            case "delivery_assigned":
                statusTitleLabel.text = setLocale(name: "ACCEPTED")
                statusDescLabel.text  = setLocale(name: "ASSIGNED_COURIER")
                setStepImages(activeIndex: 1)
                setMapButton(visible: shouldShowMapButton())
                setStepsView(visible: true)

            case "delivery_shipping":
                statusTitleLabel.text = setLocale(name: "ON_WAY")
                statusDescLabel.text  = setLocale(name: "ON_WAY_COURIER")
                setStepImages(activeIndex: 2)
                setMapButton(visible: shouldShowMapButton())
                setStepsView(visible: true)

            case "delivery_arrived":
                statusTitleLabel.text = setLocale(name: "ARRIVED")
                statusDescLabel.text  = setLocale(name: "COURIER_ARRIVED")
                setStepImages(activeIndex: 3)
                setMapButton(visible: shouldShowMapButton())
                setStepsView(visible: true)

            case "delivered":
                statusTitleLabel.text = setLocale(name: "DELIVERED")
                statusDescLabel.text  = setLocale(name: "ORDER_DELIVERED")
                setStepImages(activeIndex: 4)
                setMapButton(visible: false)
                setStepsView(visible: true)

            case "canceled":
                statusTitleLabel.text = setLocale(name: "CANCELED")
                statusDescLabel.text  = setLocale(name: "DELIVERY_CANCELED")
                setMapButton(visible: false)
                setStepsView(visible: false)

            default:
                break
            }
        }
        
        invalidateCellSize()
    }
    
    private func invalidateCellSize() {
        DispatchQueue.main.async {
            self.contentView.setNeedsLayout()
            self.contentView.layoutIfNeeded()
             
            if let tableView = self.superview as? UITableView {
                UIView.performWithoutAnimation {
                    tableView.beginUpdates()
                    tableView.endUpdates()
                }
            }
        }
    }
    
    private func shouldShowMapButton() -> Bool {
        guard
            let logist   = vc?.current_order?["logist"] as? [String: Any],
            logist["show"] as? Bool == true,
            let data     = logist["data"] as? [String: Any],
            data["courier_exists"] as? Bool == true,
            let location = data["location"] as? [String: Any],
            location["show"] as? Bool == true
        else { return false }
        return true
    }
    
    private func setMapButton(visible: Bool) {
        openStatusMapView.isHidden = !visible
    }
    
    private func setStepsView(visible: Bool) {
        statusStepsView.isHidden = !visible
    }
    
    private func setStepImages(activeIndex: Int) {
        let images = [statusStepImage_1, statusStepImage_2, statusStepImage_3, statusStepImage_4, statusStepImage_5]
        images.enumerated().forEach { i, imageView in
            imageView?.image = UIImage(named: i == activeIndex ? "status_delivery_active" : "status_delivery_unactive")
        }
    }

    private var pickupTimeBlockView: UIView?
    private var pickupTitleLabel: UILabel?
    private var pickupSubtitleLabel: UILabel?
    private var pickupDateLabel: PaddedLabel?
    private var pickupTimeLabel: PaddedLabel?
    private var pickupBadgeStackView: UIStackView?
    private var pickupViewConstraints: [NSLayoutConstraint] = []
    
    private func setupPickupTimeBlock() {
        if self.pickupTimeBlockView == nil {
            guard let parentStack = contentView.subviews.first(where: { $0 is UIStackView }) as? UIStackView else {
                return
            }
            
            let block = UIView()
            block.translatesAutoresizingMaskIntoConstraints = false
            block.layer.cornerRadius = 12
            block.clipsToBounds = true
            
            // Insert it between statusDescLabel (index 1) and statusStepsView (index 2)
            parentStack.insertArrangedSubview(block, at: 2)
            self.pickupTimeBlockView = block
            
            let verticalStack = UIStackView()
            verticalStack.translatesAutoresizingMaskIntoConstraints = false
            verticalStack.axis = .vertical
            verticalStack.spacing = 8
            verticalStack.alignment = .fill
            verticalStack.distribution = .fill
            block.addSubview(verticalStack)
            
            let title = UILabel()
            title.translatesAutoresizingMaskIntoConstraints = false
            title.font = UIFont(name: "Rubik-Medium", size: 14) ?? .systemFont(ofSize: 14, weight: .medium)
            title.textColor = .appColorTextDark
            verticalStack.addArrangedSubview(title)
            self.pickupTitleLabel = title
            
            let subtitle = UILabel()
            subtitle.translatesAutoresizingMaskIntoConstraints = false
            subtitle.font = UIFont(name: "Rubik-Regular", size: 14) ?? .systemFont(ofSize: 14)
            subtitle.numberOfLines = 0
            verticalStack.addArrangedSubview(subtitle)
            self.pickupSubtitleLabel = subtitle
            
            let dateBadge = PaddedLabel()
            dateBadge.translatesAutoresizingMaskIntoConstraints = false
            dateBadge.font = UIFont(name: "Rubik-Medium", size: 13) ?? .systemFont(ofSize: 13, weight: .medium)
            dateBadge.textColor = .appColorTextDark
            dateBadge.backgroundColor = .appColorWhite
            dateBadge.layer.cornerRadius = 12
            dateBadge.clipsToBounds = true
            dateBadge.textAlignment = .center
            self.pickupDateLabel = dateBadge
            
            let timeBadge = PaddedLabel()
            timeBadge.translatesAutoresizingMaskIntoConstraints = false
            timeBadge.font = UIFont(name: "Rubik-Medium", size: 13) ?? .systemFont(ofSize: 13, weight: .medium)
            timeBadge.textColor = .appColorTextDark
            timeBadge.backgroundColor = .appColorWhite
            timeBadge.layer.cornerRadius = 12
            timeBadge.clipsToBounds = true
            timeBadge.textAlignment = .center
            self.pickupTimeLabel = timeBadge
            
            let badgeContainer = UIView()
            badgeContainer.translatesAutoresizingMaskIntoConstraints = false
            verticalStack.addArrangedSubview(badgeContainer)
            
            let stack = UIStackView()
            stack.translatesAutoresizingMaskIntoConstraints = false
            stack.axis = .horizontal
            stack.spacing = 8
            stack.alignment = .center
            stack.distribution = .fill
            stack.addArrangedSubview(dateBadge)
            stack.addArrangedSubview(timeBadge)
            badgeContainer.addSubview(stack)
            self.pickupBadgeStackView = stack
            
            self.pickupViewConstraints = [
                verticalStack.leadingAnchor.constraint(equalTo: block.leadingAnchor, constant: 14),
                verticalStack.trailingAnchor.constraint(equalTo: block.trailingAnchor, constant: -14),
                verticalStack.topAnchor.constraint(equalTo: block.topAnchor, constant: 14),
                verticalStack.bottomAnchor.constraint(equalTo: block.bottomAnchor, constant: -14),
                
                stack.leadingAnchor.constraint(equalTo: badgeContainer.leadingAnchor),
                stack.trailingAnchor.constraint(lessThanOrEqualTo: badgeContainer.trailingAnchor),
                stack.topAnchor.constraint(equalTo: badgeContainer.topAnchor),
                stack.bottomAnchor.constraint(equalTo: badgeContainer.bottomAnchor),
                
                dateBadge.heightAnchor.constraint(equalToConstant: 32),
                timeBadge.heightAnchor.constraint(equalToConstant: 32)
            ]
            NSLayoutConstraint.activate(pickupViewConstraints)
        }
    }
    
    private func updatePickupTimeBlockVisibility() {
        guard let currentOrder = vc?.current_order else { return }
        
        let isRestaurantOrShop: Bool
        if let currentPoint = vc?.current_point {
            let section = currentPoint["section"] as? [String: Any]
            let sectionKey = section?["key"] as? String ?? ""
            isRestaurantOrShop = (sectionKey == "restaurant" || sectionKey == "shop")
        } else {
            isRestaurantOrShop = false
        }
        
        if let timeData = currentOrder["time"] as? [String: Any],
           let method = currentOrder["method"] as? String {
            
            let showVal = timeData["show"]
            let show: Bool
            if let b = showVal as? Bool {
                show = b
            } else if let i = showVal as? Int {
                show = (i != 0)
            } else if let s = showVal as? String {
                show = (s == "true" || s == "1")
            } else {
                show = false
            }
            
            if show && isRestaurantOrShop && method == "pickup" {
                setupPickupTimeBlock()
                pickupTimeBlockView?.isHidden = false
                
                let title = timeData["title"] as? String ?? ""
                let subtitle = timeData["subtitle"] as? String ?? ""
                let date = timeData["date"] as? String ?? ""
                let value = timeData["value"] as? String ?? ""
                
                let warningVal = timeData["warning"]
                let warning: Bool
                if let b = warningVal as? Bool {
                    warning = b
                } else if let i = warningVal as? Int {
                    warning = (i != 0)
                } else if let s = warningVal as? String {
                    warning = (s == "true" || s == "1")
                } else {
                    warning = false
                }
                
                pickupTitleLabel?.text = title
                if subtitle.isEmpty {
                    pickupSubtitleLabel?.text = ""
                    pickupSubtitleLabel?.isHidden = true
                } else {
                    pickupSubtitleLabel?.text = subtitle
                    pickupSubtitleLabel?.isHidden = false
                }
                
                if date.isEmpty {
                    pickupDateLabel?.text = ""
                    pickupDateLabel?.isHidden = true
                } else {
                    pickupDateLabel?.text = date
                    pickupDateLabel?.isHidden = false
                }
                
                if value.isEmpty {
                    pickupTimeLabel?.text = ""
                    pickupTimeLabel?.isHidden = true
                } else {
                    pickupTimeLabel?.text = value
                    pickupTimeLabel?.isHidden = false
                }
                
                if date.isEmpty && value.isEmpty {
                    pickupBadgeStackView?.superview?.isHidden = true
                } else {
                    pickupBadgeStackView?.superview?.isHidden = false
                }
                
                if warning {
                    pickupTimeBlockView?.backgroundColor = .appColorRedLight
                    pickupSubtitleLabel?.textColor = .appColorRed
                } else {
                    pickupTimeBlockView?.backgroundColor = .appColorPurpleLight
                    pickupSubtitleLabel?.textColor = .appColorTextMiddle
                }
                
                if let parentStack = contentView.subviews.first(where: { $0 is UIStackView }) as? UIStackView {
                    parentStack.setCustomSpacing(20, after: statusDescLabel)
                    if let pickupView = pickupTimeBlockView {
                        parentStack.setCustomSpacing(30, after: pickupView)
                    }
                }
                
                invalidateCellSize()
                return
            }
        }
        
        pickupTimeBlockView?.isHidden = true
        if let parentStack = contentView.subviews.first(where: { $0 is UIStackView }) as? UIStackView {
            parentStack.setCustomSpacing(4, after: statusDescLabel)
        }
        invalidateCellSize()
    }

    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemPointCell: UITableViewCell {
    @IBOutlet weak var pointNameLabel: UILabel!
    @IBOutlet weak var fromLabel: UILabel!
    @IBOutlet weak var goLabel: UILabel!

    @IBOutlet weak var openPointButton: MKButton!
    @IBAction func openPointButton_Click(_ sender: Any) {
        GloVar.shared.delay(openPointButton.rippleDuration) {
            let point = self.field!["point"] as! [String: Any]
            let point_id = point["id"] as! Int
            if point["level"] as! Int == 1 {
                if (
                    point["offers_type"] as! String == "products" ||
                    point["offers_type"] as! String == "events"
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

    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let point = self.field!["point"] as! [String: Any]
            self.fromLabel.text = setLocale(name: "FROM")
            self.goLabel.text = setLocale(name: "GO")
            self.pointNameLabel.text = point["name"] as? String
            
            if let leftView = self.pointNameLabel.superview,
               let rightView = self.goLabel.superview,
               let containerView = leftView.superview {
                for constraint in containerView.constraints {
                    if (constraint.firstItem === leftView && constraint.secondItem === rightView) ||
                       (constraint.firstItem === rightView && constraint.secondItem === leftView) {
                        if constraint.firstAttribute == .width && constraint.secondAttribute == .width {
                            constraint.isActive = false
                        }
                    }
                }
                
                rightView.setContentHuggingPriority(.required, for: .horizontal)
                rightView.setContentCompressionResistancePriority(.required, for: .horizontal)
                leftView.setContentHuggingPriority(.defaultLow, for: .horizontal)
                leftView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemListHeaderCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["value"] as? String
            self.headerLabel.font = UIFont(name: "Rubik-Medium", size: 16) ?? UIFont.systemFont(ofSize: 16, weight: .medium)
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemDeliveryPaymentCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["label"] as? String
            self.headerLabel.font = UIFont(name: "Rubik-Medium", size: 16) ?? UIFont.systemFont(ofSize: 16, weight: .medium)
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemTwoTextCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["label"] as? String
            self.valueLabel.text = self.field!["value"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class PaddedLabel: UILabel {
    var topInset: CGFloat = 0.0
    var bottomInset: CGFloat = 0.0
    var leftInset: CGFloat = 14.0
    var rightInset: CGFloat = 14.0

    override func drawText(in rect: CGRect) {
        let insets = UIEdgeInsets(top: topInset, left: leftInset, bottom: bottomInset, right: rightInset)
        super.drawText(in: rect.inset(by: insets))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + leftInset + rightInset,
                      height: size.height + topInset + bottomInset)
    }
}

class MyOrderItemTimeDeliveryCell: UITableViewCell {
    let titleLabel = UILabel()
    let valueLabel = UILabel()
    let dividerView = UIView()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = UIFont(name: "Rubik-Medium", size: 16) ?? .systemFont(ofSize: 16, weight: .medium)
        titleLabel.textColor = .appColorTextDark
        contentView.addSubview(titleLabel)
        
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        valueLabel.font = UIFont(name: "Rubik-Regular", size: 14) ?? .systemFont(ofSize: 14)
        valueLabel.textColor = .appColorTextDark
        contentView.addSubview(valueLabel)
        
        dividerView.translatesAutoresizingMaskIntoConstraints = false
        dividerView.backgroundColor = .appColorGrey
        contentView.addSubview(dividerView)
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            
            valueLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            valueLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14),
            valueLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 2),
            valueLabel.bottomAnchor.constraint(equalTo: dividerView.topAnchor, constant: -15),
            
            dividerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            dividerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14),
            dividerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            dividerView.heightAnchor.constraint(equalToConstant: 1)
        ])
    }
    
    func refreshField(field: [String: Any]) {
        let timeData = field["time"] as? [String: Any] ?? [:]
        let title = timeData["title"] as? String ?? ""
        let value = timeData["value"] as? String ?? ""
        
        titleLabel.text = title
        valueLabel.text = value
    }
}


class MyOrderItemItogoCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!

    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = self.field!["label"] as? String
            self.headerLabel.font = UIFont(name: "Rubik-Medium", size: 20) ?? UIFont.systemFont(ofSize: 20, weight: .medium)
            self.valueLabel.text = self.field!["value"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

// ****************************************

class MyOrderItemProductCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.offerImage.cancelLoadingImage()
        self.layoutIfNeeded()
    }

    @IBOutlet weak var offerNameLabel: UILabel!
    @IBOutlet weak var offerQuantityLabel: UILabel!
    @IBOutlet weak var offerPriceLabel: UILabel!
    @IBOutlet weak var offerCountLabel: UILabel!
    @IBOutlet weak var offerImage: DownloadableImageView!
    @IBOutlet weak var offerComboPropertiesLabel: UILabel!
    
    // Constraints для переключения bottom при скрытии/показе combo
    private var comboHeightConstraint: NSLayoutConstraint?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setupDynamicConstraints()
    }
    
    private func setupDynamicConstraints() {
        guard let comboView = offerComboPropertiesLabel.superview,
              let labelsView = offerNameLabel.superview else { return }
        
        comboView.clipsToBounds = true
        // Создаём height constraint на comboView (изначально неактивен = показан)
        comboHeightConstraint = comboView.heightAnchor.constraint(equalToConstant: 0)
        comboHeightConstraint?.isActive = false
        
        // Находим и отключаем исходное равенство для низа offerCountLabel
        for constraint in labelsView.constraints {
            if (constraint.firstItem === offerCountLabel && constraint.firstAttribute == .bottom) ||
               (constraint.secondItem === offerCountLabel && constraint.secondAttribute == .bottom) {
                constraint.isActive = false
            }
        }
        
        // Создаем новое flexible ограничение: labelsView.bottom >= offerCountLabel.bottom + 4.33
        labelsView.bottomAnchor.constraint(greaterThanOrEqualTo: offerCountLabel.bottomAnchor, constant: 4.33).isActive = true
    }
    
    private func showComboProperties(_ show: Bool) {
        let comboView = offerComboPropertiesLabel.superview
        if show {
            comboView?.isHidden = false
            comboHeightConstraint?.isActive = false
        } else {
            comboView?.isHidden = true
            // height = 0 чтобы AutoLayout не считал отступы скрытого view
            comboHeightConstraint?.isActive = true
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        self.prepareForReuse()
        self.field = field
        self.index = index
        self.vc = vc
        
        
        DispatchQueue.main.async(execute: {
            let detail = self.field!["detail"] as? [String: Any]
            let quantity = detail?["quantity"] as? Int
            var unit = ""
            if detail?["unit"] is NSNull {
                unit = ""
            } else {
                unit = detail?["unit"] as? String ?? ""
            }
            let price = self.field!["price"] as? Double
            var price_str = setLocale(name: "FREE")
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as? String
            if price ?? 0 > 0 {
                price_str = String(format: "%g", (price ?? "")) + (symbol ?? "")
            }
            self.offerNameLabel.text = self.field!["offer_name"] as? String
            if unit == "" {
                self.offerQuantityLabel.text = ""
                self.offerQuantityLabel.isHidden = true
            } else {
                self.offerQuantityLabel.text = String(quantity ?? 1) + " " + unit
                self.offerQuantityLabel.isHidden = false
            }
            
            self.offerPriceLabel.text = price_str
            self.offerCountLabel.text = String((self.field!["count"] as? Int ?? 0)) + " " + setLocale(name: "UNIT")
             
            self.offerImage.layer.cornerRadius = 12
            self.offerImage.layer.masksToBounds = true
            
            if let propertyNames = self.field!["property_names"] as? [String], propertyNames.count > 0 {
                self.offerComboPropertiesLabel.text = propertyNames.joined(separator: ", ")
                self.showComboProperties(true)
            } else {
                self.offerComboPropertiesLabel.text = ""
                self.showComboProperties(false)
            }
             
            if let imageUrl = detail?["image"] as? String {
                self.offerImage.downloadToTableView(
                    at: self,
                    urlStr: imageUrl,
                    contentMode: .scaleAspectFill,
                    no_photo: "no_photo_offer.png",
                    image_frame: self.offerImage.frame
                )
            }
            
            self.contentView.layoutIfNeeded()
            self.contentView.setNeedsLayout()
             
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemProductGiftCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.offerImage.cancelLoadingImage()
    }

    @IBOutlet weak var offerNameLabel: UILabel!
    @IBOutlet weak var offerQuantityLabel: UILabel!
    @IBOutlet weak var offerPriceLabel: UILabel!
    @IBOutlet weak var offerCountLabel: UILabel!
    @IBOutlet weak var offerImage: DownloadableImageView!

    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let detail = self.field!["detail"] as! [String: Any]
            let quantity = detail["quantity"] as! String
            let unit = detail["unit"] as! String
            let price = self.field!["price"] as! Double
            var price_str = setLocale(name: "FREE")
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            if price > 0 {
                price_str = String(format: "%g", price) + symbol
            }
            self.offerNameLabel.text = self.field!["offer_name"] as? String
            self.offerQuantityLabel.text = quantity + " " + unit
            self.offerPriceLabel.text = price_str
            self.offerCountLabel.text = String(self.field!["count"] as! Int) + " " + setLocale(name: "UNIT")
        
            self.offerImage.layer.cornerRadius = 12
            self.offerImage.layer.masksToBounds = true

            self.prepareForReuse()
            self.offerImage.downloadToTableView(
                at: self,
                urlStr: detail["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: self.offerImage.frame
            )
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

// ****************************************

class MyOrderItemServiceCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.offerImage.cancelLoadingImage()
    }

    @IBOutlet weak var offerNameLabel: UILabel!
    @IBOutlet weak var offerQuantityLabel: UILabel!
    @IBOutlet weak var offerPriceLabel: UILabel!
    @IBOutlet weak var offerCountLabel: UILabel!
    @IBOutlet weak var offerImage: DownloadableImageView!

    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let detail = self.field!["detail"] as! [String: Any]
            let quantity = detail["quantity"] is NSNull ? "1" : detail["quantity"] as! String
            var unit = ""
            if detail["unit"] is NSNull {
                unit = ""
            } else {
                unit = detail["unit"] as! String
            }
            let price = self.field!["price"] as! Double
            var price_str = setLocale(name: "FREE")
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            if price > 0 {
                price_str = String(format: "%g", price) + symbol
            }
            self.offerNameLabel.text = self.field!["offer_name"] as? String
            if unit == "" {
                self.offerQuantityLabel.text = ""
            } else {
                self.offerQuantityLabel.text = quantity + " " + unit
            }
            self.offerPriceLabel.text = price_str
            self.offerCountLabel.text = String(self.field!["count"] as! Int) + " " + setLocale(name: "UNIT")
            
            self.offerImage.layer.cornerRadius = 12
            self.offerImage.layer.masksToBounds = true

            self.prepareForReuse()
            self.offerImage.downloadToTableView(
                at: self,
                urlStr: detail["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: self.offerImage.frame
            )
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemServiceGiftCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.offerImage.cancelLoadingImage()
    }

    @IBOutlet weak var offerNameLabel: UILabel!
    @IBOutlet weak var offerQuantityLabel: UILabel!
    @IBOutlet weak var offerPriceLabel: UILabel!
    @IBOutlet weak var offerCountLabel: UILabel!
    @IBOutlet weak var offerImage: DownloadableImageView!

    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc

        DispatchQueue.main.async(execute: {
        let detail = self.field!["detail"] as! [String: Any]
        let quantity = detail["quantity"] is NSNull ? "1" : detail["quantity"] as! String
        let unit = detail["unit"] as! String
        let price = self.field!["price"] as! Double
        var price_str = setLocale(name: "FREE")
        let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
        if price > 0 {
            price_str = String(format: "%g", price) + symbol
        }
        self.offerNameLabel.text = self.field!["offer_name"] as? String
        self.offerQuantityLabel.text = quantity + " " + unit
        self.offerPriceLabel.text = price_str
        self.offerCountLabel.text = String(self.field!["count"] as! Int) + " " + setLocale(name: "UNIT")
        
            self.offerImage.layer.cornerRadius = 12
            self.offerImage.layer.masksToBounds = true

            self.prepareForReuse()
            self.offerImage.downloadToTableView(
                at: self,
                urlStr: detail["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: self.offerImage.frame
            )
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

// ****************************************

class MyOrderItemEventCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.offerImage.cancelLoadingImage()
    }

    @IBOutlet weak var offerNameLabel: UILabel!
    @IBOutlet weak var offerDateLabel: UILabel!
    @IBOutlet weak var offerTimeLabel: UILabel!
    @IBOutlet weak var offerImage: DownloadableImageView!

    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let detail = self.field!["detail"] as! [String: Any]
            let image = detail["image"] as! String
            let date = getDateFromFormatString(
                date_str: self.vc!.current_order!["event_date"] as! String,
                format_string: "yyyy-MM-dd"
            )
            let date_str = getFormatStringFromDate(
                date: date!,
                format_string: "dd.MM.yyyy"
            )
            
            self.offerNameLabel.text = self.field!["offer_name"] as? String
            self.offerDateLabel.text = setLocale(name: "DATE_LABEL") + ": " + date_str
            self.offerTimeLabel.text = self.vc!.current_order!["event_time"] as? String
            
            self.offerImage.layer.cornerRadius = 12
            self.offerImage.layer.masksToBounds = true

            self.prepareForReuse()
            self.offerImage.downloadToTableView(
                at: self,
                urlStr: image,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: self.offerImage.frame
            )
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemEventVariantCell: UITableViewCell {
    @IBOutlet weak var offerVariantNameLabel: UILabel!
    @IBOutlet weak var offerVariantPriceLabel: UILabel!
    @IBOutlet weak var offerVariantCountLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let price = self.field!["price"] as! Double
            var price_str = setLocale(name: "FREE")
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            if price > 0 {
                price_str = String(format: "%g", price) + symbol
            }
            self.offerVariantNameLabel.text = self.field!["variant_name"] as? String
            self.offerVariantPriceLabel.text = price_str
            self.offerVariantCountLabel.text = String(self.field!["count"] as! Int) + " " + setLocale(name: "UNIT")
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemEventVariantGiftCell: UITableViewCell {
    @IBOutlet weak var offerVariantNameLabel: UILabel!
    @IBOutlet weak var offerVariantPriceLabel: UILabel!
    @IBOutlet weak var offerVariantCountLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let price = self.field!["price"] as! Double
            var price_str = setLocale(name: "FREE")
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            if price > 0 {
                price_str = String(format: "%g", price) + symbol
            }
            self.offerVariantNameLabel.text = self.field!["variant_name"] as? String
            self.offerVariantPriceLabel.text = price_str
            self.offerVariantCountLabel.text = String(self.field!["count"] as! Int) + " " + setLocale(name: "UNIT")
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

// ****************************************

class MyOrderItemButtonCell: UITableViewCell {
    @IBOutlet weak var actionButton: MKButton!
    @IBAction func actionButton_Click(_ sender: Any) {
        GloVar.shared.delay(actionButton.rippleDuration) {

            // Disable button to prevent double-tap
            self.actionButton.isEnabled = false

            switch self.field!["name"] as! String {
            case "payment_button":
                DispatchQueue.main.async(execute: {
                    self.vc!.payment_url_str = self.vc!.current_order!["payment_url"] as? String ?? ""
                    self.vc!.payment_success_str = self.vc!.current_order!["payment_success"] as? String ?? ""
                    self.vc!.payment_failure_str = self.vc!.current_order!["payment_failure"] as? String ?? ""
                    
                    self.vc!.startPaymentSession(
                        url: self.vc!.payment_url_str,
                        successUrl: self.vc!.payment_success_str,
                        failureUrl: self.vc!.payment_failure_str
                    ) { [weak self] in
                        self?.actionButton.isEnabled = true
                    }
                })
                break
            case "download_button":
                DispatchQueue.main.async(execute: {
                    var file_url = ""
                    let order_number = String(self.vc!.current_order!["number"] as! Int)
                    let documentDirectory = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
                    let format_datetime = DateFormatter()
                    format_datetime.dateFormat = "ddMMyyyyHHmmss"
                    let dt: Date? = Date()
                    let dt_str = format_datetime.string(from: dt!)
                    var file_name = "N" + order_number + "_" + dt_str + ".pdf"
                    
                    if self.vc!.current_order!["ticket_url"] as! String != "" {
                        file_url = self.vc!.current_order!["ticket_url"] as! String
                        file_name = "yaberry_ticket_" + file_name
                    } else {
                        file_url = self.vc!.current_order!["coupon_url"] as! String
                        file_name = "yaberry_coupon_" + file_name
                    }
                    let server = Server()
                    server.getFileFromServer(
                        url_string: file_url,
                        req_type: "GET",
                        req: "",
                        file_name: file_name,
                        file_directory: documentDirectory,
                        result: {file_data in
                            let answer = file_data!["answer"] as! String
                            let folder = file_data!["folder"] as! String
                            let file = file_data!["file"] as! String
                            let error = file_data!["error"] as! String
                            
                            DispatchQueue.main.async(execute: {
                                // Re-enable button after download completes
                                self.actionButton.isEnabled = true

                                if (answer == "ok") {

                                    let dc = UIDocumentInteractionController(url: URL(fileURLWithPath: folder + "/" + file))
                                    dc.delegate = self.vc!
                                    dc.presentPreview(animated: true)

                                } else {
                                    self.vc!.showErrorAlert(error: error)
                                }
                            })
                        })
                })
                break
            case "rate_button":
                DispatchQueue.main.async(execute: {
                    self.vc!.showRateBottomSheet()
                    // Re-enable button after showing rate sheet
                    self.actionButton.isEnabled = true
                })
                break
            default:
                // Re-enable button for any other case
                self.actionButton.isEnabled = true
                break
            }
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            switch self.field!["name"] as! String {
            case "payment_button", "payment_button_iban":
                self.actionButton.setTitle(setLocale(name: "GO_TO_PAYMENT"), for: .normal)
                break
            case "download_button":
                if self.vc!.current_order!["ticket_url"] as! String != "" {
                    self.actionButton.setTitle(setLocale(name: "DOWNLOAD_TICKET"), for: .normal)
                } else {
                    self.actionButton.setTitle(setLocale(name: "GET_COUPON"), for: .normal)
                }
                break
            case "rate_button":
                self.actionButton.setTitle(setLocale(name: "RATE_ORDER"), for: .normal)
                break
            default:
                break
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemDeliveryCodeCell: UITableViewCell {
    @IBOutlet weak var orderCodeTitleLabel: UILabel!
    
    @IBOutlet weak var code1Label: UILabel!
    @IBOutlet weak var code2Label: UILabel!
    @IBOutlet weak var code3Label: UILabel!
    @IBOutlet weak var code4Label: UILabel!
    
    @IBOutlet weak var orderDescTitleLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: ProfileMyOrderItemViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.orderCodeTitleLabel.text = setLocale(name: "COURIER_CODE")
            self.orderDescTitleLabel.text = setLocale(name: "DESC_COURIER_CODE")
            
            let codeString = String(field["code"] as! Int)

            self.code1Label.text = codeString.count >= 1 ? String(codeString[codeString.index(codeString.startIndex, offsetBy: 0)]) : ""
            self.code2Label.text = codeString.count >= 2 ? String(codeString[codeString.index(codeString.startIndex, offsetBy: 1)]) : ""
            self.code3Label.text = codeString.count >= 3 ? String(codeString[codeString.index(codeString.startIndex, offsetBy: 2)]) : ""
            self.code4Label.text = codeString.count >= 4 ? String(codeString[codeString.index(codeString.startIndex, offsetBy: 3)]) : ""

        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: ProfileMyOrderItemViewController?
}

class MyOrderItemSpacerCell: UITableViewCell {
    func refreshField(field: [String: Any]) {
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        selectionStyle = .none
    }
}

// ****************************************

class ProfileMyOrderItemViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate, UIDocumentInteractionControllerDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "ProfileMyOrderItemVC"
    
    var IS_SHOWN = false
    
    var order_id: Int = 0
    var current_order: [String: Any]?
    var current_point: [String: Any]?
    var rating = "0"
    
    fileprivate var payment_url_str: String = ""
    fileprivate var payment_success_str: String = ""
    fileprivate var payment_failure_str: String = ""
    private var authSession: ASWebAuthenticationSession?
    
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
        
        // Настройка таблицы для автоматической высоты ячеек
        table_view.rowHeight = UITableView.automaticDimension
        table_view.estimatedRowHeight = 120
        
        table_view.register(MyOrderItemTimeDeliveryCell.self, forCellReuseIdentifier: "my_order_item_time_delivery_cell")
        table_view.register(MyOrderItemSpacerCell.self, forCellReuseIdentifier: "my_order_item_spacer_cell")
        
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
        
        let profile = Profile()
        let cabinet_token = profile.getCabinetToken()
        if cabinet_token == "" {
            self.backFunction()
            return
        }

        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        self.getMyOrderItem()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        IS_SHOWN = false
        //APP_IMAGE_CACHE.removeAllObjects()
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
    private lazy var paymentManager = PaymentSessionManager(presentationContext: self)
    func startPaymentSession(url: String, successUrl: String, failureUrl: String, completion: (() -> Void)? = nil) {
        paymentManager.start(config: .init(
            url: url,
            successUrl: successUrl,
            failureUrl: failureUrl,
            onSuccess: { [weak self] in self?.getMyOrderItem() },
            onFailure: nil,
            onComplete: completion
        ))
    }

    func showRateBottomSheet() {
        DispatchQueue.main.async(execute: {
            let point = self.current_order!["point"] as! [String: Any]
            let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "BottomSheetRatingVC") as! BottomSheetRatingViewController
            smallVC.parentVC = self
            smallVC.order_id = String(self.order_id)
            smallVC.point_name = point["name"] as! String
            smallVC.transitioningDelegate = self
            smallVC.modalPresentationStyle = .custom
            self.present(smallVC, animated: true, completion: nil)
        })
    }
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        //if segue.destination is BottomSheetCountryListViewController {
            segue.destination.transitioningDelegate = self
            segue.destination.modalPresentationStyle = .custom
        //}
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************

    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        
    }
    
    func getMyOrderItem() {
        DispatchQueue.main.async(execute: {
            self.LIST = Array<[String: Any]>()
            self.table_view.reloadData()
        })
        
        let profile = Profile()
        profile.getProfileOrderItemFromServer(
            activity: self,
            order_id: String(self.order_id),
            params: "",
            success: {order_data in
                self.current_order = order_data
                let pointDict = self.current_order!["point"] as! [String: Any]
                
                var params = [String: Any]()
                params["lat"] = pointDict["lat"] as? String ?? ""
                params["lng"] = pointDict["lng"] as? String ?? ""
                
                let pointId = String(pointDict["id"] as! Int)
                let pointModel = Point()
                pointModel.getPointItemFromServer(
                    activity: self,
                    id: pointId,
                    params: params,
                    success: {point_data in
                        DispatchQueue.main.async(execute: {
                            self.current_point = point_data
                            self.headerLabel.text = pointDict["name"] as? String
                            self.refreshMyOrderItem()
                        })
                    },
                    error: {error in
                        self.showErrorAlert(error: error)
                    }
                )
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func refreshMyOrderItem() {
        DispatchQueue.main.async(execute: {
            self.LIST = Array<[String: Any]>()

            let point = self.current_order!["point"] as! [String: Any]
            let payment = self.current_order!["payment"] as! [String: Any]
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            let isRestaurantOrShop: Bool
            if let currentPoint = self.current_point {
                let section = currentPoint["section"] as? [String: Any]
                let sectionKey = section?["key"] as? String ?? ""
                isRestaurantOrShop = (sectionKey == "restaurant" || sectionKey == "shop")
            } else {
                isRestaurantOrShop = false
            }
            // Заказ
            let number = String(self.current_order!["number"] as! Int)
            let order_field = [
                "cell": "my_order_item_order_cell",
                "height": CGFloat(0),
                "name": "order_field",
                "number": setLocale(name: "ORDER") + " #" + number,
                "date": self.current_order!["date"] as! String
            ] as [String : Any]
            self.LIST.append(order_field)
            
            var hasCourierCode = false
            if let code = self.current_order?["delivery_code"] as? Int {
                hasCourierCode = true
                let spacer = [
                    "cell": "my_order_item_spacer_cell",
                    "height": CGFloat(10)
                ] as [String : Any]
                self.LIST.append(spacer)
                
                let delivery_code = [
                    "cell": "my_order_item_delivery_code_cell",
                    "height": CGFloat(0),
                    "code": code
                ] as [String : Any]
                
                self.LIST.append(delivery_code)
            }
            
            // Статус доставки курьером
            let methodCode = self.current_order?["method"] as? String
            let hasDelivery = point["has_delivery"] as? Bool ?? false
            let shouldShowStatus: Bool
            if methodCode == nil {
                shouldShowStatus = hasDelivery
            } else {
                shouldShowStatus = isRestaurantOrShop
            }
            
            if shouldShowStatus {
                if !hasCourierCode {
                    let spacer = [
                        "cell": "my_order_item_spacer_cell",
                        "height": CGFloat(10)
                    ] as [String : Any]
                    self.LIST.append(spacer)
                }
                
                let delivery_status_field = [
                    "cell": "my_order_item_status_cell",
                    "height": CGFloat(0),
                    "name": "order_field"
                ] as [String : Any]
                self.LIST.append(delivery_status_field)
                
                let spacer = [
                    "cell": "my_order_item_spacer_cell",
                    "height": CGFloat(10)
                ] as [String : Any]
                self.LIST.append(spacer)
            } else {
                let spacer = [
                    "cell": "my_order_item_spacer_cell",
                    "height": CGFloat(10)
                ] as [String : Any]
                self.LIST.append(spacer)
            }
            
            // Заведение
            var point_field = self.current_order!
            point_field["cell"] = "my_order_item_point_cell"
            point_field["height"] = CGFloat(0)
            point_field["name"] = "point_field"
            self.LIST.append(point_field)
            
            // Адрес
            var addressText = ""
            if methodCode == "pickup" && isRestaurantOrShop {
                let city = self.current_order!["city"] as? [String: Any]
                let cityName = city?["name"] as? String ?? ""
                let pointStreet = point["street"] as? String ?? ""
                let pointHouse = point["house"] as? String ?? ""
                addressText = "\(cityName), \(pointStreet), \(pointHouse)"
            } else {
                addressText = self.current_order!["address"] as? String ?? ""
            }
            
            if !addressText.isEmpty {
                let address_field = [
                    "cell": "my_order_item_order_cell",
                    "height": CGFloat(0),
                    "name": "address_field",
                    "label": setLocale(name: "ADDRESS"),
                    "value": addressText,
                    "withSeparator": true
                ] as [String : Any]
                self.LIST.append(address_field)
                
                let spacer = [
                    "cell": "my_order_item_spacer_cell",
                    "height": CGFloat(20)
                ] as [String : Any]
                self.LIST.append(spacer)
            }
            
            // Время доставки
            if let timeData = self.current_order?["time"] as? [String: Any],
               let method = self.current_order?["method"] as? String {
                
                let showVal = timeData["show"]
                let show: Bool
                if let b = showVal as? Bool {
                    show = b
                } else if let i = showVal as? Int {
                    show = (i != 0)
                } else if let s = showVal as? String {
                    show = (s == "true" || s == "1")
                } else {
                    show = false
                }
                
                if show && method == "delivery" {
                    let delivery_time_field = [
                        "cell": "my_order_item_time_delivery_cell",
                        "height": CGFloat(0),
                        "time": timeData
                    ] as [String : Any]
                    self.LIST.append(delivery_time_field)
                }
            }
            
            
            // Состав заказа - заголовок
            let list_header_field = [
                "cell": "my_order_item_list_header_cell",
                "height": CGFloat(20),
                "name": "list_header_field",
                "value": setLocale(name: "ORDER_LIST")
            ] as [String : Any]
            self.LIST.append(list_header_field)

            // Состав заказа
            var items_cost = 0.0
            switch point["offers_type"] as! String {
            case "products":
                items_cost = self.refreshOrderProductItems()
                break
            case "services":
                items_cost = self.refreshOrderServiceItems()
                break
            case "events":
                items_cost = self.refreshOrderEventItems()
                break
            default:
                break
            }
            
            // Заголовок - Доставка и оплата
            var delivery_payment_label = setLocale(name: "INFO_AND_PAYMENT")
            let delivery_payment_field = [
                "cell": "my_order_item_delivery_payment_cell",
                "height": CGFloat(20),
                "name": "delivery_payment_field",
                "label": setLocale(name: "INFO_AND_PAYMENT")
            ] as [String : Any]
            self.LIST.append(delivery_payment_field)
            
            // Тип оплаты
            let payment_method_field = [
                "cell": "my_order_item_two_text_cell",
                "height": CGFloat(44),
                "name": "payment_method_field",
                "label": setLocale(name: "PAYMENT_METHOD"),
                "value": payment["name"] as! String
            ] as [String : Any]
            self.LIST.append(payment_method_field)
            
            // Стоимость товаров
            let cost_field = [
                "cell": "my_order_item_two_text_cell",
                "height": CGFloat(44),
                "name": "cost_field",
                "label": setLocale(name: "COST"),
                "value": String(format: "%g", items_cost) + symbol
            ] as [String : Any]
            self.LIST.append(cost_field)
            
            // Скидка
            let discount_field = [
                "cell": "my_order_item_two_text_cell",
                "height": CGFloat(44),
                "name": "discount_field",
                "label": setLocale(name: "DISCOUNT"),
                "value": String(format: "%g", self.current_order!["cost_discount"] as! Double) + symbol
            ] as [String : Any]
            self.LIST.append(discount_field)
            
            // Доставка
            let isPickUp = methodCode == "pickup"
            
            if point["has_delivery"] as! Bool && !isPickUp {
                var delivery_cost = String(format: "%g", self.current_order!["delivery_cost"] as! Double) + symbol
                if self.current_order!["delivery_cost"] as! Double == 0.0 {
                    delivery_cost = setLocale(name: "FREE")
                }
                let delivery_field = [
                    "cell": "my_order_item_two_text_cell",
                    "height": CGFloat(44),
                    "name": "delivery_field",
                    "label": setLocale(name: "DELIVERY"),
                    "value": delivery_cost
                ] as [String : Any]
                self.LIST.append(delivery_field)
            }
            
            // Итого
            let itogo_field = [
                "cell": "my_order_item_itogo_cell",
                "height": CGFloat(50),
                "name": "itogo_field",
                "label": setLocale(name: "TOTAL"),
                "value": String(format: "%g", self.current_order!["cost"] as! Double) + symbol
            ] as [String : Any]
            self.LIST.append(itogo_field)
            
           
            
            // Кнопка - перейти к оплате
            if (
                self.current_order!["status_key"] as! String != "canceled" &&
                self.current_order!["status_key"] as! String != "delivered"
            ) {
                if self.current_order!["payment_online"] as! Bool && self.current_order!["payment_paid"] as! Bool == false && payment["code"] as? String != "cash" {
                    let payment_button = [
                        "cell": "my_order_item_button_cell",
                        "height": CGFloat(0),
                        "name": "payment_button"
                    ] as [String : Any]
                    self.LIST.append(payment_button)
                }
            }
            
            if let payment = self.current_order!["payment"] as? [String: Any],
               !(payment["isPaid"] as? Bool ?? false) && (payment["code"] as? String) != "cash" && (payment["code"] as? String) != "online" && (payment["code"] as? String) ==
            "iban" {
                let payment_button = [
                    "cell": "my_order_item_button_cell",
                    "height": CGFloat(0),
                    "name": "payment_button_iban"
                ] as [String : Any]
                self.LIST.append(payment_button)
            }
            
            
            // Кнопка - скачать (купон/билет)
            if (
                self.current_order!["ticket_url"] as! String != "" ||
                self.current_order!["coupon_url"] as! String != ""
            ) {
                let download_button = [
                    "cell": "my_order_item_button_cell",
                    "height": CGFloat(0),
                    "name": "download_button"
                ] as [String : Any]
                self.LIST.append(download_button)
            }
            
            // Кнопка - оценить заказ
            if self.current_order!["rate_enabled"] as! Bool {
                let payment_button = [
                    "cell": "my_order_item_button_cell",
                    "height": CGFloat(0),
                    "name": "rate_button"
                ] as [String : Any]
                self.LIST.append(payment_button)
            }
            
            self.table_view.reloadData()
        })
    }
    
    func refreshOrderProductItems() -> Double {
        var items_cost = 0.0
        
        let items_group = self.current_order!["items_group"] as! [String: Any]
        let items_created = items_group["created"] as! Array<[String: Any]>
        if items_created.count > 0 {
            for i in 0...items_created.count - 1 {
                var item = items_created[i]
                if item["is_gift"] as! Bool {
                    item["cell"] = "my_order_item_product_gift_cell"
                } else {
                    item["cell"] = "my_order_item_product_cell"
                }
                item["height"] = CGFloat(0)
                let cost = item["cost"] as! Double
                items_cost = items_cost + cost
                self.LIST.append(item)
            }
        }
        
        if items_group["removed"] != nil {
            let items_remover = items_group["removed"] as! Array<[String: Any]>
            if items_remover.count > 0 {
                
                // Удаленные - заголовок
                let list_header_field = [
                    "cell": "my_order_item_list_header_cell",
                    "height": CGFloat(20),
                    "name": "list_header_field",
                    "value": setLocale(name: "DELETED")
                ] as [String : Any]
                self.LIST.append(list_header_field)
                
                for i in 0...items_remover.count - 1 {
                    var item = items_remover[i]
                    if item["is_gift"] as! Bool {
                        item["cell"] = "my_order_item_product_gift_cell"
                    } else {
                        item["cell"] = "my_order_item_product_cell"
                    }
                    item["height"] = CGFloat(0)
                    self.LIST.append(item)
                }
            }
        }
        
        if items_group["added"] != nil {
            let items_added = items_group["added"] as! Array<[String: Any]>
            if items_added.count > 0 {
                
                // Добавленные - заголовок
                let list_header_field = [
                    "cell": "my_order_item_list_header_cell",
                    "height": CGFloat(20),
                    "name": "list_header_field",
                    "value": setLocale(name: "ADDED")
                ] as [String : Any]
                self.LIST.append(list_header_field)
                
                for i in 0...items_added.count - 1 {
                    var item = items_added[i]
                    if item["is_gift"] as! Bool {
                        item["cell"] = "my_order_item_product_gift_cell"
                    } else {
                        item["cell"] = "my_order_item_product_cell"
                    }
                    item["height"] = CGFloat(0)
                    let cost = item["cost"] as! Double
                    items_cost = items_cost + cost
                    self.LIST.append(item)
                }
            }
        }

        return items_cost
    }
    
    func refreshOrderServiceItems() -> Double {
        var items_cost = 0.0
                
        let items = self.current_order!["items"] as! Array<[String: Any]>
        if items.count > 0 {
            for i in 0...items.count - 1 {
                var item = items[i]
                if item["is_gift"] as! Bool {
                    item["cell"] = "my_order_item_service_gift_cell"
                } else {
                    item["cell"] = "my_order_item_service_cell"
                }
                item["height"] = CGFloat(0)
                let cost = item["cost"] as! Double
                items_cost = items_cost + cost
                self.LIST.append(item)
            }
        }
        
        return items_cost
    }
    
    func refreshOrderEventItems() -> Double {
        var items_cost = 0.0
        
        let items = self.current_order!["items"] as! Array<[String: Any]>
        if items.count > 0 {
            for i in 0...items.count - 1 {
                
                if i == 0 {
                    var event_item = items[i]
                    event_item["cell"] = "my_order_item_event_cell"
                    event_item["height"] = CGFloat(0)
                    
                    self.LIST.append(event_item)
                }
                
                var item = items[i]
                if item["is_gift"] as! Bool {
                    item["cell"] = "my_order_item_event_variant_gift_cell"
                } else {
                    item["cell"] = "my_order_item_event_variant_cell"
                }
                item["height"] = CGFloat(0)
                let cost = item["cost"] as! Double
                items_cost = items_cost + cost
                self.LIST.append(item)
            }
        }
        
        return items_cost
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
        case "my_order_item_order_cell":
            (cell as! MyOrderItemCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_point_cell":
            (cell as! MyOrderItemPointCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_list_header_cell":
            (cell as! MyOrderItemListHeaderCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_delivery_payment_cell":
            (cell as! MyOrderItemDeliveryPaymentCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_two_text_cell":
            (cell as! MyOrderItemTwoTextCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_itogo_cell":
            (cell as! MyOrderItemItogoCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        
        case "my_order_item_time_delivery_cell":
            (cell as! MyOrderItemTimeDeliveryCell).refreshField(field: row)
            break
        case "my_order_item_product_cell":
            (cell as! MyOrderItemProductCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_product_gift_cell":
            (cell as! MyOrderItemProductGiftCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_service_cell":
            (cell as! MyOrderItemServiceCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_service_gift_cell":
            (cell as! MyOrderItemServiceGiftCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_event_cell":
            (cell as! MyOrderItemEventCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_event_variant_cell":
            (cell as! MyOrderItemEventVariantCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_event_variant_gift_cell":
            (cell as! MyOrderItemEventVariantGiftCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_button_cell":
            (cell as! MyOrderItemButtonCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_status_cell":
            (cell as! MyOrderItemStatusCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_delivery_code_cell":
            (cell as! MyOrderItemDeliveryCodeCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "my_order_item_spacer_cell":
            (cell as! MyOrderItemSpacerCell).refreshField(field: row)
            break
        default:
            break
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

    }
    // ******************************************
    // СПИСОК (КОНЕЦ)
    // ******************************************

    // ******************************************
    // PDF (НАЧАЛО)
    // ******************************************
    
    func documentInteractionControllerViewControllerForPreview(_ controller: UIDocumentInteractionController) -> UIViewController {
        //return self
        if let navigationController = self.navigationController {
            return navigationController
        } else {
            return self
        }
        
    }

    func documentInteractionControllerViewForPreview(_ controller: UIDocumentInteractionController) -> UIView? {
        return self.view
    }

    func documentInteractionControllerRectForPreview(_ controller: UIDocumentInteractionController) -> CGRect {
        return self.view.frame
    }
    // ******************************************
    // PDF (КОНЕЦ)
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

extension ProfileMyOrderItemViewController: BonsaiControllerDelegate {
    
    // return the frame of your Bonsai View Controller
    func frameOfPresentedView(in containerViewFrame: CGRect) -> CGRect {
        
        return CGRect(
            origin: CGPoint(
                x: 0,
                y: containerViewFrame.height - 350 /* containerViewFrame.height / 4 */
            ),
            size: CGSize(
                width: containerViewFrame.width,
                height: 350 /* containerViewFrame.height / (4/3) */
            )
        )
    }
    
    // return a Bonsai Controller with SlideIn or Bubble transition animator
    func presentationController(forPresented presented: UIViewController, presenting: UIViewController?, source: UIViewController) -> UIPresentationController? {
    
        /// With Background Color ///
    
        // Slide animation from .left, .right, .top, .bottom
        return BonsaiController(fromDirection: .bottom, backgroundColor: UIColor(white: 0, alpha: 0.5), presentedViewController: presented, delegate: self)
        
        // or Bubble animation initiated from a view
        //return BonsaiController(fromView: yourOriginView, backgroundColor: UIColor(white: 0, alpha: 0.5), presentedViewController: presented, delegate: self)
    
    
        /// With Blur Style ///
        
        // Slide animation from .left, .right, .top, .bottom
        //return BonsaiController(fromDirection: .bottom, blurEffectStyle: .light, presentedViewController: presented, delegate: self)
        
        // or Bubble animation initiated from a view
        //return BonsaiController(fromView: yourOriginView, blurEffectStyle: .dark,  presentedViewController: presented, delegate: self)
    }
}

extension ProfileMyOrderItemViewController: ASWebAuthenticationPresentationContextProviding {
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        return self.view.window ?? UIWindow()
    }
}

