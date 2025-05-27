//
//  MainVelosharingSearchCell.swift
//  client
//
//  Created by Ualikhan Sabden on 21.09.2024.
//

import UIKit
import SnapKit


class MainVelosharingSearchCell: UICollectionViewCell {
    
    var needSearch: ((String) ->())?
    var sharePressed: (() -> ())?
    private weak var containerView: UIView!
    private weak var searchContainerView: UIStackView!
    private weak var searchTextField: UITextField!
    
    private weak var searchButton: UIButton!
    private weak var clearButton: UIButton!
    private weak var shareButton: UIButton!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUIForView()
        searchTextField.delegate = self
        searchTextField.addTarget(self, action: #selector(handleTextEndEditing), for: .editingDidEnd)
        searchButton.addTarget(self, action: #selector(handleSearchPressed), for: .touchUpInside)
        clearButton.addTarget(self, action: #selector(handleClearPressed), for: .touchUpInside)
        
        shareButton.addTarget(self, action: #selector(handleSharePressed), for: .touchUpInside)
    }
    
    @objc private func handleTextEndEditing() {
        handleSearchPressed()
    }
    @objc private func handleSearchPressed() {
        if let text = searchTextField.text, text.count > 0 {
            needSearch?(text)
        }
    }
    @objc private func handleClearPressed() {
        if let text = searchTextField.text, text.count > 0 {
            searchTextField.text = ""
            needSearch?("")
        }
    }
    @objc private func handleSharePressed() {
        sharePressed?()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
}

extension MainVelosharingSearchCell: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            handleSearchPressed()  // Вызываем поиск при нажатии на Return
            return true
        }
}

//UI
extension MainVelosharingSearchCell {
    
    private func setupUIForView() {
        makeContainerView()
        makeSearchContainerView()
        makeSearchTextField()
        makeSearchButton()
        makeClearButton()
        makeShareButton()
    }
    
    private func makeContainerView() {
        let containerView = UIView()
        
        contentView.addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(8)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        self.containerView = containerView
    }
    
    private func makeSearchContainerView() {
        let searchContainerView = UIStackView()
        searchContainerView.spacing = 16
        searchContainerView.axis = .horizontal
        searchContainerView.distribution = .fill
        
        containerView.addSubview(searchContainerView)
        searchContainerView.snp.makeConstraints {
            $0.edges.equalToSuperview()
            $0.height.equalTo(40)
        }
        
        self.searchContainerView = searchContainerView
    }
    
    private func makeSearchTextField() {
        let searchTextField = UITextField()
        searchTextField.backgroundColor = UIColor.appColorBack
        searchTextField.layer.cornerRadius = 12
        searchTextField.layer.borderColor = UIColor.appColorGrey.cgColor
        searchTextField.layer.borderWidth = 0.5
        searchTextField.clipsToBounds = true
        
        searchTextField.placeholder = setLocale(name: "WHAT_YOU_LOOKING_FOR")
        searchTextField.font = UIFont.init(name: "Rubik-Regular", size: 14)
        searchTextField.setLeftPaddingPoints(10)
        searchTextField.clearButtonMode = .never
        searchTextField.returnKeyType = .search
//        let searchImage = UIImageView(image: UIImage(resource: .searchViewIcon))
//        searchImage.contentMode = .center
//        let searchView = UIView(frame: CGRect(x: 0, y: 0, width: 48, height: 24))
//        searchView.addSubview(searchImage)
//        searchImage.frame = CGRect(x: 16, y: 0, width: 24, height: 24)
//        searchTextField.leftView = searchView
//        searchTextField.leftViewMode = .always
        
        searchContainerView.addArrangedSubview(searchTextField)
        
        self.searchTextField = searchTextField
    }
    
    private func makeSearchButton() {
        let searchButton = UIButton(type: .custom)
        if #available(iOS 13.0, *) {
            searchButton.setImage(UIImage(resource: .searchViewIcon).withTintColor(.appColorTextDark), for: .normal)
        } else {
            let tintedImage = tintImage(image: UIImage(resource: .searchViewIcon), color: .appColorTextDark)
            shareButton.setImage(tintedImage, for: .normal)
        }
        if #available(iOS 15.0, *) {
            searchButton.configuration?.contentInsets = .init(top: 8, leading: 8, bottom: 8, trailing: 8)
        } else {
            searchButton.contentEdgeInsets = .init(top: 8, left: 8, bottom: 8, right: 8)
        }
        searchButton.layer.zPosition = 0
        containerView.addSubview(searchButton)
        searchButton.snp.makeConstraints {
            $0.centerY.equalTo(searchTextField.snp.centerY)
            $0.trailing.equalTo(searchTextField.snp.trailing).inset(16)
            $0.size.equalTo(24)
        }
        
        self.searchButton = searchButton
    }
    
    private func makeClearButton() {
        let clearButton = UIButton(type: .custom)
        if #available(iOS 13.0, *) {
            clearButton.setImage(UIImage(resource: .iconCloseBlack).withTintColor(.appColorTextDark), for: .normal)
        } else {
            let tintedImage = tintImage(image: UIImage(resource: .iconCloseBlack), color: .appColorTextDark)
            clearButton.setImage(tintedImage, for: .normal)
        }
        
        if #available(iOS 15.0, *) {
            clearButton.configuration?.contentInsets = .init(top: 8, leading: 8, bottom: 8, trailing: 8)
        } else {
            clearButton.contentEdgeInsets = .init(top: 8, left: 8, bottom: 8, right: 8)
        }
        clearButton.layer.zPosition = 0
        containerView.addSubview(clearButton)
        clearButton.snp.makeConstraints {
            $0.centerY.equalTo(searchTextField.snp.centerY)
            $0.trailing.equalTo(searchButton.snp.leading).offset(-8)
            $0.size.equalTo(24)
        }
        
        self.clearButton = clearButton
    }
    
    private func makeShareButton() {
        let shareButton = UIButton(type: .custom)
        if #available(iOS 13.0, *) {
            shareButton.setImage(UIImage(resource: .shareIconBlack).withTintColor(.appColorTextDark), for: .normal)
        } else {
            let tintedImage = tintImage(image: UIImage(resource: .shareIconBlack), color: .appColorTextDark)
            shareButton.setImage(tintedImage, for: .normal)
        }
        if #available(iOS 15.0, *) {
            shareButton.configuration?.contentInsets = .init(top: 8, leading: 8, bottom: 8, trailing: 8)
        } else {
            shareButton.contentEdgeInsets = .init(top: 8, left: 8, bottom: 8, right: 8)
        }
        
        searchContainerView.addArrangedSubview(shareButton)
        
        self.shareButton = shareButton
    }
    
    // Функция для перекрашивания изображения в цвет
    func tintImage(image: UIImage, color: UIColor) -> UIImage? {
        UIGraphicsBeginImageContextWithOptions(image.size, false, image.scale)
        guard let context = UIGraphicsGetCurrentContext(), let cgImage = image.cgImage else { return nil }
        
        // Отрисовка оригинального изображения
        context.translateBy(x: 0, y: image.size.height)
        context.scaleBy(x: 1.0, y: -1.0)
        context.setBlendMode(.normal)
        let rect = CGRect(x: 0, y: 0, width: image.size.width, height: image.size.height)
        context.clip(to: rect, mask: cgImage)
        
        // Заполнение цветом
        color.setFill()
        context.fill(rect)
        
        // Создание нового изображения
        let tintedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return tintedImage
    }
}
