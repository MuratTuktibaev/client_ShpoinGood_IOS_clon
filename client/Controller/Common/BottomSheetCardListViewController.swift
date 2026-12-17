//
//  BottomSheetCardListViewController.swift
//  client
//
//  Created by Antigravity on 01.09.2026.
//

import UIKit
import SnapKit
import Kingfisher

class BottomSheetCardListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    
    var cards: [[String: Any]] = []
    var selectedCardId: String?
    var onCardSelected: ((_ card: [String: Any]) -> Void)?
    var onAnotherCardSelected: (() -> Void)?
    
    private let containerView = UIView()
    private let dragHandle = UIView()
    private let titleLabel = UILabel()
    private let tableView = UITableView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        view.backgroundColor = .clear
        
        // Tap gesture on background to dismiss
        let tapBackgroundGesture = UITapGestureRecognizer(target: self, action: #selector(handleBackgroundTap(_:)))
        tapBackgroundGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapBackgroundGesture)
        
        containerView.backgroundColor = .appColorWhite
        containerView.layer.cornerRadius = 12
        containerView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        containerView.layer.masksToBounds = true
        view.addSubview(containerView)
        
        containerView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.top.equalToSuperview()
        }
        
        dragHandle.backgroundColor = UIColor(hexString: "#E0E0E0", alpha: 1)
        dragHandle.layer.cornerRadius = 2
        containerView.addSubview(dragHandle)
        dragHandle.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(8)
            make.centerX.equalToSuperview()
            make.width.equalTo(64)
            make.height.equalTo(4)
        }
        
        titleLabel.text = setLocale(name: "SELECT_CARD")
        titleLabel.font = UIFont(name: "Rubik-Medium", size: 20)
        titleLabel.textColor = .appColorTextDark
        containerView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(dragHandle.snp.bottom).offset(16)
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
        }
        
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.showsVerticalScrollIndicator = false
        tableView.register(BottomSheetCardItemCell.self, forCellReuseIdentifier: BottomSheetCardItemCell.reuseId)
        tableView.register(BottomSheetAnotherCardCell.self, forCellReuseIdentifier: BottomSheetAnotherCardCell.reuseId)
        
        containerView.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(12)
            make.leading.trailing.bottom.equalToSuperview()
        }
    }
    
    @objc private func handleBackgroundTap(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: view)
        if !containerView.frame.contains(location) {
            dismiss(animated: true)
        }
    }
    
    // MARK: - UITableViewDataSource & Delegate
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cards.count + 1
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 64
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.row < cards.count {
            let cell = tableView.dequeueReusableCell(withIdentifier: BottomSheetCardItemCell.reuseId, for: indexPath) as! BottomSheetCardItemCell
            let card = cards[indexPath.row]
            let cardIdStr: String
            if let idInt = card["id"] as? Int {
                cardIdStr = String(idInt)
            } else {
                cardIdStr = card["id"] as? String ?? ""
            }
            let isSelected = (selectedCardId != nil && !selectedCardId!.isEmpty && cardIdStr == selectedCardId)
            cell.configure(with: card, isSelected: isSelected)
            return cell
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: BottomSheetAnotherCardCell.reuseId, for: indexPath) as! BottomSheetAnotherCardCell
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if indexPath.row < cards.count {
            let card = cards[indexPath.row]
            dismiss(animated: true) { [weak self] in
                self?.onCardSelected?(card)
            }
        } else {
            dismiss(animated: true) { [weak self] in
                self?.onAnotherCardSelected?()
            }
        }
    }
}

// MARK: - BottomSheetCardItemCell

private class BottomSheetCardItemCell: UITableViewCell {
    static let reuseId = "BottomSheetCardItemCell"
    
    private let iconImageView = UIImageView()
    private let panLabel = UILabel()
    private let checkImageView = UIImageView()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .default
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.clipsToBounds = true
        contentView.addSubview(iconImageView)
        iconImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(40)
        }
        
        checkImageView.contentMode = .scaleAspectFit
        checkImageView.image = UIImage(named: "icon_checked_purple")
        contentView.addSubview(checkImageView)
        checkImageView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-20)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(24)
        }
        
        panLabel.font = UIFont(name: "Rubik-Regular", size: 14)
        panLabel.textColor = .appColorTextDark
        contentView.addSubview(panLabel)
        panLabel.snp.makeConstraints { make in
            make.leading.equalTo(iconImageView.snp.trailing).offset(12)
            make.trailing.equalTo(checkImageView.snp.leading).offset(-12)
            make.centerY.equalToSuperview()
        }
    }
    
    func configure(with card: [String: Any], isSelected: Bool) {
        panLabel.text = card["pan"] as? String ?? ""
        if let logoUrl = card["logo"] as? String, let url = URL(string: logoUrl) {
            iconImageView.kf.setImage(with: url, placeholder: UIImage(named: "no_photo_offer") ?? UIImage(named: "icon_card"))
        } else {
            iconImageView.image = UIImage(named: "no_photo_offer") ?? UIImage(named: "icon_card")
        }
        checkImageView.isHidden = !isSelected
    }
}

// MARK: - BottomSheetAnotherCardCell

private class BottomSheetAnotherCardCell: UITableViewCell {
    static let reuseId = "BottomSheetAnotherCardCell"
    
    private let iconImageView = UIImageView()
    private let titleLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .default
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.image = UIImage(named: "icon_card")
        contentView.addSubview(iconImageView)
        iconImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(40)
        }
        
        titleLabel.font = UIFont(name: "Rubik-Regular", size: 14)
        titleLabel.textColor = .appColorTextDark
        titleLabel.text = setLocale(name: "PAY_WITH_ANOTHER_CARD")
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(iconImageView.snp.trailing).offset(12)
            make.trailing.equalToSuperview().offset(-20)
            make.centerY.equalToSuperview()
        }
    }
}
