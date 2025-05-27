//
//  VelosharingHistoryVC.swift
//  client
//
//  Created by Ualikhan Sabden on 09.10.2024.
//

import UIKit
import SnapKit

class VelosharingHistoryVC: UIViewController {
    
    let ACTIVITY_NAME = "VelosharingHistoryVC"
    private weak var nBarView: NavBarView!
    private weak var typeSegmentedControl: UISegmentedControl!
    private weak var segmentBottomLineView: UIView!
    private var selectedIndex = 0
    private weak var collectionView: UICollectionView!
    
    private var history = [VelosharingHistory]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUIForView()
        
        typeSegmentedControl.addTarget(self, action: #selector(segmentedControlValueChanged(_:)), for: .valueChanged)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.closeActivity(notification:)),
            name: Notification.Name(rawValue: BROADCAST_CLOSE_ACTIVITY),
            object: nil
        )
    }
    @objc func closeActivity(notification: NSNotification) {
        let answer: String = notification.userInfo?["answer"] as! String
        if answer == self.ACTIVITY_NAME {
            if let nav = self.navigationController {
                self.navigationController?.popToRootViewController(animated: true)
            } else {
                self.dismiss(animated: true)
            }
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.isNavigationBarHidden = true
        getData()
    }
    
    @objc private func segmentedControlValueChanged(_ sender: UISegmentedControl) {
        selectedIndex = sender.selectedSegmentIndex
        updateBottomLinePosition(segmentedControl: sender)
        
        getData()
    }
    
}

extension VelosharingHistoryVC {
    private func getData() {
        let velosharing = Velosharing()
        var params: [String: Any] = ["page": 1,
                                     "page_size": 20,
                                     "status": ((selectedIndex == 0) ? "active" : "finished")]
        velosharing.postOrdersHistoryVelosharingFromServer(activity: self,
                                                           params: params) { [weak self] detail in
            guard let self = self else { return }
            self.history = VelosharingHistoryMain(dictionary: detail).items
            
            DispatchQueue.main.async {
                self.collectionView.reloadData()
            }
        } error: { [weak self] error in
            guard let self = self else { return }
            self.showErrorAlert(error: error)
        }
        
    }
    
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
    
}
extension VelosharingHistoryVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let vc = VelosharingHistoryDetailVC(id: history[indexPath.item].id)
        vc.modalPresentationStyle = .overFullScreen
        self.present(vc, animated: true)
    }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return history.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "VelosharingHistoryCell", for: indexPath) as! VelosharingHistoryCell
        cell.configure(history[indexPath.item])
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return .init(width: collectionView.frame.width, height: 118)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
}

extension VelosharingHistoryVC {
    
    private func setupUIForView() {
        view.backgroundColor = .appColorWhite
        makeNavBarView()
        makeTypeSegmentedControl()
        makeSegmentBottomLineView()
        makeCollectionView()
    }
    
    private func makeNavBarView() {
        let nBarView = NavBarView(
            title: setLocale(name: "VELOSHARING"),
            leftImage: .iconArrowLeftBlackMini,
            rightImage: nil)
        
        view.addSubview(nBarView)
        
        nBarView.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(56)
        }
        
        nBarView.left = { [weak self] in
            guard let self = self else { return }
            self.dismiss(animated: true)
        }
        
        self.nBarView = nBarView
    }
    
    private func makeTypeSegmentedControl() {
        let typeSegmentedControl = UISegmentedControl(items: [setLocale(name: "CURRENT"), setLocale(name: "COMPLETED")])
        typeSegmentedControl.setTitleTextAttributes([NSAttributedString.Key.font: UIFont(name: "Rubik-Regular", size: 16)!, NSAttributedString.Key.foregroundColor: UIColor.appColorTextMiddle], for: .normal)
        typeSegmentedControl.setTitleTextAttributes([NSAttributedString.Key.font: UIFont(name: "Rubik-Regular", size: 16)!, NSAttributedString.Key.foregroundColor: UIColor.appColorTextDark], for: .selected)
        
        typeSegmentedControl.setBackgroundImage(UIImage(), for: .normal, barMetrics: .default)
        typeSegmentedControl.setBackgroundImage(UIImage(), for: .selected, barMetrics: .default)
        typeSegmentedControl.setDividerImage(UIImage(), forLeftSegmentState: .normal, rightSegmentState: .normal, barMetrics: .default)
        
        typeSegmentedControl.layer.shadowColor = UIColor.clear.cgColor
        typeSegmentedControl.layer.shadowOpacity = 0
        typeSegmentedControl.layer.shadowOffset = .zero
        typeSegmentedControl.layer.shadowRadius = 0
        
        typeSegmentedControl.layer.borderWidth = 0
        typeSegmentedControl.layer.borderColor = UIColor.clear.cgColor
        
        typeSegmentedControl.selectedSegmentIndex = selectedIndex
        
        view.addSubview(typeSegmentedControl)
        typeSegmentedControl.snp.makeConstraints {
            $0.top.equalTo(nBarView.snp.bottom)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(48)
        }
        
        self.typeSegmentedControl = typeSegmentedControl
    }
    
    private func makeSegmentBottomLineView() {
        let bottomLineView = UIView()
        bottomLineView.backgroundColor = UIColor.appColorPurple
        bottomLineView.layer.cornerRadius = 2
        bottomLineView.clipsToBounds = true
        
        let segmentWidth = (UIScreen.main.bounds.width / 2) - 40
        
        view.addSubview(bottomLineView)
        bottomLineView.snp.makeConstraints {
            $0.width.equalTo(segmentWidth)
            $0.height.equalTo(3)
            $0.bottom.equalTo(typeSegmentedControl.snp.bottom)
            $0.leading.equalTo(typeSegmentedControl.snp.leading).offset(20)
        }
        
        self.segmentBottomLineView = bottomLineView
    }
    
    private func updateBottomLinePosition(segmentedControl: UISegmentedControl) {
        guard let bottomLineView = self.segmentBottomLineView else { return }
        
        let segmentWidth = segmentedControl.frame.width / CGFloat(segmentedControl.numberOfSegments)
        
        let selectedSegmentIndex = CGFloat(segmentedControl.selectedSegmentIndex)
        
        bottomLineView.snp.remakeConstraints {
            $0.width.equalTo(segmentWidth - 40)
            $0.height.equalTo(3)
            $0.bottom.equalTo(segmentedControl.snp.bottom)
            $0.leading.equalTo(segmentedControl.snp.leading).offset(20 + (segmentWidth * selectedSegmentIndex))
        }
        
        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }
    }
    
    private func makeCollectionView() {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        
        collectionView.backgroundColor = .appColorWhite
        collectionView.register(VelosharingHistoryCell.self, forCellWithReuseIdentifier: "VelosharingHistoryCell")
        
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.contentInset = .init(top: 10, left: 0, bottom: 20, right: 0)
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints {
            $0.top.equalTo(segmentBottomLineView.snp.bottom)
            $0.leading.trailing.bottom.equalToSuperview()
        }
        
        self.collectionView = collectionView
    }
}


class VelosharingHistoryCell: UICollectionViewCell {
    
    private weak var separatorLineView: UIView!
    private weak var containerView: UIView!
    private weak var statusView: UIView!
    private weak var statusLabel: UILabel!
    private weak var nameLabel: UILabel!
    private weak var descLabel: UILabel!
    private weak var payStatusLabel: UILabel!
    private weak var priceLabel: UILabel!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUIForView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    func configure(_ history: VelosharingHistory) {
        statusView.backgroundColor = history.status.setableColor
        statusLabel.text = history.status.name
        
        nameLabel.text = history.velosharing.name
        descLabel.text = "#\(history.id) \(setLocale(name: "RENT_FROM")) \(history.date_from) \(setLocale(name: "RENT_TO")) \(history.date_to)"
        
        payStatusLabel.text = history.payment.name
        payStatusLabel.textColor = history.payment.setableColor
        
        priceLabel.text = history.cost
    }
}


//UI
extension VelosharingHistoryCell {
    
    private func setupUIForView() {
        makeSeparatorLineView()
        makeContainerView()
        makeStatusView()
        makeStatusLabel()
        makeNameLabel()
        makeDescLabel()
        makePayStatusLabel()
        makePriceLabel()
    }
    
    private func makeSeparatorLineView() {
        let separatorLineView = UIView()
        separatorLineView.backgroundColor = .appColorLightGrey
        separatorLineView.clipsToBounds = true
        
        contentView.addSubview(separatorLineView)
        separatorLineView.snp.makeConstraints { make in
            make.bottom.equalToSuperview().offset(-15)
            make.leading.trailing.equalToSuperview().inset(18)
            make.height.equalTo(0.6)
        }
        
        self.separatorLineView = separatorLineView
    }
    
    private func makeContainerView() {
        let containerView = UIView()
        containerView.backgroundColor = .appColorWhite
        
        contentView.addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(16)
            make.leading.trailing.equalToSuperview().inset(18)
        }
        
        self.containerView = containerView
    }
    
    private func makeStatusView() {
        let statusView = UIView()
        statusView.backgroundColor = .appColorGreen
        statusView.layer.cornerRadius = 12
        containerView.addSubview(statusView)
        
        statusView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(6)
            make.trailing.equalToSuperview().offset(-4)
        }
        
        self.statusView = statusView
    }
    
    private func makeStatusLabel() {
        let statusLabel = UILabel()
        statusLabel.font = UIFont.init(name: "Rubik-Regular", size: 12)
        statusLabel.textColor = UIColor.white
        statusLabel.text = "В аренде"
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 1
        
        statusView.addSubview(statusLabel)
        statusLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(13.5)
            make.top.bottom.equalToSuperview().inset(4)
        }
        
        self.statusLabel = statusLabel
    }
    
    private func makeNameLabel() {
        let nameLabel = UILabel()
        nameLabel.font = UIFont.init(name: "Rubik-Medium", size: 14)
        nameLabel.textColor = UIColor.appColorTextDark
        nameLabel.text = "Mingto Monster 60V/20Ah"
        nameLabel.textAlignment = .left
        nameLabel.numberOfLines = 2
        
        containerView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { make in
            make.top.leading.equalToSuperview()
            make.trailing.equalTo(statusView.snp.leading).offset(-20)
        }
        
        self.nameLabel = nameLabel
    }
    
    private func makeDescLabel() {
        let descLabel = UILabel()
        descLabel.font = UIFont.init(name: "Rubik-Regular", size: 12)
        descLabel.textColor = UIColor.appColorTextDark
        descLabel.text = "#21345 от 28.05.2022  до 28.05.2022"
        descLabel.textAlignment = .left
        descLabel.numberOfLines = 1
        
        containerView.addSubview(descLabel)
        descLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.greaterThanOrEqualTo(nameLabel.snp.bottom).offset(8)
            make.top.equalTo(statusView.snp.bottom).offset(14)
        }
        
        self.descLabel = descLabel
    }
    
    private func makePayStatusLabel() {
        let payStatusLabel = UILabel()
        payStatusLabel.font = UIFont.init(name: "Rubik-Medium", size: 12)
        payStatusLabel.textColor = UIColor.appColorGreen
        payStatusLabel.text = "Оплачено"
        payStatusLabel.textAlignment = .left
        payStatusLabel.numberOfLines = 1
        
        containerView.addSubview(payStatusLabel)
        payStatusLabel.snp.makeConstraints { make in
            make.top.equalTo(descLabel.snp.bottom).offset(8)
            make.leading.equalToSuperview()
            make.bottom.equalToSuperview().offset(-8)
        }
        
        self.payStatusLabel = payStatusLabel
    }
    
    private func makePriceLabel() {
        let priceLabel = UILabel()
        priceLabel.font = UIFont.init(name: "Rubik-Medium", size: 12)
        priceLabel.textColor = UIColor.appColorTextDark
        priceLabel.text = "3000 ₽"
        priceLabel.textAlignment = .right
        priceLabel.numberOfLines = 1
        
        containerView.addSubview(priceLabel)
        priceLabel.snp.makeConstraints { make in
            make.top.equalTo(descLabel.snp.bottom).offset(8)
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview().offset(-8)
        }
        
        self.priceLabel = priceLabel
    }
}
