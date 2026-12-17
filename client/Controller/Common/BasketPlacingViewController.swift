//
//  BasketPlacingViewController.swift
//  client
//
//  Created by Nurlan Baimbetov on 13.08.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import BonsaiController

class BasketPlacingBonusesCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPlacingViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            switch self.field!["name"] as! String {
            case "bonus":
                self.headerLabel.text = setLocale(name: "WRITE_OFF")
                self.valueLabel.text = String(format: "%g", self.vc!.current_order!["bonus"] as! Double)
                break
            case "cashback":
                self.headerLabel.text = setLocale(name: "ADD_BONUSES")
                self.valueLabel.text = "+" + String(format: "%g", self.vc!.current_order!["cashback"] as! Double)
                break
            default:
                break
            }
        })
        
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPlacingViewController?
}


class BasketPlacingPointNameCell: UITableViewCell {
    private weak var nameLabel: UILabel?
    private weak var methodLabel: UILabel?
    private var nameBottomConstraint: NSLayoutConstraint?
    private var methodLabelConstraints: [NSLayoutConstraint] = []

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .appColorWhite
        selectionStyle = .none
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        let name = UILabel()
        name.font = UIFont(name: "Rubik-Medium", size: 18)
        name.textColor = UIColor.appColorTextDark
        name.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(name)

        NSLayoutConstraint.activate([
            name.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            name.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            name.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20)
        ])
        
        let bottom = name.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        self.nameBottomConstraint = bottom

        self.nameLabel = name
    }

    func refreshField(field: [String: Any], index: Int, vc: BasketPlacingViewController) {
        self.nameLabel?.text = vc.current_order?["name"] as? String

        let method = vc.current_order?["method"] as? String
        let offersType = vc.current_order?["offers_type"] as? String ?? ""
        let isProducts = (offersType == "products" || offersType.isEmpty)

        if let method = method, isProducts {
            nameBottomConstraint?.isActive = false
            // method label below name
            if self.methodLabel == nil {
                let label = UILabel()
                label.font = UIFont(name: "Rubik-Regular", size: 14)
                label.textColor = UIColor.appColorTextDark
                label.translatesAutoresizingMaskIntoConstraints = false
                contentView.addSubview(label)
                methodLabelConstraints = [
                    label.leadingAnchor.constraint(equalTo: self.nameLabel!.leadingAnchor),
                    label.trailingAnchor.constraint(equalTo: self.nameLabel!.trailingAnchor),
                    label.topAnchor.constraint(equalTo: self.nameLabel!.bottomAnchor, constant: 6),
                    label.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
                ]
                self.methodLabel = label
            }
            NSLayoutConstraint.activate(methodLabelConstraints)
            self.methodLabel?.isHidden = false
            self.methodLabel?.text = method == "pickup" ? setLocale(name: "PICKUP") : setLocale(name: "DELIVERY")
        } else {
            NSLayoutConstraint.deactivate(methodLabelConstraints)
            self.methodLabel?.isHidden = true
            self.methodLabel?.text = ""
            nameBottomConstraint?.isActive = true
        }
    }
}

class BasketPlacingPickupAddressCell: UITableViewCell {
    private weak var headerLabel: UILabel?
    private weak var addressLabel: UILabel?
    private weak var copyButton: UIButton?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .appColorWhite
        selectionStyle = .none
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        let header = UILabel()
        header.font = UIFont(name: "Rubik-Regular", size: 14)
        header.textColor = UIColor.appColorTextMiddle
        header.text = setLocale(name: "GET_HERE")
        header.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(header)

        let address = UILabel()
        address.font = UIFont(name: "Rubik-Regular", size: 16)
        address.textColor = UIColor.appColorTextDark
        address.numberOfLines = 0
        address.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(address)

        let copy = UIButton(type: .system)
        if #available(iOS 13.0, *) {
            copy.setImage(UIImage(named: "copy_icon")?.withTintColor(.appColorTextDark, renderingMode: .alwaysOriginal), for: .normal)
        } else {
            copy.setImage(UIImage(named: "copy_icon"), for: .normal)
        }
        copy.translatesAutoresizingMaskIntoConstraints = false
        copy.addTarget(self, action: #selector(copyAddress), for: .touchUpInside)
        contentView.addSubview(copy)

        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            header.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            header.trailingAnchor.constraint(equalTo: copy.leadingAnchor, constant: -8),

            address.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 2),
            address.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            address.trailingAnchor.constraint(equalTo: copy.leadingAnchor, constant: -8),
            address.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),

            copy.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            copy.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            copy.widthAnchor.constraint(equalToConstant: 28),
            copy.heightAnchor.constraint(equalToConstant: 28)
        ])

        self.headerLabel = header
        self.addressLabel = address
        self.copyButton = copy
    }

    @objc private func copyAddress() {
        guard let address = addressLabel?.text, !address.isEmpty else { return }

        var fullAddress = address
        if let vc = vc,
           let lat = vc.current_order?["lat"],
           let lng = vc.current_order?["lng"],
           !(lat is NSNull),
           !(lng is NSNull) {
            fullAddress += ", (\(lat), \(lng))"
        }

        UIPasteboard.general.string = fullAddress
        self.vc?.showToast(text: "Адрес скопирован")
    }

    func refreshField(field: [String: Any], index: Int, vc: BasketPlacingViewController) {
        self.field = field
        self.index = index
        self.vc = vc

        let city: String
        if let cityDict = self.vc!.current_order?["city"] as? [String: Any] {
            city = cityDict["name"] as? String ?? ""
        } else {
            city = self.vc!.current_order?["city"] as? String ?? ""
        }
        let region = self.vc!.current_order?["region"] as? String ?? ""
        let street = self.vc!.current_order?["street"] as? String ?? ""
        let house = self.vc!.current_order?["house"] as? String ?? ""
        var addressString = [city, region, street, house].filter { !$0.isEmpty }.joined(separator: ", ")
        if addressString.isEmpty {
            addressString = self.vc!.current_order?["address"] as? String ?? ""
        }
        self.addressLabel?.text = addressString
        self.contentView.setNeedsLayout()
        self.contentView.layoutIfNeeded()
    }

    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPlacingViewController?
}

class BasketPlacingAddressCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPlacingViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setLocale(name: "ADDRESS")
            self.valueLabel.text = self.vc!.current_default_delivery_address!["address"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPlacingViewController?
}

class BasketPlacingTwoFieldCell: UITableViewCell {
    @IBOutlet weak var header1Label: UILabel!
    @IBOutlet weak var textField1: UITextField!
    @IBAction func textField1_Change(_ sender: Any) {
        switch self.field!["name"] as! String {
        case "entrance_intercom":
            self.vc!.current_default_delivery_address!["entrance"] = self.textField1.text
            break
        case "apartment_floor":
            self.vc!.current_default_delivery_address!["apartment"] = self.textField1.text
            break
        default:
            break
        }
    }

    @IBOutlet weak var header2Label: UILabel!
    @IBOutlet weak var textField2: UITextField!
    @IBAction func textField2_Change(_ sender: Any) {
        switch self.field!["name"] as! String {
        case "entrance_intercom":
            self.vc!.current_default_delivery_address!["intercom"] = self.textField2.text
            break
        case "apartment_floor":
            self.vc!.current_default_delivery_address!["floor"] = self.textField2.text
            break
        default:
            break
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: BasketPlacingViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let paddingView1 = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.textField1.frame.height))
            self.textField1.rightView = paddingView1
            self.textField1.rightViewMode = .always
            self.textField1.leftView = paddingView1
            self.textField1.leftViewMode = .always
            self.textField1.layer.cornerRadius = 12
            self.textField1.layer.masksToBounds = true
            self.textField1.clipsToBounds = true
            
            let paddingView2 = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.textField2.frame.height))
            self.textField2.rightView = paddingView2
            self.textField2.rightViewMode = .always
            self.textField2.leftView = paddingView2
            self.textField2.leftViewMode = .always
            self.textField2.layer.cornerRadius = 12
            self.textField2.layer.masksToBounds = true
            self.textField2.clipsToBounds = true
            
            switch self.field!["name"] as! String {
            case "entrance_intercom":
                self.header1Label.text = setLocale(name: "ENTRANCE")
                self.header2Label.text = setLocale(name: "INTERCOM")
                self.textField1.text = self.vc!.current_default_delivery_address!["entrance"] as? String
                self.textField2.text = self.vc!.current_default_delivery_address!["intercom"] as? String
                break
            case "apartment_floor":
                self.header1Label.text = setLocale(name: "APARTMENT")
                self.header2Label.text = setLocale(name: "FLOOR")
                self.textField1.text = self.vc!.current_default_delivery_address!["apartment"] as? String
                self.textField2.text = self.vc!.current_default_delivery_address!["floor"] as? String
                break
            default:
                break
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPlacingViewController?
}

class BasketPlacingOneFieldCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var textField: UITextField!
    @IBAction func textField_Change(_ sender: Any) {
        switch self.field!["name"] as! String {
        case "comment_courier":
            self.vc!.courier_comment = self.textField.text!
            break
        case "comment_order":
            self.vc!.order_comment = self.textField.text!
            break
        case "email":
            self.vc!.personal_data!["email"] = self.textField.text
            break
        default:
            break
        }
    }

    func refreshField(field: [String: Any], index: Int, vc: BasketPlacingViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let paddingView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.textField.frame.height))
            self.textField.rightView = paddingView
            self.textField.rightViewMode = .always
            self.textField.leftView = paddingView
            self.textField.leftViewMode = .always
            self.textField.layer.cornerRadius = 12
            self.textField.layer.masksToBounds = true
            self.textField.clipsToBounds = true
            
            switch self.field!["name"] as! String {
            case "comment_courier":
                self.headerLabel.text = setLocale(name: "COMMENT_COURIER")
                self.textField.text = self.vc!.courier_comment
                break
            case "comment_order":
                self.headerLabel.text = setLocale(name: "COMMENT_ORDER")
                self.textField.text = self.vc!.current_default_delivery_address!["comment"] as? String
                break
            case "email":
                self.headerLabel.text = setLocale(name: "EMAIL")
                self.textField.text = self.vc!.personal_data!["email"] as? String
                self.textField.keyboardType = .emailAddress
                break
            default:
                break
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPlacingViewController?
}

class BasketPlacingPhoneCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPlacingViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setLocale(name: "PHONE_NUMBER")
            self.valueLabel.text = self.vc!.personal_data!["phone"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPlacingViewController?
}

class BasketPlacingSwitchContactlessCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueShitch: UISwitch!
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPlacingViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setLocale(name: "LEAVE_AT_THE_DOOR")
            self.valueShitch.setOn(false, animated: true)
            self.vc!.current_order!["delivery_contactless"] = false
        })
        
        self.valueShitch.addTarget(self, action: #selector(self.switchStateDidChange(_:)), for: .valueChanged)
    }
    
    @objc func switchStateDidChange(_ sender: UISwitch!) {
        self.vc!.current_order!["delivery_contactless"] = sender.isOn
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPlacingViewController?
}

class BasketPlacingSwitchCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueShitch: UISwitch!
    @IBOutlet weak var headerDescLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPlacingViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setLocale(name: "OPERATION_CALL")
            self.valueShitch.setOn(self.vc!.current_order!["operator_call"] as! Bool, animated: true)
            self.headerDescLabel.text = setLocale(name: "OPERATION_CALL_DESC")
        })
        
        self.valueShitch.addTarget(self, action: #selector(self.switchStateDidChange(_:)), for: .valueChanged)
    }
    
    @objc func switchStateDidChange(_ sender: UISwitch!) {
        self.vc!.current_order!["operator_call"] = sender.isOn
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPlacingViewController?
}

class BasketPlacingTwoLabelCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPlacingViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            
            switch self.field!["name"] as! String {
            case "cost":
                self.headerLabel.text = setLocale(name: "COST")
                
                var total_cost = 0.0
                let items = self.vc!.current_order!["items"] as! Array<[String: Any]>
                switch self.vc!.current_order!["offers_type"] as! String {
                case "products":
                    if items.count > 0 {
                        for i in 0...items.count - 1 {
                            let price = items[i]["price"] as! Double
                            let count = items[i]["count"] as! Int
                            total_cost = total_cost + (price * Double(count))
                        }
                    }
                    break
                case "services":
                    if items.count > 0 {
                        for i in 0...items.count - 1 {
                            let price = items[i]["price"] as! Double
                            let count = items[i]["count"] as! Int
                            total_cost = total_cost + (price * Double(count))
                        }
                    }
                    break
                case "events":
                    if items.count > 0 {
                        for i in 0...items.count - 1 {
                            let variant = items[i]["variant"] as! [String: Any]
                            let price = variant["price"] as! Double
                            let count = variant["count"] as! Int
                            total_cost = total_cost + (price * Double(count))
                        }
                    }
                    break
                default:
                    break
                }
                
                self.valueLabel.text = String(total_cost) + symbol
                
                break
            case "delivery":
                self.headerLabel.text = setLocale(name: "DELIVERY")
                
                let delivery_cost = self.vc!.current_order!["delivery_cost"] as! Double
                if delivery_cost > 0.0 {
                    self.valueLabel.text = String(delivery_cost) + symbol
                } else {
                    self.valueLabel.text = setLocale(name: "FREE")
                }
                break
            default:
                break
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPlacingViewController?
}

class BasketPlacingItogoCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPlacingViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.headerLabel.text = setLocale(name: "TOTAL")
            
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            
            var total_cost = 0.0
            let items = self.vc!.current_order!["items"] as! Array<[String: Any]>
            
            switch self.vc!.current_order!["offers_type"] as! String {
            case "products":
                if items.count > 0 {
                    for i in 0...items.count - 1 {
                        let price = items[i]["price"] as! Double
                        let count = items[i]["count"] as! Int
                        total_cost = total_cost + (price * Double(count))  //Мурат добавил убрал умножение количеству (price * Double(count))
                    }
                }
                break
            case "services":
                if items.count > 0 {
                    for i in 0...items.count - 1 {
                        let price = items[i]["price"] as! Double
                        let count = items[i]["count"] as! Int
                        total_cost = total_cost + (price * Double(count)) //Мурат добавил умножение на количество price *
                    }
                }
                break
            case "events":
                if items.count > 0 {
                    for i in 0...items.count - 1 {
                        let variant = items[i]["variant"] as! [String: Any]
                        let price = variant["price"] as! Double
                        let count = variant["count"] as! Int
                        total_cost = total_cost + (price * Double(count)) //Мурат добавил умножение на количество price *
                    }
                }
                break
            default:
                break
            }
            
            var bonus = 0.0
            if (
                self.vc!.current_order!["bonus_enabled"] as! Bool &&
                self.vc!.current_order!["bonus"] as! Double > 0.0
            ){
                bonus = self.vc!.current_order!["bonus"] as! Double
            }
            let discount = self.vc!.current_order!["discount"] as! Double
            let delivery_cost = self.vc!.current_order!["delivery_cost"] as! Double
            let cost_final = total_cost - discount + delivery_cost - bonus
            self.vc!.current_order!["value_to_parameters"] = cost_final
            self.valueLabel.text = String(cost_final) + symbol
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPlacingViewController?
}

class BasketPlacingSelectFieldCell: UITableViewCell {
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    
    @IBOutlet weak var selectButton: MKButton!
    @IBAction func selectButton_Click(_ sender: Any) {
        GloVar.shared.delay(selectButton.rippleDuration) {
            switch self.field!["name"] as! String {
            case "delivery_type":
                self.vc!.openDeliveryTimeList()
                break
            case "pickup_time":
                self.vc!.openDeliveryTimeList()
                break
            case "payment_type":
                self.vc!.openPaymentMethodList()
                break
            case "payment_card":
                self.vc!.openCardListBottom()
                break
            default:
                break
            }
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: BasketPlacingViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            switch self.field!["name"] as! String {
            case "delivery_type":
                self.headerLabel.isHidden = false
                self.headerLabel.text = setLocale(name: "DELIVERY_TYPE")
                
                self.valueLabel.textColor = COLOR_APP_TEXT_DARK
                
                if self.vc!.current_order!["delivery_date"] as! String == "" {
                    self.valueLabel.text = setLocale(name: "BY_READINESS")
                } else {
                    self.valueLabel.text = setLocale(name: "AT_THE_TIME")
                }
                
                break
            case "payment_type":
                self.headerLabel.isHidden = false
                self.headerLabel.text = setLocale(name: "PAYMENT_METHOD")
                
                if self.vc!.current_order!["payment_name"] as? String == "" {
                    self.valueLabel.text = setLocale(name: "SELECT_PAYMENT_METHOD")
                    self.valueLabel.textColor = COLOR_APP_TEXT_MIDDLE
                } else {
                    self.valueLabel.text = self.vc!.current_order!["payment_name"] as? String
                    self.valueLabel.textColor = COLOR_APP_TEXT_DARK
                }
                
                break
            case "payment_card":
                self.headerLabel.isHidden = true
                self.headerLabel.text = ""
                
                if let cardPan = self.vc!.current_order!["card_pan"] as? String, !cardPan.isEmpty {
                    self.valueLabel.text = cardPan
                    self.valueLabel.textColor = COLOR_APP_TEXT_DARK
                } else if self.vc!.current_order!["pay_another_card"] as? Bool == true {
                    self.valueLabel.text = setLocale(name: "PAY_WITH_ANOTHER_CARD")
                    self.valueLabel.textColor = COLOR_APP_TEXT_DARK
                } else {
                    self.valueLabel.text = setLocale(name: "SELECT_CARD")
                    self.valueLabel.textColor = COLOR_APP_TEXT_MIDDLE
                }
                
                break
            case "pickup_time":
                self.headerLabel.isHidden = false
                self.headerLabel.text = setLocale(name: "PICKUP_TIME")
                
                let deliveryDate = self.vc!.current_order!["delivery_date"] as! String
                let deliveryTime = self.vc!.current_order!["delivery_time"] as! String
                if deliveryDate == "" {
                    self.valueLabel.text = setLocale(name: "BY_READINESS")
                    self.valueLabel.textColor = COLOR_APP_TEXT_MIDDLE
                } else if deliveryTime == "" {
                    self.valueLabel.text = setLocale(name: "SELECT_TIME")
                    self.valueLabel.textColor = COLOR_APP_TEXT_MIDDLE
                } else {
                    self.valueLabel.text = deliveryDate + " " + deliveryTime
                    self.valueLabel.textColor = COLOR_APP_TEXT_DARK
                }
                
                break
            default:
                break
            }
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: BasketPlacingViewController?

}

struct SunatData {
    var name: String
    var number: String
    
    init(dictionary: [String: Any]) {
        name = dictionary["name"] as? String ?? ""
        number = dictionary["number"] as? String ?? ""
    }
    
    init(name: String, number: String) {
        self.name = name
        self.number = number
    }
    
    func toDictionary() -> [String: Any] {
        return [
            "name": name,
            "number": number,
        ]
    }
}

class SunatCell: UITableViewCell {
    
    var addSunat: ((SunatData) -> ())?
    var sunatData: SunatData?
    
    
    private weak var categoryTitleLabel: UILabel!
    private weak var iconImageView: UIImageView!
    private weak var titleLabel: UILabel!
    private weak var rightIconImageView: UIImageView!
    private weak var subtitleLabel: UILabel!
    private weak var showSunatButton: UIButton!
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .appColorWhite
        makeCategoryTitleLabel()
        makeIconImageView()
        makeTitleLabel()
        makeRightIconImageView()
        makeSubtitleLabel()
        makeShowSunatButton()
        
        showSunatButton.addAction { [weak self] in
            guard let self = self else { return }
            self.addSunat?(self.sunatData ?? SunatData(dictionary: [String: Any]()))
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(_ data: [String: Any]) {
        sunatData = SunatData(dictionary: data)
        
        let name = (data["name"] as? String) ?? setLocale(name: "NAME_OR_ORGANIZATION")
        let number = (data["number"] as? String) ?? ""
        
        let attributedText = NSMutableAttributedString(
            string: name,
            attributes: [
                .font: UIFont.init(name: "Rubik-Regular", size: 16),
                .foregroundColor: UIColor.appColorTextDark
            ]
        )
        
        let numberAttributedString = NSAttributedString(
            string: " \(number)",
            attributes: [
                .font: UIFont.init(name: "Rubik-Regular", size: 16),
                .foregroundColor: UIColor.appColorTextMiddle
            ]
        )
        
        attributedText.append(numberAttributedString)
        
        self.subtitleLabel.attributedText = attributedText
        
        
        if sunatData?.name == "" && sunatData?.number == "" {
            self.subtitleLabel.text = setLocale(name: "DATA_NOT_FILLED")
        }
    }
    
    func makeCategoryTitleLabel() {
        let categoryTitleLabel = UILabel()
        categoryTitleLabel.font = UIFont.init(name: "Rubik-Regular", size: 12)
        categoryTitleLabel.textColor = UIColor.appColorTextMiddle
        categoryTitleLabel.text = setLocale(name: "SEND_TO_TAX")
        categoryTitleLabel.textAlignment = .left
        
        contentView.addSubview(categoryTitleLabel)
        categoryTitleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(16)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        self.categoryTitleLabel = categoryTitleLabel
    }
    
    func makeIconImageView() {
        let iconImageView = UIImageView()
        iconImageView.image = UIImage(resource: .sunatDataIcon)
        iconImageView.contentMode = .scaleAspectFit
        
        contentView.addSubview(iconImageView)
        iconImageView.snp.makeConstraints {
            $0.top.equalTo(categoryTitleLabel.snp.bottom).offset(12)
            $0.leading.equalToSuperview().inset(20)
            $0.size.equalTo(24)
        }
        
        self.iconImageView = iconImageView
    }
    
    func makeTitleLabel() {
        let titleLabel = UILabel()
        titleLabel.font = UIFont.init(name: "Rubik-Regular", size: 16)
        titleLabel.textColor = UIColor.appColorTextDark
        titleLabel.text = setLocale(name: "SEND_TO_TAX")
        titleLabel.textAlignment = .left
        
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalTo(iconImageView.snp.centerY)
            make.leading.equalTo(iconImageView.snp.trailing).offset(8)
        }
        
        self.categoryTitleLabel = titleLabel
    }
    
    func makeRightIconImageView() {
        let rightIconImageView = UIImageView()
        rightIconImageView.image = UIImage(resource: .iconArrowRightBlack)
        rightIconImageView.contentMode = .scaleAspectFit
        
        contentView.addSubview(rightIconImageView)
        rightIconImageView.snp.makeConstraints {
            $0.centerY.equalTo(iconImageView.snp.centerY)
            $0.trailing.equalToSuperview().inset(20)
            $0.size.equalTo(24)
        }
        
        self.rightIconImageView = rightIconImageView
    }
    
    func makeSubtitleLabel() {
        let subtitleLabel = UILabel()
        subtitleLabel.font = UIFont.init(name: "Rubik-Regular", size: 16)
        subtitleLabel.textColor = UIColor.appColorTextDark
        subtitleLabel.text = setLocale(name: "DATA_NOT_FILLED")
        subtitleLabel.textAlignment = .left
        
        contentView.addSubview(subtitleLabel)
        subtitleLabel.snp.makeConstraints { make in
            make.top.equalTo(iconImageView.snp.bottom).offset(13)
            make.leading.trailing.equalToSuperview().inset(20)
            make.bottom.equalToSuperview().inset(15)
        }
        
        self.subtitleLabel = subtitleLabel
    }
    
    func makeShowSunatButton() {
        let showSunatButton = UIButton()
        showSunatButton.backgroundColor = .clear
        
        contentView.addSubview(showSunatButton)
        showSunatButton.snp.makeConstraints { $0.edges.equalToSuperview() }
        
        self.showSunatButton = showSunatButton
    }
    
}

class BasketPlacingViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "BasketPlacingVC"
    
    var IS_SHOWN = false
    
    var current_delivery_address_list: Array<[String: Any]>?
    var current_default_delivery_address: [String: Any]?
    var current_order: [String: Any]?
    var personal_data: [String: Any]?
    var courier_comment = ""
    var order_comment = ""
    
    var is_iban: Bool = false
    var is_cash: Bool = false
    var current_payment_method: [String: Any]?
    var need_change_amount: Bool = true
    var need_change_amount_error: Bool = false
    var was_switch_money_change_shown = false
    var was_money_change_shown = false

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
        
        self.table_view.register(SunatCell.self, forCellReuseIdentifier: "sunat_cell")
        self.table_view.register(BasketPlacingPickupAddressCell.self, forCellReuseIdentifier: "pickup_address_cell")
        self.table_view.register(BasketPlacingPointNameCell.self, forCellReuseIdentifier: "point_name_cell")
        
        DispatchQueue.main.async(execute: {
            // Устанавливаем надписи элементов
            self.setCurrentText()
            
            self.refreshAddress()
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

    @IBOutlet weak var finishOrderingButton: MKButton!
    @IBAction func finishOrderingButton_Click(_ sender: Any) {
        GloVar.shared.delay(finishOrderingButton.rippleDuration) {
            if self.current_order!["payment_id"] as! String == "" {
                self.showErrorAlert(error: setLocale(name: "SELECT_PAYMENT_METHOD"))
                return
            }
            
            ProgressHUD.show()
            
            var params = [String: Any]()
            params["address"] = self.current_default_delivery_address!["address"]
            params["short"] = self.current_default_delivery_address!["short"]
            params["lat"] = self.current_default_delivery_address!["lat"]
            params["lng"] = self.current_default_delivery_address!["lng"]
            params["country_id"] = self.current_default_delivery_address!["country_id"]
            params["city_id"] = self.current_default_delivery_address!["city_id"]
            params["city"] = self.current_default_delivery_address!["city"]
            
            params["entrance"] = self.current_default_delivery_address!["entrance"]
            params["floor"] = self.current_default_delivery_address!["floor"]
            params["apartment"] = self.current_default_delivery_address!["apartment"]
            params["intercom"] = self.current_default_delivery_address!["intercom"]
            
            params["comment"] = self.order_comment
            params["comment_courier"] = self.courier_comment
            
            let profile = Profile()
            let geo = Geo()
            if (
                self.current_default_delivery_address!["id"] is NSNull ||
                self.current_default_delivery_address!["id"] == nil ||
                (
                    self.current_default_delivery_address!["id"] is String &&
                    self.current_default_delivery_address!["id"] as! String == ""
                )
            ) {
                profile.addProfileNewAddressToServer(
                    activity: self,
                    params: params,
                    success: { address_data in
                        self.current_default_delivery_address!["id"] = address_data["id"]
                        geo.saveDefaultDeliveryAddress(address: self.current_default_delivery_address!)
                        
                        self.sendNewOrder()
                    },
                    error: { error in
                        self.showErrorAlert(error: error)
                        ProgressHUD.dismiss()
                    }
                )
            } else {
                profile.editProfileNewAddressToServer(
                    activity: self,
                    address_id: String(self.current_default_delivery_address!["id"] as! Int),
                    params: params,
                    success: { address_data in
                        geo.saveDefaultDeliveryAddress(address: self.current_default_delivery_address!)
                        
                        self.sendNewOrder()
                    },
                    error: { error in
                        profile.addProfileNewAddressToServer(
                            activity: self,
                            params: params,
                            success: { address_data in
                                self.current_default_delivery_address!["id"] = address_data["id"]
                                geo.saveDefaultDeliveryAddress(address: self.current_default_delivery_address!)
                                
                                self.sendNewOrder()
                            },
                            error: { err in
                                self.showErrorAlert(error: err)
                                ProgressHUD.dismiss()
                            }
                        )
                    }
                )
            }
        }
    }
    
    func openDeliveryTimeList() {
        DispatchQueue.main.async(execute: {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "BasketPlacingDeliveryVC") as! BasketPlacingDeliveryViewController
            vc.parentVC = self
            vc.current_order = self.current_order
            self.present(
                vc,
                animated: true,
                completion: {
                    ProgressHUD.dismiss()
                }
            )
        })
    }
    
    func openPaymentMethodList() {
        DispatchQueue.main.async(execute: {
            GloVar.shared.current_bottom_sheet_height = 320
            
            let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "BottomSheetPaymentVC") as! BottomSheetPaymentViewController
            smallVC.parentVC = self
            smallVC.current_order = self.current_order!
            smallVC.didUpdateCurrenPaymentData = { [weak self] payment_id, payment_name in
                guard let self else { return }
                self.is_iban = false
                self.current_order!["payment_id"] = payment_id
                self.current_order!["payment_name"] = payment_name
                self.current_order?.removeValue(forKey: "card_id")
                self.current_order?.removeValue(forKey: "card_pan")
                self.current_order?.removeValue(forKey: "pay_another_card")
                self.refreshOrder()
            }
            smallVC.transitioningDelegate = self
            smallVC.modalPresentationStyle = .custom
            self.present(smallVC, animated: true, completion: nil)
        })
    }
    
    func openCardListBottom() {
        guard let cards = self.current_payment_method?["cards"] as? [[String: Any]], !cards.isEmpty else { return }
        DispatchQueue.main.async {
            let count = CGFloat(cards.count + 1)
            GloVar.shared.current_bottom_sheet_height = min(count * 64 + 90, UIScreen.main.bounds.height * 0.75)
            
            let cardListVC = BottomSheetCardListViewController()
            cardListVC.cards = cards
            cardListVC.selectedCardId = self.current_order?["card_id"] as? String
            cardListVC.onCardSelected = { [weak self] card in
                guard let self = self else { return }
                let cardIdStr: String
                if let idInt = card["id"] as? Int {
                    cardIdStr = String(idInt)
                } else {
                    cardIdStr = card["id"] as? String ?? ""
                }
                self.current_order?["card_id"] = cardIdStr
                self.current_order?["card_pan"] = card["pan"] as? String ?? ""
                self.current_order?.removeValue(forKey: "pay_another_card")
                self.refreshOrder()
            }
            cardListVC.onAnotherCardSelected = { [weak self] in
                guard let self = self else { return }
                self.current_order?.removeValue(forKey: "card_id")
                self.current_order?.removeValue(forKey: "card_pan")
                self.current_order?["pay_another_card"] = true
                self.refreshOrder()
            }
            cardListVC.transitioningDelegate = self
            cardListVC.modalPresentationStyle = .custom
            self.present(cardListVC, animated: true, completion: nil)
        }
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
        self.headerLabel.text = setLocale(name: "PLACING_ORDER")
        
        self.finishOrderingButton.setTitle(setLocale(name: "FINISH_ORDERING"), for: .normal)
    }
    
    func refreshAddress() {
        ProgressHUD.show()
        
        let geo = Geo()
        self.current_delivery_address_list = geo.getDeliveryAddressList()
        
        if self.current_delivery_address_list!.count > 0 {
            for i in 0...self.current_delivery_address_list!.count - 1 {
                if self.current_delivery_address_list![i].keys.contains("id") == false {
                    self.current_delivery_address_list![i]["id"] = NSNull()
                }
                if self.current_delivery_address_list![i].keys.contains("entrance") == false {
                    self.current_delivery_address_list![i]["entrance"] = ""
                }
                if self.current_delivery_address_list![i].keys.contains("floor") == false {
                    self.current_delivery_address_list![i]["floor"] = ""
                }
                if self.current_delivery_address_list![i].keys.contains("apartment") == false {
                    self.current_delivery_address_list![i]["apartment"] = ""
                }
                if self.current_delivery_address_list![i].keys.contains("intercom") == false {
                    self.current_delivery_address_list![i]["intercom"] = ""
                }
                if self.current_delivery_address_list![i].keys.contains("comment") == false {
                    self.current_delivery_address_list![i]["comment"] = ""
                }
            }
        }
        geo.saveDeliveryAddressList(address_list: self.current_delivery_address_list!)
        
        self.current_default_delivery_address = geo.getDefaultDeliveryAddress()
        if self.current_default_delivery_address!.keys.contains("error") == false {
            if self.current_default_delivery_address!.keys.contains("id") == false {
                self.current_default_delivery_address!["id"] = NSNull()
            }
            if self.current_default_delivery_address!.keys.contains("entrance") == false {
                self.current_default_delivery_address!["entrance"] = ""
            }
            if self.current_default_delivery_address!.keys.contains("floor") == false {
                self.current_default_delivery_address!["floor"] = ""
            }
            if self.current_default_delivery_address!.keys.contains("apartment") == false {
                self.current_default_delivery_address!["apartment"] = ""
            }
            if self.current_default_delivery_address!.keys.contains("intercom") == false {
                self.current_default_delivery_address!["intercom"] = ""
            }
            if self.current_default_delivery_address!.keys.contains("comment") == false {
                self.current_default_delivery_address!["comment"] = ""
            }
        }
        
        self.refreshPersonalData()
    }
    
    func refreshPersonalData() {
        let profile = Profile()
        profile.getProfilePersonalDataFromServer(
            activity: self,
            params: "",
            success: { personal_data in
                self.personal_data = personal_data
                
                self.refreshOrder()
            },
            error: { error in
                self.showErrorAlert(error: error)
                ProgressHUD.dismiss()
            }
        )
    }
    
    func refreshOrder() {
        DispatchQueue.main.async(execute: {
            self._buildOrderList()
        })
    }
    
    func _buildOrderList() {
            self.LIST = Array<[String: Any]>()
            
            var method = self.current_order?["method"] as? String
            if method == nil {
                let hasDelivery = self.current_order?["has_delivery"] as? Bool ?? true
                method = hasDelivery ? "delivery" : "pickup"
                self.current_order?["method"] = method
            }
            let isPickup = (method == "pickup")
            
            // Адрес
            if !isPickup && self.current_order!["has_delivery"] as! Bool {
                let address_cell = [
                    "cell": "address_cell",
                    "height": CGFloat(0),
                    "name": "address"
                ] as! [String: Any]
                self.LIST.append(address_cell)
            }
            
            if isPickup {
                // Название заведения
                let point_name_cell = [
                    "cell": "point_name_cell",
                    "height": CGFloat(0)
                ] as! [String: Any]
                self.LIST.append(point_name_cell)
                
                let pickup_address_cell = [
                    "cell": "pickup_address_cell",
                    "height": CGFloat(0)
                ] as! [String: Any]
                self.LIST.append(pickup_address_cell)
            }
            
            // Подъезд/Домофон (entrance_intercom)
            if !isPickup && self.current_order!["has_delivery"] as! Bool {
                let entrance_intercom_cell = [
                    "cell": "two_field_cell",
                    "height": CGFloat(0),
                    "name": "entrance_intercom"
                ] as! [String: Any]
                self.LIST.append(entrance_intercom_cell)
            }
            
            // Квартира/Этаж (apartment_floor)
            if !isPickup && self.current_order!["has_delivery"] as! Bool {
                let apartment_floor_cell = [
                    "cell": "two_field_cell",
                    "height": CGFloat(0),
                    "name": "apartment_floor"
                ] as! [String: Any]
                self.LIST.append(apartment_floor_cell)
            }
            
            // Коментарий курьеру (comment_courier)
            if !isPickup && self.current_order!["has_delivery"] as! Bool {
                let comment_courier_cell = [
                    "cell": "one_field_cell",
                    "height": CGFloat(0),
                    "name": "comment_courier"
                ] as! [String: Any]
                self.LIST.append(comment_courier_cell)
            }
            
            // Коментарий к заказу (comment_order)
            if self.current_order!["has_comment"] as! Bool {
                let comment_order_cell = [
                    "cell": "one_field_cell",
                    "height": CGFloat(0),
                    "name": "comment_order"
                ] as! [String: Any]
                self.LIST.append(comment_order_cell)
            }
            
            // Телефон
            let phone_cell = [
                "cell": "phone_cell",
                "height": CGFloat(0),
                "name": "phone"
            ] as! [String: Any]
            self.LIST.append(phone_cell)
            
            // Звонок оператора
            let switch_cell = [
                "cell": "switch_cell",
                "height": CGFloat(0),
                "name": "operator"
            ] as! [String: Any]
            self.LIST.append(switch_cell)
            
            // бесконтактная доставка
            if !isPickup && self.current_order!["has_delivery"] as! Bool {
                let switch_contactless_cell = [
                    "cell": "switch_contactless_cell",
                    "height": CGFloat(0),
                    "name": "delivery_contactless"
                ] as! [String: Any]
                self.LIST.append(switch_contactless_cell)
            }
            
            // Отправить в налоговую
            if let sunat_enabled = GloVar.shared.SETTINGS["sunat_enabled"] as? Bool, sunat_enabled, let sunatData = self.current_order!["sunat_data"] as? [String: Any] {
                let sunat_cell = [
                    "cell": "sunat_cell",
                    "height": CGFloat(0),
                    "sunat_data": sunatData
                ] as! [String: Any]
                self.LIST.append(sunat_cell)
            }
            
            // Стоимость
            let cost_cell = [
                "cell": "two_label_cell",
                "height": CGFloat(34),
                "name": "cost"
            ] as! [String: Any]
            self.LIST.append(cost_cell)
            
            // Списать
            if (
                self.current_order!["bonus_enabled"] as! Bool &&
                self.current_order!["bonus"] as! Double > 0.0
            ){
                let bonus_cell = [
                    "cell": "bonuses_cell",
                    "height": CGFloat(0),
                    "name": "bonus"
                ] as! [String: Any]
                self.LIST.append(bonus_cell)
            }
            
            // Стоимость доставки
            let delivery_cost = self.current_order!["delivery_cost"] as? Double ?? 0.0
            let showDelivery = (delivery_cost > 0.0)
            if !isPickup && self.current_order!["has_delivery"] as! Bool && showDelivery {
                let delivery_cell = [
                    "cell": "two_label_cell",
                    "height": CGFloat(34),
                    "name": "delivery"
                ] as! [String: Any]
                self.LIST.append(delivery_cell)
            }
            
            // Стоимость сбора
            if GloVar.shared.SETTINGS["enabled_service_cost"] as? Bool ?? false {
                let delivery_cell = [
                    "cell": "two_label_cell",
                    "height": CGFloat(34),
                    "name": "service_cost"
                ] as! [String: Any]
                self.LIST.append(delivery_cell)
            }
            
            // Итого
            let itogo_cell = [
                "cell": "itogo_cell",
                "height": CGFloat(00),
                "name": "itogo"
            ] as! [String: Any]
            self.LIST.append(itogo_cell)
            
            // Начислится
            if (
                self.current_order!["bonus_enabled"] as! Bool &&
                self.current_order!["cashback"] as! Double > 0.0
            ){
                let cashback_cell = [
                    "cell": "bonuses_cell",
                    "height": CGFloat(0),
                    "name": "cashback"
                ] as! [String: Any]
                self.LIST.append(cashback_cell)
            }
            
            // Тип доставки
            if !isPickup && self.current_order!["has_delivery"] as! Bool {
                let delivery_type_cell = [
                    "cell": "select_field_cell",
                    "height": CGFloat(0),
                    "name": "delivery_type"
                ] as! [String: Any]
                self.LIST.append(delivery_type_cell)
            }
            
            if isPickup {
                let pickup_time_cell = [
                    "cell": "select_field_cell",
                    "height": CGFloat(0),
                    "name": "pickup_time"
                ] as! [String: Any]
                self.LIST.append(pickup_time_cell)
            }
            
            // Способ оплаты
            let payment_type_cell = [
                "cell": "select_field_cell",
                "height": CGFloat(0),
                "name": "payment_type"
            ] as! [String: Any]
            self.LIST.append(payment_type_cell)
            
            
            if let payments = self.current_order!["payments"] as? [[String: Any]],
               let paymentId = self.current_order!["payment_id"] as? String {
                self.is_cash = false
                for payment in payments {
                    if let id = payment["id"] as? Int, String(id) == paymentId {
                        self.current_payment_method = payment
                        if let code = payment["code"] as? String {
                            if code == "iban" {
                                self.is_iban = true
                                self.need_change_amount_error = false
                                self.need_change_amount = false
                            } else if code == "cash" {
                                self.is_cash = true
                            } else {
                                self.need_change_amount_error = false
                                self.need_change_amount = false
                            }
                        }
                        break
                    }
                }
            }
            
            // Карта банка
            if let code = self.current_payment_method?["code"] as? String, code == "online",
               let cards = self.current_payment_method?["cards"] as? [[String: Any]], !cards.isEmpty {
                let card_cell = [
                    "cell": "select_field_cell",
                    "height": CGFloat(0),
                    "name": "payment_card"
                ] as! [String: Any]
                self.LIST.append(card_cell)
            }
            
            // Электронная почта
            if (self.current_order!["has_email"] as! Bool || self.is_iban) {
                let email_cell = [
                    "cell": "one_field_cell",
                    "height": CGFloat(0),
                    "name": "email"
                ] as! [String: Any]
                self.LIST.append(email_cell)
            }
            
            // Без сдачи
            if self.is_cash {
                let switch_money_change_cell = [
                    "cell": "switch_money_change_cell",
                    "height": CGFloat(0),
                    "name": "switch_money_change"
                ] as! [String: Any]
                self.LIST.append(switch_money_change_cell)
                
                if self.need_change_amount {
                    let money_change_cell = [
                        "cell": "money_change_cell",
                        "height": CGFloat(0),
                        "name": "money_change"
                    ] as! [String: Any]
                    self.LIST.append(money_change_cell)
                }
            }
            
            let hasSwitchCell = self.LIST.contains(where: { ($0["cell"] as? String) == "switch_money_change_cell" })
            let hasMoneyChangeCell = self.LIST.contains(where: { ($0["cell"] as? String) == "money_change_cell" })
            
            let shouldScroll = (!self.was_switch_money_change_shown && hasSwitchCell) || (!self.was_money_change_shown && hasMoneyChangeCell)
            
            self.was_switch_money_change_shown = hasSwitchCell
            self.was_money_change_shown = hasMoneyChangeCell
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2, execute: {
                self.table_view.reloadData()
                self.table_view.layoutIfNeeded()
                ProgressHUD.dismiss()
                
                if shouldScroll {
                    if let index = self.LIST.lastIndex(where: { ($0["cell"] as? String) == "money_change_cell" }) ?? self.LIST.lastIndex(where: { ($0["cell"] as? String) == "switch_money_change_cell" }) {
                        let indexPath = IndexPath(row: index, section: 0)
                        self.table_view.scrollToRow(at: indexPath, at: .middle, animated: true)
                    }
                }
            })
        }

    func sendNewOrder() {
        var delivery_date = ""
        var event_date = ""
        var event_time = ""
        if self.current_order!["delivery_date"] as! String != "" {
            let delivery_dt = getDateFromFormatString(date_str: self.current_order!["delivery_date"] as! String, format_string: "dd.MM.yyyy")
            delivery_date = getFormatStringFromDate(date: delivery_dt!, format_string: "yyyy-MM-dd")
        }
        
        let items = self.current_order!["items"] as! Array<[String: Any]>
        var order_items = Array<[String: Any]>()
        switch self.current_order!["offers_type"] as! String {
        case "products":
            if items.count > 0 {
                for i in 0...items.count - 1 {
                    var item = [String: Any]()
                    item["offer_id"] = items[i]["id"]
                    item["variant_id"] = NSNull()
                    item["count"] = items[i]["count"]
                    item["price"] = items[i]["price"]
                    item["property_ids"] = items[i]["property_ids"]
                    order_items.append(item)
                }
            }
            break
        case "services":
            if items.count > 0 {
                for i in 0...items.count - 1 {
                    var item = [String: Any]()
                    item["offer_id"] = items[i]["id"]
                    item["variant_id"] = NSNull()
                    item["count"] = items[i]["count"]
                    item["price"] = items[i]["price"]
                    item["property_ids"] = items[i]["property_ids"]
                    order_items.append(item)
                }
            }
            break
        case "events":
            if items.count > 0 {
                var first_item: [String: Any]?
                for i in 0...items.count - 1 {
                    
                    if i == 0 {
                        first_item = items[i]
                    }
                    
                    let variant = items[i]["variant"] as! [String: Any]
                    var item = [String: Any]()
                    item["offer_id"] = items[i]["id"]
                    item["variant_id"] = variant["id"]
                    item["count"] = variant["count"]
                    item["price"] = variant["price"]
                    order_items.append(item)
                }
                
                let variant = first_item!["variant"] as! [String: Any]
                event_date = variant["date"] as! String
                event_time = variant["time"] as! String
                
                let dt = getDateFromFormatString(date_str: event_date, format_string: "dd.MM.yyyy")
                event_date = getFormatStringFromDate(date: dt!, format_string: "yyyy-MM-dd")
            }
            break
        default:
            break
        }

        // Отправляем запрос
        var new_order_request = [String: Any]()
        new_order_request["city_id"] = self.current_default_delivery_address!["city_id"]
        new_order_request["point_id"] = self.current_order!["id"]
        new_order_request["address_id"] = self.current_default_delivery_address!["id"]
        new_order_request["promotion_id"] = self.current_order!["promotion_id"]
        new_order_request["comment"] = self.order_comment
        new_order_request["comment_courier"] = self.courier_comment
        new_order_request["operator_call"] = self.current_order!["operator_call"]
        new_order_request["delivery_date"] = delivery_date
        new_order_request["delivery_time"] = self.current_order!["delivery_time"]
        new_order_request["payment_id"] = self.current_order!["payment_id"]
        new_order_request["phone"] = self.personal_data!["phone"]
        new_order_request["email"] = self.personal_data!["email"]
        let method = (self.current_order?["method"] as? String) ?? ( (self.current_order?["has_delivery"] as? Bool ?? true) ? "delivery" : "pickup" )
        new_order_request["method"] = method
        new_order_request["address"] = self.current_default_delivery_address!["address"]
        new_order_request["street"] = self.current_default_delivery_address!["street"] == nil ? "" : self.current_default_delivery_address!["street"]
        new_order_request["house"] = self.current_default_delivery_address!["house"] == nil ? "" : self.current_default_delivery_address!["house"]
        new_order_request["lat"] = self.current_default_delivery_address!["lat"]
        new_order_request["lng"] = self.current_default_delivery_address!["lng"]
        new_order_request["entrance"] = self.current_default_delivery_address!["entrance"]
        new_order_request["intercom"] = self.current_default_delivery_address!["intercom"]
        new_order_request["apartment"] = self.current_default_delivery_address!["apartment"]
        new_order_request["floor"] = self.current_default_delivery_address!["floor"]
        new_order_request["promo_code"] = self.current_order!["promo_code"]
        new_order_request["event_date"] = event_date
        new_order_request["event_time"] = event_time
        new_order_request["bonus"] = self.current_order!["bonus"]
        new_order_request["items"] = order_items
        new_order_request["delivery_cost"] = self.current_order!["delivery_cost"] //as! Double
        
        if let sunatData = self.current_order?["sunat_data"] as? [String: Any] {
            
            new_order_request["sunat_name"] = (sunatData["name"] as? String) ?? ""
            
            new_order_request["sunat_number"] = (sunatData["number"] as? String) ?? ""
        }
        
        // Карта банка
        if let cardId = self.current_order?["card_id"] as? String, !cardId.isEmpty {
            new_order_request["card_id"] = cardId
        }
        
        let order = Order()
        order.sendNewOrderToServer(
            activity: self,
            params: new_order_request,
            success: { order_data in
                
                var order_json = order_data
                order_json["value_to_parameters"] = self.current_order!["value_to_parameters"]
//                // AppMetrica - Отправка завершение заказа
//                let point_param = self.current_order!
//                let offer_param = [String: Any]()
//                let order_param = order_json
//                GloVar.shared.sendAppMetrica(
//                    activity: self,
//                    event_name: "Finish basket order",
//                    point: point_param,
//                    offer: offer_param,
//                    order: order_param
//                )
//                // Facebook - Отправка завершение заказа
//                GloVar.shared.sendFacebook(
//                    activity: self,
//                    event_name: "Finish basket order",
//                    point: point_param,
//                    offer: offer_param,
//                    order: order_param
//                )

                DispatchQueue.main.async(execute: {
                    self.current_default_delivery_address!["id"] = order_data["address_id"]
                    let geo = Geo()
                    geo.saveDefaultDeliveryAddress(address: self.current_default_delivery_address!)
                    
                    order.clearBasket()
                    
                    // Заявка успешно отправлена
                    weak var pvc = self.presentingViewController
                    self.dismiss(
                        animated: true,
                        completion: {
                            let vc = self.storyboard?.instantiateViewController(withIdentifier: "OrderCompleteVC") as? OrderCompleteViewController
                            vc!.current_order_answer = order_data
                            pvc?.present(
                                vc!,
                                animated: true,
                                completion: {
                                    
                                }
                            )
                        }
                    )
                })
                
                ProgressHUD.dismiss()
            },
            error: { error in
                self.showErrorAlert(error: error)
                ProgressHUD.dismiss()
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
        case "bonuses_cell":
            (cell as! BasketPlacingBonusesCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "point_name_cell":
            (cell as! BasketPlacingPointNameCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "address_cell":
            (cell as! BasketPlacingAddressCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "pickup_address_cell":
            (cell as! BasketPlacingPickupAddressCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "two_field_cell":
            (cell as! BasketPlacingTwoFieldCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "one_field_cell":
            (cell as! BasketPlacingOneFieldCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "phone_cell":
            (cell as! BasketPlacingPhoneCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "switch_cell":
            (cell as! BasketPlacingSwitchCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "switch_contactless_cell":
            (cell as! BasketPlacingSwitchContactlessCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "two_label_cell":
            (cell as! BasketPlacingTwoLabelCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "itogo_cell":
            (cell as! BasketPlacingItogoCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "select_field_cell":
            (cell as! BasketPlacingSelectFieldCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "sunat_cell":
            (cell as! SunatCell).configure(row["sunat_data"] as! [String : Any])
            (cell as! SunatCell).addSunat = { [weak self] sunat in
                guard let self = self else { return }
                let vc = SunatVC()
                vc.sunatData = sunat
                vc.didAddSunat = { [unowned self] sunat_data in
                    self.current_order!["sunat_data"] = sunat_data.toDictionary()
                    
                    self.refreshOrder()
                }
                vc.modalPresentationStyle = .fullScreen
                self.present(vc, animated: true)
            }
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

    func showToast(text: String) {
        let alert = UIAlertController(title: nil, message: text, preferredStyle: .alert)
        self.present(alert, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            alert.dismiss(animated: true)
        }
    }
    // ******************************************
    // ПОКАЗ СООБЩЕНИЙ (КОНЕЦ)
    // ******************************************
}

extension BasketPlacingViewController: BonsaiControllerDelegate {
    
    // return the frame of your Bonsai View Controller
    func frameOfPresentedView(in containerViewFrame: CGRect) -> CGRect {
        
        return CGRect(
            origin: CGPoint(
                x: 0,
                y: containerViewFrame.height - GloVar.shared.current_bottom_sheet_height
            ),
            size: CGSize(
                width: containerViewFrame.width,
                height: GloVar.shared.current_bottom_sheet_height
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
