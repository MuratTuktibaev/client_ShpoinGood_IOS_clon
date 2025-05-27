//
//  PointSortCell.swift
//  client
//
//  Created by Ualikhan Sabden on 13.01.2025.
//

import UIKit
import SnapKit

class PointSortCell: UITableViewCell {
    private weak var containerView: UIView!
    private weak var leftImageView: UIImageView!
    private weak var titleLabel: UILabel!
    
    weak var vc: UIViewController!
    var type: String = ""
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUIForView()
        let gesture = UITapGestureRecognizer(target: self, action: #selector(tapped))
        containerView.addGestureRecognizer(gesture)
    }
    
    @objc private func tapped() {
        let panVC = PointSortVC(type: self.type)
        
        panVC.panDismissHandler = { [weak self] sort in
            guard let self = self,
                  let currentVC = self.vc else {
                panVC.dismiss(animated: true)
                return
            }
            
            if let currentVC = currentVC as? PointOneLevelViewController {
                currentVC.sort = sort
            } else if let currentVC = currentVC as? PointTwoLevelViewController {
                currentVC.sort = sort
            } else if let currentVC = currentVC as? PointTwoLevelChildrenViewController {
                currentVC.sort = sort
            }
            
            panVC.dismiss(animated: true)
            
        }
        
        
        self.vc?.presentPanModal(panVC)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(vc: PointOneLevelViewController) {
        self.vc = vc
        self.type = vc.sort
    }
    
    func configure(vc: PointTwoLevelViewController) {
        self.vc = vc
        self.type = vc.sort
    }
    
    func configure(vc: PointTwoLevelChildrenViewController) {
        self.vc = vc
        self.type = vc.sort
    }
    
    private func setupUIForView() {
        contentView.backgroundColor = .appColorWhite
        
        let containerView = UIView()
        containerView.layer.cornerRadius = 12
        containerView.clipsToBounds = true
        containerView.layer.masksToBounds = true
        containerView.layer.borderColor = UIColor.appColorPurple.cgColor
        containerView.layer.borderWidth = 0.4

        contentView.addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(8)
            make.leading.equalToSuperview().offset(20)
            make.height.equalTo(40)
        }
        self.containerView = containerView
        
        let leftImageView = UIImageView()
        leftImageView.contentMode = .scaleAspectFit
        leftImageView.image = .iconSortBlack
        
        containerView.addSubview(leftImageView)
        leftImageView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(8)
            make.leading.equalToSuperview().offset(16)
            make.size.equalTo(24)
        }
        
        self.leftImageView = leftImageView
        
        let titleLabel = UILabel()
        titleLabel.font = UIFont.init(name: "Rubik-Regular", size: 16)
        titleLabel.textColor = UIColor.appColorTextDark
        titleLabel.text = setLocale(name: "SORT")
        titleLabel.textAlignment = .left
        
        containerView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalTo(leftImageView.snp.trailing).offset(4)
            make.trailing.equalToSuperview().offset(-16)
        }
        
        self.titleLabel = titleLabel
    }
    
    
    
}
