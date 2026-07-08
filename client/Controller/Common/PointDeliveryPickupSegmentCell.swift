//
//  PointDeliveryPickupSegmentCell.swift
//  client
//

import UIKit
import SnapKit

class PointDeliveryPickupSegmentCell: UITableViewCell {
    
    // MARK: - UI Elements
    private let containerView = UIView()
    
    private let deliveryButton: UIButton = {
        let b = UIButton(type: .system)
        b.tag = 0
        return b
    }()
    
    private let pickupButton: UIButton = {
        let b = UIButton(type: .system)
        b.tag = 1
        return b
    }()
    
    private let indicatorView: UIView = {
        let v = UIView()
        v.backgroundColor = COLOR_APP_PURPLE
        return v
    }()
    
    private let separatorLine: UIView = {
        let v = UIView()
        v.backgroundColor = COLOR_APP_GREY
        return v
    }()
    
    // MARK: - State
    var onMethodChanged: ((String) -> Void)?
    private var selectedIndex: Int = 0
    
    // MARK: - Init
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        self.selectionStyle = .none
        self.backgroundColor = .white
        self.contentView.backgroundColor = .white
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    // MARK: - Setup
    private func setupUI() {
        contentView.addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        containerView.addSubview(deliveryButton)
        containerView.addSubview(pickupButton)
        containerView.addSubview(separatorLine)
        containerView.addSubview(indicatorView)
        
        deliveryButton.snp.makeConstraints { make in
            make.leading.top.bottom.equalToSuperview()
            make.width.equalToSuperview().multipliedBy(0.5)
        }
        
        pickupButton.snp.makeConstraints { make in
            make.trailing.top.bottom.equalToSuperview()
            make.width.equalToSuperview().multipliedBy(0.5)
        }
        
        separatorLine.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(1)
        }
        
        indicatorView.snp.makeConstraints { make in
            make.bottom.equalTo(separatorLine.snp.top)
            make.height.equalTo(3)
            make.width.equalTo(containerView.snp.width).multipliedBy(0.5)
            make.leading.equalToSuperview()
        }
        
        configureButton(deliveryButton,
                        title: setLocale(name: "DELIVERY"),
                        iconName: "icon_cargo_black")
        configureButton(pickupButton,
                        title: setLocale(name: "PICKUP"),
                        iconName: "icon_pickup_grey")
        
        deliveryButton.addTarget(self, action: #selector(tabTapped(_:)), for: .touchUpInside)
        pickupButton.addTarget(self, action: #selector(tabTapped(_:)), for: .touchUpInside)
        
        updateSelection(index: 0, animated: false)
    }
    
    private func configureButton(_ button: UIButton, title: String, iconName: String) {
        button.backgroundColor = .white
        
        // Icon — масштабируем до 24×24
        let iconSize = CGSize(width: 24, height: 24)
        let sourceImage: UIImage?
        if let img = UIImage(named: iconName) {
            sourceImage = img
        } else {
            let sysName = button.tag == 0 ? "car.fill" : "figure.walk"
            if #available(iOS 13.0, *) {
                sourceImage = UIImage(systemName: sysName)
                if let src = sourceImage {
                    let renderer = UIGraphicsImageRenderer(size: iconSize)
                    let scaled = renderer.image { _ in
                        src.draw(in: CGRect(origin: .zero, size: iconSize))
                    }
                    button.setImage(scaled.withRenderingMode(.alwaysTemplate), for: .normal)
                }
            } else {
                 
            }
        }
        
        
        
        // Title
        button.setTitle("  " + title, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        button.imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        
        // Layout: icon left of text
        button.contentHorizontalAlignment = .center
        button.contentVerticalAlignment = .center
        
        button.snp.makeConstraints { make in
            make.height.equalTo(24)
        }
    }
    
    // MARK: - Selection
    func configure(selectedMethod: String) {
        updateSelection(index: selectedMethod == "pickup" ? 1 : 0, animated: false)
    }
    
    @objc private func tabTapped(_ sender: UIButton) {
        let index = sender.tag
        updateSelection(index: index, animated: true)
        let method = index == 0 ? "delivery" : "pickup"
        onMethodChanged?(method)
    }
    
    private func updateSelection(index: Int, animated: Bool) {
        selectedIndex = index
        
        let activeColor = COLOR_APP_PURPLE
        let inactiveColor = COLOR_APP_TEXT_DARK
        
        deliveryButton.tintColor = index == 0 ? activeColor : inactiveColor
        deliveryButton.setTitleColor(index == 0 ? activeColor : inactiveColor, for: .normal)
        deliveryButton.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: index == 0 ? .medium : .regular)
        
        pickupButton.tintColor = index == 1 ? activeColor : inactiveColor
        pickupButton.setTitleColor(index == 1 ? activeColor : inactiveColor, for: .normal)
        pickupButton.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: index == 1 ? .medium : .regular)
        
        // Move indicator
        let duration = animated ? 0.2 : 0.0
        UIView.animate(withDuration: duration) {
            self.indicatorView.snp.remakeConstraints { make in
                make.bottom.equalTo(self.separatorLine.snp.top)
                make.height.equalTo(3)
                make.width.equalTo(self.containerView.snp.width).multipliedBy(0.5)
                if index == 0 {
                    make.leading.equalToSuperview()
                } else {
                    make.trailing.equalToSuperview()
                }
            }
            self.containerView.layoutIfNeeded()
        }
    }
}
