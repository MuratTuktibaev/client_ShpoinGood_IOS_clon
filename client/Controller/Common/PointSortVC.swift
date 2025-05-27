//
//  PointSortVC.swift
//  client
//
//  Created by Ualikhan Sabden on 13.01.2025.
//

import UIKit
import SnapKit
import PanModal

class PointSortVC: UIViewController {
    
    private var defaultLabel: (UIView, UILabel, UIImageView)!
    private var lowLabel: (UIView, UILabel, UIImageView)!
    private var highLabel: (UIView, UILabel, UIImageView)!
    
    private var type: String
    
    var panDismissHandler: ((String)  -> ())?
    
    init(type: String) {
        self.type = type
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUIForView()
        
        let defaultGesture = UITapGestureRecognizer(target: self, action: #selector(defaultGestureTapped))
        defaultLabel.0.addGestureRecognizer(defaultGesture)
        
        let lowGesture = UITapGestureRecognizer(target: self, action: #selector(lowGestureTapped))
        lowLabel.0.addGestureRecognizer(lowGesture)
        
        let highGesture = UITapGestureRecognizer(target: self, action: #selector(highGestureTapped))
        highLabel.0.addGestureRecognizer(highGesture)
    }
    
    @objc private func defaultGestureTapped() {
        if type == "" {
            self.dismiss(animated: true)
        } else {
            type = ""
            defaultLabel.1.textColor = UIColor.appColorPurple
            defaultLabel.2.image = UIImage(resource: .mark)
            lowLabel.1.textColor = UIColor.appColorTextDark
            defaultLabel.2.image = nil
            highLabel.1.textColor = UIColor.appColorTextDark
            defaultLabel.2.image = nil
            
            panDismissHandler?(type)
        }
    }
    
    @objc private func lowGestureTapped() {
        if type == "price" {
            self.dismiss(animated: true)
        } else {
            type = "price"
            defaultLabel.1.textColor = UIColor.appColorTextDark
            defaultLabel.2.image = nil
            lowLabel.1.textColor = UIColor.appColorPurple
            defaultLabel.2.image = UIImage(resource: .mark)
            highLabel.1.textColor = UIColor.appColorTextDark
            defaultLabel.2.image = nil
            
            panDismissHandler?(type)
            
        }
    }
    
    @objc private func highGestureTapped() {
        if type == "-price" {
            self.dismiss(animated: true)
        } else {
            type = "-price"
            defaultLabel.1.textColor = UIColor.appColorTextDark
            defaultLabel.2.image = nil
            lowLabel.1.textColor = UIColor.appColorTextDark
            defaultLabel.2.image = nil
            highLabel.1.textColor = UIColor.appColorPurple
            defaultLabel.2.image = UIImage(resource: .mark)
            
            panDismissHandler?(type)
            
        }
    }
    
    private func setupUIForView() {
        view.backgroundColor = .appColorWhite
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.distribution = .fillEqually
        stackView.spacing = 2
        
        
        let defaultLabel = makeLabel(title: setLocale(name: "BY_DEFAULT"), "")
        stackView.addArrangedSubview(defaultLabel.0)
        self.defaultLabel = defaultLabel
        
        let lowLabel = makeLabel(title: setLocale(name: "SORT_CHEEP"), "price")
        stackView.addArrangedSubview(lowLabel.0)
        self.lowLabel = lowLabel
        
        let highLabel = makeLabel(title: setLocale(name: "SORT_EXPENSIVE"), "-price")
        stackView.addArrangedSubview(highLabel.0)
        self.highLabel = highLabel
        
        view.addSubview(stackView)
        stackView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(148)
        }
    }
    
    private func makeLabel(title: String, _ labelType: String) -> (UIView, UILabel, UIImageView) {
        let view = UIView()
        
        let label = UILabel()
        label.font = UIFont.init(name: "Rubik-Regular", size: 16)
        label.textColor = (type == labelType) ? UIColor.appColorPurple : UIColor.appColorTextDark
        label.text = title
        label.textAlignment = .left
        
        view.addSubview(label)
        label.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(12)
            make.leading.top.bottom.equalToSuperview()
            make.trailing.equalToSuperview().offset(24)
        }
        
        let rightImageView = UIImageView()
        rightImageView.contentMode = .scaleAspectFit
        rightImageView.image = (type == labelType) ? UIImage(resource: .mark) : nil
        
        view.addSubview(rightImageView)
        rightImageView.snp.makeConstraints { make in
            make.trailing.centerY.equalToSuperview()
            make.size.equalTo(24)
        }
        
        return (view, label, rightImageView)
    }
}

extension PointSortVC: PanModalPresentable {
    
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
        return .contentHeightIgnoringSafeArea(190)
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
