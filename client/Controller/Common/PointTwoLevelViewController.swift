//
//  PointTwoLevel.swift
//  client
//
//  Created by Nurlan Baimbetov on 13.08.2022.
//

import UIKit
import AVFoundation
import RippleEffect
import ProgressHUD
import InfiniteScrolling
import BonsaiController
import FSPagerView

class PointTwoLevelMinCostDeliveryCell: UITableViewCell {
    

    @IBOutlet weak var minCostView: UIView!
    @IBOutlet weak var minCostHeaderLabel: UILabel!
    @IBOutlet weak var minCostValueLabel: UILabel!
    @IBOutlet weak var deliveryView: UIView!
    @IBOutlet weak var deliveryHeaderLabel: UILabel!
    @IBOutlet weak var deliveryValueLabel: UILabel!
    @IBOutlet weak var timeView: UIView!
    @IBOutlet weak var timeHeaderLabel: UILabel!
    @IBOutlet weak var timeValueLabel: UILabel!
    private weak var containerView: UIView!
    
    private weak var stackView: UIStackView!
    private weak var mainSpacer: UIView!
    private weak var pickupWrapper: UIView!
    private weak var pickupOnlyLabel: UILabel!
    private var timeViewAndLabel: (UIView, UILabel)!
    private var minCostViewAndLabel: (UIView, UILabel)!
    private var deliveryPriceViewAndLabel: (UIView, UILabel)!
    private var pickupViewAndLabel: (UIView, UILabel)!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.contentView.subviews.forEach { $0.removeFromSuperview() }
        setupUI()
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    private func setupUI() {
        self.backgroundColor = .clear
        self.contentView.backgroundColor = .clear
        self.selectionStyle = .none
        
        let verticalStackView = UIStackView()
        verticalStackView.axis = .vertical
        verticalStackView.spacing = 8
        verticalStackView.alignment = .fill
        verticalStackView.distribution = .fill
        
        contentView.addSubview(verticalStackView)
        verticalStackView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(8)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        let pickupOnlyLabel = UILabel()
        pickupOnlyLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        pickupOnlyLabel.textColor = .appColorPurple
        pickupOnlyLabel.textAlignment = .left
        pickupOnlyLabel.numberOfLines = 0
        pickupOnlyLabel.isHidden = true
        self.pickupOnlyLabel = pickupOnlyLabel
        
        verticalStackView.addArrangedSubview(pickupOnlyLabel)
        
        let containerView = UIView()
        containerView.backgroundColor = .clear
        self.containerView = containerView
        
        verticalStackView.addArrangedSubview(containerView)
        
        makeStackView()
        makePickupViewAndLabel()
        makeMinCostViewAndLabel()
        makeDeliveryPriceViewAndLabel()
        makeTimeViewAndLabel()
        
        self.mainSpacer.removeFromSuperview()
        self.stackView.addArrangedSubview(self.mainSpacer)
    }
    
    private func makeStackView() {
        let stackView = UIStackView()
        stackView.spacing = 8
        stackView.axis = .horizontal
        stackView.distribution = .fill
        
        containerView.addSubview(stackView)
        stackView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        self.stackView = stackView
        
        let spacer = UIView()
        spacer.backgroundColor = .clear
        spacer.setContentHuggingPriority(UILayoutPriority(rawValue: 1), for: .horizontal)
        spacer.isHidden = true
        stackView.addArrangedSubview(spacer)
        self.mainSpacer = spacer
    }
    
    private func makeMinCostViewAndLabel() {
        let viewAndLabel = createViewAndLabel(image: UIImage(named: "icon_point_min_cost_black") ?? UIImage(), topText: setLocale(name: "ORDER_FROM"), text: "")
        stackView.addArrangedSubview(viewAndLabel.0)
        self.minCostViewAndLabel = viewAndLabel
    }
    
    private func makeDeliveryPriceViewAndLabel() {
        let viewAndLabel = createViewAndLabel(image: UIImage(named: "icon_cargo_black") ?? UIImage(), topText: setLocale(name: "DELIVERY"), text: "")
        stackView.addArrangedSubview(viewAndLabel.0)
        self.deliveryPriceViewAndLabel = viewAndLabel
    }
    
    private func makeTimeViewAndLabel() {
        let viewAndLabel = createViewAndLabel(image: UIImage(named: "icon_clock_black") ?? UIImage(), topText: setLocale(name: "TIME_LABEL"), text: "")
        stackView.addArrangedSubview(viewAndLabel.0)
        self.timeViewAndLabel = viewAndLabel
    }
    
    private func makePickupViewAndLabel() {
        let image = UIImage(named: "icon_marker_black") ?? UIImage()
        let viewAndLabel = createViewAndLabel(image: image, topText: setLocale(name: "GET_HERE"), text: "")
        
        stackView.addArrangedSubview(viewAndLabel.0)
        
        self.pickupWrapper = viewAndLabel.0
        self.pickupViewAndLabel = viewAndLabel
    }
    
    private func createViewAndLabel(image: UIImage, topText: String, text: String) -> (UIView, UILabel) {
        let imageView = UIImageView()
        imageView.image = image.withTintColor(.appColorTextDark)
        imageView.contentMode = .scaleAspectFit
        
        let titleLabel = UILabel()
        titleLabel.text = topText
        titleLabel.tag = 1001
        titleLabel.font = UIFont(name: "Rubik-Regular", size: 12)
        titleLabel.textColor = .appColorTextDark
        titleLabel.textAlignment = .left
        titleLabel.numberOfLines = 1
        titleLabel.setContentHuggingPriority(.required, for: .vertical)
        titleLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        let subtitleLabel = UILabel()
        subtitleLabel.text = text
        subtitleLabel.font = UIFont(name: "Rubik-Regular", size: 10)
        subtitleLabel.textColor = .appColorTextMiddle
        subtitleLabel.textAlignment = .left
        subtitleLabel.numberOfLines = 1
        subtitleLabel.setContentHuggingPriority(.required, for: .vertical)
        subtitleLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        let stackView = UIStackView(arrangedSubviews: [
            { let s = UIStackView(arrangedSubviews: [UIView(), imageView, UIView()]); s.axis = .vertical; s.distribution = .equalCentering; return s }(),
            { let s = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel]); s.axis = .vertical; s.distribution = .fill; s.spacing = 2; return s }()
        ])
        stackView.axis = .horizontal
        stackView.distribution = .fill
        stackView.spacing = 8
        
        imageView.snp.makeConstraints {
            $0.size.equalTo(24)
            $0.centerY.equalToSuperview()
        }
        
        let view = UIView()
        view.backgroundColor = .appColorBack
        view.layer.borderColor = UIColor.appColorGrey.cgColor
        view.layer.cornerRadius = 12
        view.layer.borderWidth = 0.5
        view.clipsToBounds = true
        view.layer.masksToBounds = true
        
        view.addSubview(stackView)
        stackView.snp.makeConstraints {
            $0.top.bottom.equalToSuperview().inset(8.5)
            $0.leading.trailing.equalToSuperview().inset(12)
        }
        
        return (view, subtitleLabel)
    }
    
    func refreshField(field: [String: Any], index: Int, vc: PointTwoLevelViewController) {
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let section = self.vc?.current_point?["section"] as? [String: Any]
            let sectionKey = section?["key"] as? String ?? ""
            let isRestaurantOrShop = (sectionKey == "restaurant" || sectionKey == "shop")
            
            if !isRestaurantOrShop {
                self.pickupOnlyLabel.isHidden = true
                self.pickupWrapper.isHidden = false
                if let titleLbl = self.pickupWrapper.viewWithTag(1001) as? UILabel {
                    titleLbl.text = setLocale(name: "ADDRESS") + ":"
                }
                
                let region = self.vc?.current_point?["region"] as? String ?? ""
                let street = self.vc?.current_point?["street"] as? String ?? ""
                let house  = self.vc?.current_point?["house"]  as? String ?? ""
                let address = self.vc?.current_point?["address"] as? String ?? ""
                self.pickupViewAndLabel.1.text = (region.isEmpty && street.isEmpty) ? address : [region, street, house].filter { !$0.isEmpty }.joined(separator: ", ")
                
                let symbol = GloVar.shared.SETTINGS["currency_symbol"] as? String ?? "₸"
                if let min_cost_val = self.vc?.current_point?["min_cost"] as? Double, min_cost_val > 0 {
                    self.minCostViewAndLabel.0.isHidden = false
                    self.minCostViewAndLabel.1.text = String(format: "%g", min_cost_val) + symbol
                } else {
                    self.minCostViewAndLabel.0.isHidden = true
                }
                
                self.deliveryPriceViewAndLabel.0.isHidden = true
                self.timeViewAndLabel.0.isHidden = true
                
            } else if self.vc?.DELIVERY_PICKUP_METHOD == "pickup" {
                if let titleLbl = self.pickupWrapper.viewWithTag(1001) as? UILabel {
                    titleLbl.text = setLocale(name: "GET_HERE")
                }
                self.deliveryPriceViewAndLabel.0.isHidden = true
                
                let hasDelivery = self.vc?.current_point?["has_delivery"] as? Bool ?? true
                if !hasDelivery {
                    self.pickupOnlyLabel.isHidden = false
                    self.pickupOnlyLabel.text = setLocale(name: "ONLY_PICKUP")
                } else {
                    self.pickupOnlyLabel.isHidden = true
                }
                self.stackView.distribution = .fill
                self.mainSpacer.isHidden = false
                
                self.pickupWrapper.isHidden = false
                
                let region = self.vc?.current_point?["region"] as? String ?? ""
                let street = self.vc?.current_point?["street"] as? String ?? ""
                let house  = self.vc?.current_point?["house"]  as? String ?? ""
                let address = self.vc?.current_point?["address"] as? String ?? ""
                self.pickupViewAndLabel.1.text = (region.isEmpty && street.isEmpty) ? address : [region, street, house].filter { !$0.isEmpty }.joined(separator: ", ")
                
                let symbol = GloVar.shared.SETTINGS["currency_symbol"] as? String ?? "₸"
                if let min_cost_val = self.vc?.current_point?["min_cost"] as? Double, min_cost_val > 0 {
                    self.minCostViewAndLabel.0.isHidden = false
                    self.minCostViewAndLabel.1.text = String(format: "%g", min_cost_val) + symbol
                } else {
                    self.minCostViewAndLabel.0.isHidden = true
                }
                
                self.timeViewAndLabel.0.isHidden = true
                
            } else {
                if let titleLbl = self.pickupWrapper.viewWithTag(1001) as? UILabel {
                    titleLbl.text = setLocale(name: "GET_HERE")
                }
                self.pickupOnlyLabel.isHidden = true
                self.pickupWrapper.isHidden = true
                self.minCostViewAndLabel.0.isHidden = false
                self.deliveryPriceViewAndLabel.0.isHidden = false
                self.stackView.distribution = .fill
                self.mainSpacer.isHidden = false
                
                let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
                let min_cost = String(format: "%g", self.vc!.current_point!["min_cost"] as! Double)
                self.minCostViewAndLabel.1.text = min_cost + symbol
                
                if self.vc!.current_point!["has_delivery"] as! Bool {
                    if self.vc!.current_point!["zone_status"] as! String == "out" {
                        self.deliveryPriceViewAndLabel.1.text = setLocale(name: "DELIVERY_OUT")
                    } else {
                        if let delivery_cost_label = Int(self.vc!.current_point!["delivery_cost_label"] as? String ?? "0") {
                            if delivery_cost_label == 0 {
                                self.deliveryPriceViewAndLabel.1.text = setLocale(name: "FREE")
                            } else {
                                self.deliveryPriceViewAndLabel.1.text = String(delivery_cost_label) + symbol
                            }
                        } else {
                            if self.vc!.current_point!["delivery_cost"] as! Double == 0.0 {
                                self.deliveryPriceViewAndLabel.1.text = setLocale(name: "FREE")
                            } else {
                                self.deliveryPriceViewAndLabel.1.text = String(self.vc!.current_point!["delivery_cost"] as! Double) + symbol
                            }
                        }
                    }
                } else {
                    self.deliveryPriceViewAndLabel.1.text = setLocale(name: "NO_DELIVERY")
                }
                
                if self.vc!.current_point!["has_delivery"] as! Bool {
                    let time_min = Int(self.vc!.current_point!["delivery_time_min"] as? String ?? "0") ?? 0
                    let time_max = Int(self.vc!.current_point!["delivery_time_max"] as? String ?? "0") ?? 0
                    let delivery = Int((time_min + time_max) / 2)
                    self.timeViewAndLabel.1.text = "~\(delivery) min"
                    self.timeViewAndLabel.0.isHidden = false
                } else {
                    self.timeViewAndLabel.0.isHidden = true
                }
            }
            
            let visibleCount = [
                self.minCostViewAndLabel.0,
                self.deliveryPriceViewAndLabel.0,
                self.timeViewAndLabel.0,
                self.pickupWrapper
            ].filter { !($0?.isHidden ?? true) }.count
            
            if visibleCount >= 3 {
                self.stackView.distribution = .fillEqually
                self.mainSpacer.isHidden = true
            } else {
                self.stackView.distribution = .fill
                self.mainSpacer.isHidden = false
            }
            UIView.performWithoutAnimation {
                self.vc?.table_view.beginUpdates()
                self.vc?.table_view.endUpdates()
            }
        })
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: PointTwoLevelViewController?
}

class PointTwoLevelCloseCell: UITableViewCell {
    @IBOutlet weak var pointCloseLabel: UILabel!
    
    func refreshField() {
        DispatchQueue.main.async(execute: {
            self.pointCloseLabel.text = setLocale(name: "POINT_IS_CLOSED_NEW")
        })
    }
}

class PointTwoLevelSearchOfferCell: UITableViewCell, UITextFieldDelegate {
    @IBOutlet weak var textField: UITextField!
    @IBAction func textField_Change(_ sender: Any) {
        self.vc?.offer_name = self.textField.text!
    }
    @IBOutlet weak var clearTextFieldButton: MKButton!
    @IBAction func clearTextFieldButton_Click(_ sender: Any) {
        GloVar.shared.delay(clearTextFieldButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.textField.text = ""
                self.vc?.offer_name = ""
                self.vc!.refreshPoint()
            })
        }
    }
    @IBOutlet weak var searchTextFieldButton: MKButton!
    @IBAction func searchTextFieldButton_Click(_ sender: Any) {
        GloVar.shared.delay(searchTextFieldButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.vc!.refreshPoint()
            })
        }
    }
    
    @IBAction func tfdidEndediting(_ sender: Any) {
//        if !(textField.text?.isEmpty ?? true) {
//            DispatchQueue.main.async(execute: {
//                self.vc!.refreshPoint()
//            })
//        }
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if !(textField.text?.isEmpty ?? true) {
            DispatchQueue.main.async {
                self.vc!.refreshPoint()
            }
        }
        textField.resignFirstResponder() // Скрыть клавиатуру после нажатия
        return true
    }
    
    func refreshField(field: [String: Any], index: Int, vc: PointTwoLevelViewController) {
        
        DispatchQueue.main.async(execute: {
            setKeyboard(field: self.textField, keyboard: field["keyboard"] as! UIKeyboardType, capitalize: field["capitalize"] as! Bool)
            
            self.textField.text = field["text"] as? String
            self.textField.attributedPlaceholder = NSAttributedString(string: field["hint"] as! String, attributes: [NSAttributedString.Key.foregroundColor: UIColor.appColorTextDark.withAlphaComponent(0.6)])
            
            let paddingLeftView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: self.textField.frame.height))
            let paddingRightView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 80, height: self.textField.frame.height))
            self.textField.rightView = paddingRightView
            self.textField.rightViewMode = .always
            self.textField.leftView = paddingLeftView
            self.textField.leftViewMode = .always
            self.textField.layer.cornerRadius = 12
            self.textField.layer.masksToBounds = true
            self.textField.clipsToBounds = true
            self.textField.returnKeyType = .search
            self.textField.delegate = self
        })
        
        self.field = field
        self.index = index
        self.vc = vc
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: PointTwoLevelViewController?
}

class PointTwoLevelBannerItemCell: FSPagerViewCell {
    
    var bannerImage: DownloadableImageView!
    var bannerButton: MKButton!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupUI()
    }
    
    private func setupUI() {
        contentView.backgroundColor = .clear
        contentView.layer.shadowColor = nil
        contentView.layer.shadowRadius = 0
        contentView.layer.shadowOpacity = 0
        contentView.layer.shadowOffset = .zero
        
        bannerImage = DownloadableImageView()
        bannerImage.contentMode = .scaleAspectFill
        bannerImage.clipsToBounds = true
        bannerImage.layer.cornerRadius = 12
        bannerImage.layer.masksToBounds = true
        contentView.addSubview(bannerImage)
        bannerImage.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        bannerButton = MKButton()
        bannerButton.backgroundColor = .clear
        bannerButton.addTarget(self, action: #selector(bannerButton_Click(_:)), for: .touchUpInside)
        contentView.addSubview(bannerButton)
        bannerButton.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    @objc func bannerButton_Click(_ sender: Any) {
        GloVar.shared.delay(bannerButton.rippleDuration) { [weak self] in
            guard let self = self else { return }
            guard let vc = self.vc, vc.BANNER_LIST.indices.contains(self.index) else { return }
            if let link = vc.BANNER_LIST[self.index]["link"] as? String, let linkURL = URL(string: link) {
                UIApplication.shared.open(linkURL)
            }
        }
    }
    
    func refreshField(field: [String: Any], index: Int, vc: PointTwoLevelViewController) {
        self.index = index
        self.field = field
        self.vc = vc
        
        DispatchQueue.main.async(execute: { [weak self] in
            guard let self = self else { return }
            let frame = CGRect(x: 0, y: 0, width: 280, height: 140)
            guard let vc = self.vc, vc.BANNER_LIST.indices.contains(index) else { return }
            self.bannerImage.downloadToCollectionView(
                at: self,
                urlStr: vc.BANNER_LIST[index]["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_banner.png",
                image_frame: frame
            )
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: PointTwoLevelViewController?
}
class PointTwoLevelBannerCell: UITableViewCell, FSPagerViewDelegate, FSPagerViewDataSource {
    
    // Dummy property to satisfy Storyboard KVC compliance (stale outlet reference)
    @IBOutlet var collectionView: UICollectionView?
    
    var pagerView: FSPagerView!
    
    func refreshField(field: [String: Any], index: Int, vc: PointTwoLevelViewController) {
        DispatchQueue.main.async(execute: { [weak self] in
            guard let self = self else { return }
            
            self.field = field
            self.index = index
            self.vc = vc
            
            self.banner_page_current = 1
            
            self.banner_total_count = field["total_count"] as! Int
            self.banner_page_count = field["page_count"] as! Int
            self.banner_page_current = field["page_current"] as! Int
            self.banner_page_size = field["page_size"] as! Int
            
            self.pagerView.reloadData()
            
            // Включаем автоскролл только если баннеров больше одного
            let bannerCount = vc.BANNER_LIST.count
            self.pagerView.automaticSlidingInterval = bannerCount > 1 ? 5.0 : 0
        })
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        contentView.backgroundColor = .appColorWhite
        backgroundColor = .appColorWhite
        
        contentView.layer.shadowColor = nil
        contentView.layer.shadowRadius = 0
        contentView.layer.shadowOpacity = 0
        contentView.layer.shadowOffset = .zero
        
        pagerView = FSPagerView()
        pagerView.delegate = self
        pagerView.dataSource = self
        pagerView.register(PointTwoLevelBannerItemCell.self, forCellWithReuseIdentifier: "banner_item_cell")
        pagerView.itemSize = CGSize(width: 300, height: 140)
        pagerView.interitemSpacing = 16
        // isInfinite включается только когда все страницы загружены
        pagerView.isInfinite = false
        // automaticSlidingInterval включается только если баннеров больше одного
        pagerView.automaticSlidingInterval = 0
        pagerView.contentMode = .center
        pagerView.layer.shadowColor = nil
        pagerView.layer.shadowOpacity = 0
        pagerView.layer.shadowRadius = 0
        pagerView.layer.shadowOffset = .zero
        contentView.addSubview(pagerView)
        
        pagerView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(8)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(140)
            make.bottom.equalToSuperview().offset(-8)
        }
        
    }
    
    var banner_total_count = 0
    var banner_page_count = 0
    var banner_page_current = 1
    var banner_page_size = BANNER_LIST_CNT
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: PointTwoLevelViewController?
    
    var can_refresh = true
    
    func refreshBanner() {
        self.can_refresh = false
        
        let banner = Banner()
        var params = [String: Any]()
        params["city_id"] = self.vc!.current_default_delivery_address["city_id"] as Any
        params["type"] = ""
        params["point_id"] = self.vc!.current_point!["id"] as! String
        params["page"] = self.banner_page_current
        params["page_size"] = self.banner_page_size
        banner.getBannerListFromServer(
            activity: self.vc!,
            params: params,
            success: { [weak self] banner_data in
                DispatchQueue.main.async(execute: {
                    guard let self = self else { return }
                    let banner_list = banner_data["items"] as! Array<[String: Any]>
                    
                    if banner_list.count > 0 {
                        for i in 0...banner_list.count - 1 {
                            let item = banner_list[i]
                            self.vc!.BANNER_LIST.append(item)
                        } 
                        self.pagerView.reloadData()
                        // Включаем автоскролл только если баннеров больше одного
                        let bannerCount = self.vc?.BANNER_LIST.count ?? 0
                        self.pagerView.automaticSlidingInterval = bannerCount > 1 ? 5.0 : 0
                    }
                    self.can_refresh = true
                })
            },
            error: { [weak self] error in
                self?.vc?.showErrorAlert(error: error)
                self?.can_refresh = true
            }
        )
    }
    
    func numberOfItems(in pagerView: FSPagerView) -> Int {
        return self.vc?.BANNER_LIST.count ?? 0
    }
    
    func pagerView(_ pagerView: FSPagerView, cellForItemAt index: Int) -> FSPagerViewCell {
        let cell = pagerView.dequeueReusableCell(withReuseIdentifier: "banner_item_cell", at: index) as! PointTwoLevelBannerItemCell
        if let vc = self.vc, vc.BANNER_LIST.indices.contains(index) {
            cell.refreshField(field: vc.BANNER_LIST[index], index: index, vc: vc)
        }
        return cell
    }
    
    func pagerView(_ pagerView: FSPagerView, willDisplay cell: FSPagerViewCell, forItemAt index: Int) {
        guard let vc = self.vc else { return }
        let totalLoaded = vc.BANNER_LIST.count
        let isLastItem = index == totalLoaded - 1
        
        // Если дошли до последнего загруженного баннера и есть ещё страницы
        if isLastItem && can_refresh && banner_page_current < banner_page_count {
            banner_page_current += 1
            refreshBanner()
        }
        
        // Когда все страницы загружены — включаем бесконечный скролл только если баннеров больше одного
        if banner_page_current >= banner_page_count && !pagerView.isInfinite {
            let bannerCount = vc.BANNER_LIST.count
            pagerView.isInfinite = bannerCount > 1
        }
    }
    
    func pagerView(_ pagerView: FSPagerView, didSelectItemAt index: Int) {
        pagerView.deselectItem(at: index, animated: true)
        pagerView.scrollToItem(at: index, animated: true)
        
        guard let vc = self.vc, vc.BANNER_LIST.indices.contains(index) else { return }
        if let link = vc.BANNER_LIST[index]["link"] as? String, let linkURL = URL(string: link) {
            UIApplication.shared.open(linkURL)
        }
    }
    
}

struct PointTwoLevelInfiniteCatalog {
    var field: [String: Any]?
    weak var vc: PointTwoLevelViewController?
}
extension PointTwoLevelInfiniteCatalog: InfiniteScollingData {}
class PointTwoLevelInfinityCatalogItemCell: UICollectionViewCell {
    @IBOutlet weak var backView: RoundedUIView!
    @IBOutlet weak var catalogNameLabel: UILabel!
    @IBOutlet weak var catalogButton: MKButton!
    @IBAction func catalogButton_Click(_ sender: Any) {
        guard self.vc?.can_refresh == true else { return }
        
        let clickedId = self.field!["id"] as! Int
        // Если нажали на уже активную категорию — игнорируем
        if self.vc!.current_catalog_id == clickedId {
            return
        }
        
        // Блокируем последующие нажатия ДО задержки rippleDuration, 
        // чтобы избежать спама запросов и дублирования
        self.vc?.can_refresh = false
        
        GloVar.shared.delay(catalogButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.vc!.current_catalog_id = clickedId
                if self.field!["name"] as! String == setLocale(name: "ALL") {
                    self.vc!.current_catalog_name = setLocale(name: "SECTIONS")
                    self.vc!.current_catalog_id = 0
                } else {
                    self.vc!.current_catalog_name = self.field!["name"] as! String
                    self.vc!.current_catalog_id = clickedId
                }
                // Очищаем строку поиска
                //self.vc?.offer_name = ""
                // Быстрая загрузка: только обновляем список, без перезагрузки заведения/баннеров/каталога
                if self.vc!.offer_name == "" {
                    self.vc!.refreshChildrenOnly()
                } else {
                    self.vc!.refreshOffersOnly()
                }
                // Скролл к нажатой ячейке обрабатывается в refreshField InfinityCatalogCell
            })
        }
    }
    
    func refreshField(field: [String: Any], itemIndex: Int, catalogTableCell: PointTwoLevelInfinityCatalogCell, vc: PointTwoLevelViewController) {
        
        self.field = field
        self.itemIndex = itemIndex
        self.catalogTableCell = catalogTableCell
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.catalogNameLabel.text = self.field!["name"] as? String
            self.catalogNameLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
            if self.field!["id"] as! Int == self.vc!.current_catalog_id {
                
                self.backView.backgroundColor = COLOR_APP_PURPLE
                self.catalogNameLabel.textColor = COLOR_APP_WHITE
            } else {
                self.backView.backgroundColor = COLOR_APP_WHITE
                self.catalogNameLabel.textColor = COLOR_APP_TEXT_DARK
            }
        })
    }
    
    var field: [String: Any]?
    var itemIndex: Int = 0
    weak var catalogTableCell: PointTwoLevelInfinityCatalogCell?
    weak var vc: PointTwoLevelViewController?
}
class PointTwoLevelInfinityCatalogCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate, InfiniteScrollingBehaviourDelegate {
    
    @IBOutlet weak var collectionView: UICollectionView!
    var infiniteScrollingBehaviour: InfiniteScrollingBehaviour!
    var CATALOG_LIST: Array<PointTwoLevelInfiniteCatalog> = Array<PointTwoLevelInfiniteCatalog>()
    
    func refreshField(field: [String: Any], index: Int, vc: PointTwoLevelViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            if self.infiniteScrollingBehaviour == nil {
                self.collectionView.delegate = self
                self.initInfinityCatalog()
                
                let configuration = CollectionViewConfiguration(layoutType: .numberOfCellOnScreen(5), scrollingDirection: .horizontal)
                self.infiniteScrollingBehaviour = InfiniteScrollingBehaviour(withCollectionView: self.collectionView, andData: self.CATALOG_LIST, delegate: self, configuration: configuration)
                
                if let layout = self.collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
                    layout.estimatedItemSize = .zero
                    layout.invalidateLayout()
                }
                
                self.infiniteScrollingBehaviour.reload(withData: self.CATALOG_LIST)
            } else {
                // Если скролл уже инициализирован, только обновляем цвета ячеек
                // Не вызываем reload(withData:), чтобы не сбрасывать скролл в начало
                self.collectionView.reloadData()
            }
            
            // Скролл к активной категории после того как layout рассчитает размеры ячеек
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
                guard let self = self,
                      let vc = self.vc,
                      vc.needsCatalogScroll,
                      let behaviour = self.infiniteScrollingBehaviour else { return }
                
                vc.needsCatalogScroll = false  // гарантированно сбрасываем, чтобы не дублировать
                
                if let selectedIndex = self.CATALOG_LIST.firstIndex(where: { ($0.field?["id"] as? Int) == vc.current_catalog_id }) {
                    let boundaryIndex = behaviour.indexInBoundaryDataSet(forIndexInOriginalDataSet: selectedIndex)
                    let indexPath = IndexPath(item: boundaryIndex, section: 0)
                    self.collectionView.scrollToItem(at: indexPath, at: .left, animated: true)
                }
            }
        })
        
    }
    
    var field: [String: Any]?
    var index: Int = -1
    weak var vc: PointTwoLevelViewController?
    
    func initInfinityCatalog() {
        self.CATALOG_LIST = Array<PointTwoLevelInfiniteCatalog>()
        
        let data = self.field!["catalog_list"] as! Array<[String: Any]>
        if data.count > 0 {
            var catalog_all: PointTwoLevelInfiniteCatalog = PointTwoLevelInfiniteCatalog()
            catalog_all.field = [
                "id": 0,
                "name": setLocale(name: "ALL"),
                "image": ""
            ]
            self.CATALOG_LIST.append(catalog_all)
            
            for i in 0...data.count - 1 {
                var catalog: PointTwoLevelInfiniteCatalog = PointTwoLevelInfiniteCatalog()
                catalog.field = data[i]
                self.CATALOG_LIST.append(catalog)
            }
            
            self.collectionView.isHidden = false
        } else {
            var catalog_all: PointTwoLevelInfiniteCatalog = PointTwoLevelInfiniteCatalog()
            catalog_all.field = [
                "id": 0,
                "name": setLocale(name: "ALL"),
                "image": ""
            ]
            self.CATALOG_LIST.append(catalog_all)
            self.collectionView.isHidden = true
        }
    }
    
    func configuredCell(forItemAtIndexPath indexPath: IndexPath, originalIndex: Int, andData data: InfiniteScollingData, forInfiniteScrollingBehaviour behaviour: InfiniteScrollingBehaviour) -> UICollectionViewCell {
        
        let cell = self.collectionView.dequeueReusableCell(withReuseIdentifier: "catalog_item_cell", for: indexPath) as? PointTwoLevelInfinityCatalogItemCell
        
        cell?.refreshField(
            field: (data as! PointTwoLevelInfiniteCatalog).field!,
            itemIndex: originalIndex,
            catalogTableCell: self,
            vc: self.vc!
        )
        
        return cell!
    }
    
    func sizeForItem(atIndexPath indexPath: IndexPath, originalIndex: Int, andData data: InfiniteScollingData, inInfiniteScrollingBehaviour behaviour: InfiniteScrollingBehaviour) -> CGSize? {
        let fieldData = (data as! PointTwoLevelInfiniteCatalog).field!
        let name = fieldData["name"] as? String ?? ""
        let lb = UILabel()
        lb.text = name
        lb.font = UIFont.init(name: "Rubik-Regular", size: 14) ?? UIFont.systemFont(ofSize: 14)
        lb.sizeToFit()
        let width = lb.frame.size.width + 44
        return CGSize(width: width, height: 44)
    }
}

class PointTwoLevelCatalogNameCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: PointTwoLevelViewController) {
        
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.nameLabel.text = self.vc!.current_catalog_name
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: PointTwoLevelViewController?
}

class PointTwoLevelTwoCatalogCell: UITableViewCell {
    override func awakeFromNib() {
        super.awakeFromNib()
        
        self.backgroundColor = .clear
        self.contentView.backgroundColor = .clear
        self.selectionStyle = .none
        
        self.clipsToBounds = false
        self.contentView.clipsToBounds = false
        
        setupShadow(for: back_1)
        setupShadow(for: back_2)
    }
    
    private func setupShadow(for view: UIView?) {
        guard let view = view else { return }
        view.layer.shadowColor = UIColor(red: 0, green: 0, blue: 0, alpha: 15.0/255.0).cgColor
        view.layer.shadowOpacity = 1.0
        view.layer.shadowOffset = CGSize(width: 0, height: 8)
        view.layer.shadowRadius = 12.0
        view.layer.masksToBounds = false
        
        view.layer.borderWidth = 0.5
        view.layer.borderColor = UIColor(red: 235.0/255.0, green: 237.0/255.0, blue: 240.0/255.0, alpha: 1.0).cgColor
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        let desiredHeight: CGFloat = 72.0
        let verticalMargin: CGFloat = 10.0
        
        if let back1 = back_1 {
            var frame = back1.frame
            frame.origin.y = verticalMargin
            frame.size.height = desiredHeight
            back1.frame = frame
        }
        
        if let back2 = back_2 {
            var frame = back2.frame
            frame.origin.y = verticalMargin
            frame.size.height = desiredHeight
            back2.frame = frame
        }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        self.image_1.cancelLoadingImage()
        self.image_2.cancelLoadingImage()
    }
    
    @IBOutlet weak var back_1: RoundedUIView!
    @IBOutlet weak var image_1: DownloadableImageView!
    @IBOutlet weak var name_1: UILabel!
    @IBOutlet weak var button_1: MKButton!
    @IBAction func button_1_Click(_ sender: Any) {
        GloVar.shared.delay(button_1.rippleDuration) {
            DispatchQueue.main.async(execute: {
                if self.vc!.current_catalog_id == 0 {
                    self.vc!.current_catalog_id = self.field_1!["id"] as! Int
                    self.vc!.current_catalog_name = self.field_1!["name"] as! String
                    self.vc!.refreshPoint()
                } else {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointTwoLevelChildrenVC") as! PointTwoLevelChildrenViewController
                    vc.DELIVERY_PICKUP_METHOD = self.vc!.DELIVERY_PICKUP_METHOD
                    vc.current_point_id = self.vc!.point_id
                    vc.current_catalog_id = self.field_1!["id"] as? Int
                    vc.current_catalog_name = self.field_1!["name"] as! String
                    vc.offer_name = self.vc!.offer_name
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                }
            })
        }
    }
    func refreshField_1(field: [String: Any], index: Int, vc: PointTwoLevelViewController) {
        
        self.field_1 = field
        self.index_1 = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Картинка
            self.prepareForReuse()
            let frame = self.image_1.frame
            self.image_1.downloadToTableView(
                at: self,
                urlStr: self.field_1!["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: frame
            )
            self.image_1.layer.cornerRadius = 12
            self.image_1.layer.masksToBounds = true
            
            // Наименование
            self.name_1.text = self.field_1!["name"] as? String
            if self.vc!.current_catalog_id == 0 {
                self.name_1.font = UIFont(name: "Rubik-Regular", size: 14) ?? UIFont.systemFont(ofSize: 14)
            } else {
                self.name_1.font = UIFont(name: "Rubik-Regular", size: 12) ?? UIFont.systemFont(ofSize: 12)
            }
            
            self.back_2.isHidden = true
        })
    }
    var field_1: [String: Any]?
    var index_1: Int = -1
    
    @IBOutlet weak var back_2: RoundedUIView!
    @IBOutlet weak var image_2: DownloadableImageView!
    @IBOutlet weak var name_2: UILabel!
    @IBOutlet weak var button_2: MKButton!
    @IBAction func button_2_Click(_ sender: Any) {
        GloVar.shared.delay(button_2.rippleDuration) {
            DispatchQueue.main.async(execute: {
                if self.vc!.current_catalog_id == 0 {
                    self.vc!.current_catalog_id = self.field_2!["id"] as! Int
                    self.vc!.current_catalog_name = self.field_2!["name"] as! String
                    self.vc!.refreshPoint()
                } else {
                    let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointTwoLevelChildrenVC") as! PointTwoLevelChildrenViewController
                    vc.DELIVERY_PICKUP_METHOD = self.vc!.DELIVERY_PICKUP_METHOD
                    vc.current_point_id = self.vc!.point_id
                    vc.current_catalog_id = self.field_2!["id"] as? Int
                    vc.current_catalog_name = self.field_2!["name"] as! String
                    vc.offer_name = self.vc!.offer_name
                    self.vc!.present(
                        vc,
                        animated: true,
                        completion: {
                            ProgressHUD.dismiss()
                        }
                    )
                }
            })
        }
    }
    func refreshField_2(field: [String: Any], index: Int) {
        
        self.field_2 = field
        self.index_2 = index
        
        DispatchQueue.main.async(execute: {
            let frame = self.image_2.frame
            self.image_2.downloadToTableView(
                at: self,
                urlStr: self.field_2!["image"] as! String,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: frame
            )
            self.image_2.layer.cornerRadius = 12
            self.image_2.layer.masksToBounds = true
            
            // Наименование
            self.name_2.text = self.field_2!["name"] as? String
            if self.vc!.current_catalog_id == 0 {
                self.name_2.font = UIFont(name: "Rubik-Regular", size: 14) ?? UIFont.systemFont(ofSize: 14)
            } else {
                self.name_2.font = UIFont(name: "Rubik-Regular", size: 12) ?? UIFont.systemFont(ofSize: 12)
            }
            
            self.back_2.isHidden = false
        })
    }
    var field_2: [String: Any]?
    var index_2: Int = -1
    
    weak var vc: PointTwoLevelViewController?
}

class PointTwoLevelTwoOfferCell: UITableViewCell {
    override func prepareForReuse() {
        super.prepareForReuse()
        self.image_1.cancelLoadingImage()
        self.image_2.cancelLoadingImage()
    }
    
    @IBOutlet weak var back_1: RoundedUIView!
    @IBOutlet weak var image_1: DownloadableImageView!
    @IBOutlet weak var price_1: UILabel!
    @IBOutlet weak var name_1: UILabel!
    @IBOutlet weak var quantity_1: UILabel!
    @IBOutlet weak var offer_button_1: MKButton!
    @IBAction func offer_button_1_Click(_ sender: Any) {
        GloVar.shared.delay(self.offer_button_1.rippleDuration) {
            let order = Order()
            order.checkBasketDeliveryMethod(activity: self.vc!, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { [weak self] in
                guard let self = self else { return }
                DispatchQueue.main.async(execute: {
                    if self.field_1!["has_variants"] as! Bool {
                        if self.index_1 < self.vc!.LIST.count {
                            let indexPath = IndexPath(row: self.index_1, section: 0)
                            self.vc!.table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                        }
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointOfferInfoVC") as! PointOfferInfoViewController
                        vc.current_point = self.vc!.current_point
                        vc.current_offer = self.field_1
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    } else {
                        GloVar.shared.delay(self.offer_button_1.rippleDuration) {
                            self.vc!.openOfferBottomSheet(field: self.field_1!, index: self.index_1)
                        }
                    }
                })
            }
        }
    }
    @IBOutlet weak var button_1_Label: UILabel!
    @IBOutlet weak var button_1: MKButton!
    @IBAction func button_1_Click(_ sender: UIButton) {
        GloVar.shared.delay(self.button_1.rippleDuration) {
            if (
                self.vc!.current_point!["has_delivery"] as! Bool &&
                self.vc!.current_point!["zone_status"] as! String == "out"
            ) {
                self.vc!.showErrorAlert(error: setLocale(name: "DELIVERY_OUT"))
                return
            }
            
            if sender.tag == 999 {
                if self.field_1!["has_variants"] as! Bool {
                    if self.index_1 < self.vc!.LIST.count {
                        let indexPath = IndexPath(row: self.index_1, section: 0)
                        self.vc!.table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                    }
                    self.vc!.openBasketVC()
                } else {
                    GloVar.shared.delay(self.offer_button_1.rippleDuration) {
                        self.vc!.openOfferBottomSheet(field: self.field_1!, index: self.index_1)
                    }
                }
                return
            }
            
            let order = Order()
            order.checkBasketDeliveryMethod(activity: self.vc!, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { [weak self] in
                guard let self = self else { return }
                DispatchQueue.main.async(execute: {
                    if self.field_1!["has_variants"] as! Bool {
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointOfferInfoVC") as! PointOfferInfoViewController
                        vc.current_point = self.vc!.current_point
                        vc.current_offer = self.field_1
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                        
                    } else {
                        var fl = self.field_1!
                        fl.removeValue(forKey: "cell")
                        fl.removeValue(forKey: "height")
                        let order = Order()
                        if fl["variants_type"] as? String == "combo", fl["randomIdentityForCombo"] == nil {
                            let randomIdentityForCombo = Int.random(in: 1...9999999999)
                            fl["randomIdentityForCombo"] = randomIdentityForCombo
                        }
                        
                        let recommendations_type = self.field_1!["recommendations_type"] as? String ?? "add"
                        let needToReplace = (recommendations_type != "add")
                        

                        
                        if let recommendations = self.field_1!["recommendations"] as? [[String: Any]], recommendations.count > 0 {
                            let recVC = BottomSheetRecommendationsVC(recommendations)
                            recVC.addNewProduct = { [weak self] product in
                                guard let self = self else { return }
                                order.addItemToBasket(
                                    activity: self.vc!,
                                    point: self.vc!.current_point!,
                                    offer: product.toDictionary(), delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { _ in
                                        self.vc!.refreshBasketLine()
                                    }
                            }
                            
                            recVC.noThanks = { [weak self] in
                                guard let self = self else { return }
                                
                                if needToReplace {
                                    order.addItemToBasket(
                                        activity: self.vc!,
                                        point: self.vc!.current_point!,
                                        offer: fl, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD, completion: { button_text in
                                            self.button_1_Label.text = button_text
                                            
                                            
                                            
                                            if self.field_1!["variants_type"] as! String == "combo" {
                                                self.button_1_Minus.isHidden = true
                                                self.button_1_Plus.isHidden = true
                                                self.button_1_MinusImage.isHidden = true
                                                self.button_1_PlusImage.isHidden = true
                                                
                                                self.button_1.tag = 999
                                                
                                                self.vc!.refreshBasketLine()
                                                
                                                return
                                            }
                                            
                                            self.button_1.tag = 111
                                            if button_text == setLocale(name: "INTO_BASKET") {
                                                self.button_1_Minus.isHidden = true
                                                self.button_1_Plus.isHidden = true
                                                self.button_1_MinusImage.isHidden = true
                                                self.button_1_PlusImage.isHidden = true
                                            } else {
                                                self.button_1_Minus.isHidden = false
                                                self.button_1_Plus.isHidden = false
                                                self.button_1_MinusImage.isHidden = false
                                                self.button_1_PlusImage.isHidden = false
                                            }
                                            
                                            self.vc!.refreshBasketLine()
                                        })
                                    
                                }
                                
                            }
                            
                            if !needToReplace {
                                
                                order.addItemToBasket(
                                    activity: self.vc!,
                                    point: self.vc!.current_point!,
                                    offer: fl, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD, completion: { button_text in
                                        self.button_1_Label.text = button_text
                                        
                                        
                                        
                                        if self.field_1!["variants_type"] as! String == "combo" {
                                            self.button_1_Minus.isHidden = true
                                            self.button_1_Plus.isHidden = true
                                            self.button_1_MinusImage.isHidden = true
                                            self.button_1_PlusImage.isHidden = true
                                            
                                            self.button_1.tag = 999
                                            
                                            self.vc!.refreshBasketLine()
                                            
                                            return
                                        }
                                        
                                        self.button_1.tag = 111
                                        if button_text == setLocale(name: "INTO_BASKET") {
                                            self.button_1_Minus.isHidden = true
                                            self.button_1_Plus.isHidden = true
                                            self.button_1_MinusImage.isHidden = true
                                            self.button_1_PlusImage.isHidden = true
                                        } else {
                                            self.button_1_Minus.isHidden = false
                                            self.button_1_Plus.isHidden = false
                                            self.button_1_MinusImage.isHidden = false
                                            self.button_1_PlusImage.isHidden = false
                                        }
                                        
                                        self.vc!.refreshBasketLine()
                                    })
                            }
                            
                            self.vc!.presentPanModal(recVC)
                        } else {
                            
                            
                            order.addItemToBasket(
                                activity: self.vc!,
                                point: self.vc!.current_point!,
                                offer: fl, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD, completion: { button_text in
                                    self.button_1_Label.text = button_text
                                    
                                    
                                    
                                    if self.field_1!["variants_type"] as! String == "combo" {
                                        self.button_1_Minus.isHidden = true
                                        self.button_1_Plus.isHidden = true
                                        self.button_1_MinusImage.isHidden = true
                                        self.button_1_PlusImage.isHidden = true
                                        
                                        self.button_1.tag = 999
                                        
                                        self.vc!.refreshBasketLine()
                                        
                                        return
                                    }
                                    
                                    self.button_1.tag = 111
                                    if button_text == setLocale(name: "INTO_BASKET") {
                                        self.button_1_Minus.isHidden = true
                                        self.button_1_Plus.isHidden = true
                                        self.button_1_MinusImage.isHidden = true
                                        self.button_1_PlusImage.isHidden = true
                                    } else {
                                        self.button_1_Minus.isHidden = false
                                        self.button_1_Plus.isHidden = false
                                        self.button_1_MinusImage.isHidden = false
                                        self.button_1_PlusImage.isHidden = false
                                    }
                                    
                                    self.vc!.refreshBasketLine()
                                })
                        }
                    }
                })
            }
        }
    }
    @IBOutlet weak var button_1_MinusImage: UIImageView!
    @IBOutlet weak var button_1_Minus: MKButton!
    @IBAction func button_1_Minus_Click(_ sender: Any) {
        GloVar.shared.delay(self.button_1_Minus.rippleDuration) {
            DispatchQueue.main.async(execute: {
                var fl = self.field_1!
                fl.removeValue(forKey: "cell")
                fl.removeValue(forKey: "height")
                let order = Order()
                let button_text = order.removeItemFromBasket(
                    activity: self.vc!,
                    point: self.vc!.current_point!,
                    offer: fl
                )
                self.button_1_Label.text = button_text
                if button_text == setLocale(name: "INTO_BASKET") {
                    self.button_1_Minus.isHidden = true
                    self.button_1_Plus.isHidden = true
                    self.button_1_MinusImage.isHidden = true
                    self.button_1_PlusImage.isHidden = true
                }
                
                self.vc!.refreshBasketLine()
            })
        }
    }
    @IBOutlet weak var button_1_PlusImage: UIImageView!
    @IBOutlet weak var button_1_Plus: MKButton!
    @IBAction func button_1_Plus_Click(_ sender: Any) {
        GloVar.shared.delay(self.button_1_Plus.rippleDuration) {
            DispatchQueue.main.async(execute: {
                var fl = self.field_1!
                fl.removeValue(forKey: "cell")
                fl.removeValue(forKey: "height")
                let order = Order()
                if fl["variants_type"] as? String == "combo", fl["randomIdentityForCombo"] == nil {
                    let randomIdentityForCombo = Int.random(in: 1...9999999999)
                    fl["randomIdentityForCombo"] = randomIdentityForCombo
                }
                
                order.addItemToBasket(
                    activity: self.vc!,
                    point: self.vc!.current_point!,
                    offer: fl, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD, completion: { button_text in
                        self.button_1_Label.text = button_text
                        
                        self.vc!.refreshBasketLine()
                    })
                
            })
        }
    }
    func refreshField_1(field: [String: Any], index: Int, vc: PointTwoLevelViewController) {
        
        self.field_1 = field
        self.index_1 = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            // Картинка
            self.prepareForReuse()
            let frame = CGRect(
                x: self.image_1.frame.minX,
                y: self.image_1.frame.minY,
                width: self.back_1.frame.width,
                height: self.back_1.frame.width
            )
            let imageUrl = (self.field_1!["image_small"] as? String) ?? (self.field_1!["image"] as? String) ?? ""
            self.image_1.downloadToTableView(
                at: self,
                urlStr: imageUrl,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: frame
            )
            self.image_1.layer.cornerRadius = 12
            self.image_1.layer.masksToBounds = true
            
            // Цена
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            self.price_1.text = String(format: "%g", self.field_1!["price"] as! Double) + symbol
            // Наименование
            self.name_1.text = self.field_1!["name"] as? String
            // Вес/Объем
            if self.field_1!["show_quantity"] as! Bool {
                if self.field_1!["unit"] is NSNull {
                    self.quantity_1.text = ""
                } else {
                    let unit = self.field_1!["unit"] as! String
                    self.quantity_1.text = String(format: "%g", self.field_1!["quantity"] as! Double) + " " + unit
                }
            } else {
                self.quantity_1.text = ""
            }
            
            
            // Кнопка
            if self.field_1!["has_variants"] as! Bool {
                self.button_1_Label.text = setLocale(name: "DETAILS")
                self.button_1_Minus.isHidden = true
                self.button_1_Plus.isHidden = true
                self.button_1_MinusImage.isHidden = true
                self.button_1_PlusImage.isHidden = true
            } else {
                let order = Order()
                
                var count = order.checkOfferInPoint(point_id: self.vc!.point_id, offer_id: self.field_1!["id"] as! Int)
                if self.field_1!["variants_type"] as! String == "combo" {
                    
                    count = order.checkOfferInPoint(point_id: self.vc!.point_id, offer_id: self.field_1!["id"] as! Int)
                }
                
                let price = String(format: "%g", self.field_1!["price"] as! Double)
                let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
                var txt = String(count) + " | " + price + " " + symbol
                
                if count > 0 {
                    if self.field_1!["variants_type"] as! String == "combo" {
                        txt = String(count) + " | " + setLocale(name: "INTO_BASKET")
                        self.button_1_Label.text = txt
                        self.button_1.tag = 999
                        self.button_1_Minus.isHidden = true
                        self.button_1_Plus.isHidden = true
                        self.button_1_MinusImage.isHidden = true
                        self.button_1_PlusImage.isHidden = true
                    } else {
                        self.button_1_Label.text = txt
                        self.button_1.tag = 111
                        self.button_1_Minus.isHidden = false
                        self.button_1_Plus.isHidden = false
                        self.button_1_MinusImage.isHidden = false
                        self.button_1_PlusImage.isHidden = false
                    }
                } else {
                    self.button_1.tag = 111
                    self.button_1_Label.text = setLocale(name: "INTO_BASKET")
                    self.button_1_Minus.isHidden = true
                    self.button_1_Plus.isHidden = true
                    self.button_1_MinusImage.isHidden = true
                    self.button_1_PlusImage.isHidden = true
                }
            }
            
            self.back_2.isHidden = true
        })
    }
    var field_1: [String: Any]?
    var index_1: Int = -1
    
    @IBOutlet weak var back_2: RoundedUIView!
    @IBOutlet weak var image_2: DownloadableImageView!
    @IBOutlet weak var price_2: UILabel!
    @IBOutlet weak var name_2: UILabel!
    @IBOutlet weak var quantity_2: UILabel!
    @IBOutlet weak var offer_button_2: MKButton!
    @IBAction func offer_button_2_Click(_ sender: Any) {
        GloVar.shared.delay(self.button_2.rippleDuration) {
            let order = Order()
            order.checkBasketDeliveryMethod(activity: self.vc!, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { [weak self] in
                guard let self = self else { return }
                DispatchQueue.main.async(execute: {
                    if self.field_2!["has_variants"] as! Bool {
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointOfferInfoVC") as! PointOfferInfoViewController
                        vc.current_point = self.vc!.current_point
                        vc.current_offer = self.field_2
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    } else {
                        if self.index_2 < self.vc!.LIST.count {
                            let indexPath = IndexPath(row: self.index_2, section: 0)
                            self.vc!.table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                        }
                        GloVar.shared.delay(self.button_2.rippleDuration) {
                            self.vc!.openOfferBottomSheet(field: self.field_2!, index: self.index_2)
                        }
                    }
                })
            }
        }
    }
    @IBOutlet weak var button_2_Label: UILabel!
    @IBOutlet weak var button_2: MKButton!
    @IBAction func button_2_Click(_ sender: UIButton) {
        GloVar.shared.delay(self.button_2.rippleDuration) {
            if (
                self.vc!.current_point!["has_delivery"] as! Bool &&
                self.vc!.current_point!["zone_status"] as! String == "out"
            ) {
                self.vc!.showErrorAlert(error: setLocale(name: "DELIVERY_OUT"))
                return
            }
            
            if sender.tag == 999 {
                if self.field_2!["has_variants"] as! Bool {
                    if self.index_2 < self.vc!.LIST.count {
                        let indexPath = IndexPath(row: self.index_2, section: 0)
                        self.vc!.table_view.scrollToRow(at: indexPath, at: .top, animated: true)
                    }
                    self.vc!.openBasketVC()
                } else {
                    GloVar.shared.delay(self.offer_button_2.rippleDuration) {
                        self.vc!.openOfferBottomSheet(field: self.field_2!, index: self.index_2)
                    }
                }
                return
            }
            
            let order = Order()
            order.checkBasketDeliveryMethod(activity: self.vc!, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { [weak self] in
                guard let self = self else { return }
                DispatchQueue.main.async(execute: {
                    if self.field_2!["has_variants"] as! Bool {
                        let vc = self.vc!.storyboard?.instantiateViewController(withIdentifier: "PointOfferInfoVC") as! PointOfferInfoViewController
                        vc.current_point = self.vc!.current_point
                        vc.current_offer = self.field_2
                        self.vc!.present(
                            vc,
                            animated: true,
                            completion: {
                                ProgressHUD.dismiss()
                            }
                        )
                    } else {
                        var fl = self.field_2!
                        fl.removeValue(forKey: "cell")
                        fl.removeValue(forKey: "height")
                        let order = Order()
                        if fl["variants_type"] as? String == "combo", fl["randomIdentityForCombo"] == nil {
                            let randomIdentityForCombo = Int.random(in: 1...9999999999)
                            fl["randomIdentityForCombo"] = randomIdentityForCombo
                        }
                        let recommendations_type = self.field_2!["recommendations_type"] as? String ?? "add"
                        let needToReplace = (recommendations_type != "add")
                        
                        if let recommendations = self.field_2!["recommendations"] as? [[String: Any]], recommendations.count > 0 {
                            let recVC = BottomSheetRecommendationsVC(recommendations)
                            recVC.addNewProduct = { [weak self] product in
                                guard let self = self else { return }
                                
                                order.addItemToBasket(
                                    activity: self.vc!,
                                    point: self.vc!.current_point!,
                                    offer: product.toDictionary(), delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { _ in
                                        self.vc!.refreshBasketLine()
                                    }
                            }
                            
                            recVC.noThanks = { [weak self] in
                                guard let self = self else { return }
                                if needToReplace {
                                    order.addItemToBasket(
                                        activity: self.vc!,
                                        point: self.vc!.current_point!,
                                        offer: fl, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD, completion: { button_text in
                                            self.button_2_Label.text = button_text
                                            
                                            if self.field_2!["variants_type"] as! String == "combo" {
                                                self.button_2_Minus.isHidden = true
                                                self.button_2_Plus.isHidden = true
                                                self.button_2_MinusImage.isHidden = true
                                                self.button_2_PlusImage.isHidden = true
                                                
                                                self.button_2.tag = 999
                                                
                                                self.vc!.refreshBasketLine()
                                                
                                                return
                                            }
                                            
                                            self.button_2.tag = 111
                                            if button_text == setLocale(name: "INTO_BASKET") {
                                                self.button_2_Minus.isHidden = true
                                                self.button_2_Plus.isHidden = true
                                                self.button_2_MinusImage.isHidden = true
                                                self.button_2_PlusImage.isHidden = true
                                            } else {
                                                self.button_2_Minus.isHidden = false
                                                self.button_2_Plus.isHidden = false
                                                self.button_2_MinusImage.isHidden = false
                                                self.button_2_PlusImage.isHidden = false
                                            }
                                            
                                            self.vc!.refreshBasketLine()
                                        })
                                    
                                }
                            }

                            if !needToReplace {
                                
                                order.addItemToBasket(
                                    activity: self.vc!,
                                    point: self.vc!.current_point!,
                                    offer: fl, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD, completion: { button_text in
                                        self.button_2_Label.text = button_text
                                        
                                        if self.field_2!["variants_type"] as! String == "combo" {
                                            self.button_2_Minus.isHidden = true
                                            self.button_2_Plus.isHidden = true
                                            self.button_2_MinusImage.isHidden = true
                                            self.button_2_PlusImage.isHidden = true
                                            
                                            self.button_2.tag = 999
                                            
                                            self.vc!.refreshBasketLine()
                                            
                                            return
                                        }
                                        
                                        self.button_2.tag = 111
                                        if button_text == setLocale(name: "INTO_BASKET") {
                                            self.button_2_Minus.isHidden = true
                                            self.button_2_Plus.isHidden = true
                                            self.button_2_MinusImage.isHidden = true
                                            self.button_2_PlusImage.isHidden = true
                                        } else {
                                            self.button_2_Minus.isHidden = false
                                            self.button_2_Plus.isHidden = false
                                            self.button_2_MinusImage.isHidden = false
                                            self.button_2_PlusImage.isHidden = false
                                        }
                                        
                                        self.vc!.refreshBasketLine()
                                    })
                                
                            }
                            
                            self.vc!.presentPanModal(recVC)
                        } else {
                            
                            order.addItemToBasket(
                                activity: self.vc!,
                                point: self.vc!.current_point!,
                                offer: fl, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD, completion: { button_text in
                                    self.button_2_Label.text = button_text
                                    
                                    if self.field_2!["variants_type"] as! String == "combo" {
                                        self.button_2_Minus.isHidden = true
                                        self.button_2_Plus.isHidden = true
                                        self.button_2_MinusImage.isHidden = true
                                        self.button_2_PlusImage.isHidden = true
                                        
                                        self.button_2.tag = 999
                                        
                                        self.vc!.refreshBasketLine()
                                        
                                        return
                                    }
                                    
                                    self.button_2.tag = 111
                                    if button_text == setLocale(name: "INTO_BASKET") {
                                        self.button_2_Minus.isHidden = true
                                        self.button_2_Plus.isHidden = true
                                        self.button_2_MinusImage.isHidden = true
                                        self.button_2_PlusImage.isHidden = true
                                    } else {
                                        self.button_2_Minus.isHidden = false
                                        self.button_2_Plus.isHidden = false
                                        self.button_2_MinusImage.isHidden = false
                                        self.button_2_PlusImage.isHidden = false
                                    }
                                    
                                    self.vc!.refreshBasketLine()
                                })
                        }
                    }
                })
            }
        }
    }
    @IBOutlet weak var button_2_MinusImage: UIImageView!
    @IBOutlet weak var button_2_Minus: MKButton!
    @IBAction func button_2_Minus_Click(_ sender: Any) {
        GloVar.shared.delay(self.button_2_Minus.rippleDuration) {
            DispatchQueue.main.async(execute: {
                var fl = self.field_2!
                fl.removeValue(forKey: "cell")
                fl.removeValue(forKey: "height")
                let order = Order()
                let button_text = order.removeItemFromBasket(
                    activity: self.vc!,
                    point: self.vc!.current_point!,
                    offer: fl
                )
                self.button_2_Label.text = button_text
                if button_text == setLocale(name: "INTO_BASKET") {
                    self.button_2_Minus.isHidden = true
                    self.button_2_Plus.isHidden = true
                    self.button_2_MinusImage.isHidden = true
                    self.button_2_PlusImage.isHidden = true
                }
                
                self.vc!.refreshBasketLine()
            })
        }
    }
    @IBOutlet weak var button_2_PlusImage: UIImageView!
    @IBOutlet weak var button_2_Plus: MKButton!
    @IBAction func button_2_Plus_Click(_ sender: Any) {
        GloVar.shared.delay(self.button_2_Plus.rippleDuration) {
            DispatchQueue.main.async(execute: {
                var fl = self.field_2!
                fl.removeValue(forKey: "cell")
                fl.removeValue(forKey: "height")
                let order = Order()
                if fl["variants_type"] as? String == "combo", fl["randomIdentityForCombo"] == nil {
                    let randomIdentityForCombo = Int.random(in: 1...9999999999)
                    fl["randomIdentityForCombo"] = randomIdentityForCombo
                }
                
                order.addItemToBasket(
                    activity: self.vc!,
                    point: self.vc!.current_point!,
                    offer: fl, delivery_pickup_method: self.vc!.DELIVERY_PICKUP_METHOD) { button_text in
                        self.button_2_Label.text = button_text
                        self.vc!.refreshBasketLine()
                    }
                
            })
        }
    }
    func refreshField_2(field: [String: Any], index: Int) {
        
        self.field_2 = field
        self.index_2 = index
        
        DispatchQueue.main.async(execute: {
            let frame = CGRect(
                x: self.image_2.frame.minX,
                y: self.image_2.frame.minY,
                width: self.back_2.frame.width,
                height: self.back_2.frame.width
            )
            let imageUrl = (self.field_2!["image_small"] as? String) ?? (self.field_2!["image"] as? String) ?? ""
            self.image_2.downloadToTableView(
                at: self,
                urlStr: imageUrl,
                contentMode: .scaleAspectFill,
                no_photo: "no_photo_offer.png",
                image_frame: frame
            )
            self.image_2.layer.cornerRadius = 12
            self.image_2.layer.masksToBounds = true
            
            // Цена
            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
            self.price_2.text = String(format: "%g", self.field_2!["price"] as! Double) + " " + symbol
            // Наименование
            self.name_2.text = self.field_2!["name"] as? String
            // Вес/Объем
            if self.field_2!["show_quantity"] as! Bool {
                if self.field_2!["unit"] is NSNull {
                    self.quantity_2.text = ""
                } else {
                    let unit = self.field_2!["unit"] as! String
                    self.quantity_2.text = String(format: "%g", self.field_2!["quantity"] as! Double) + " " + unit
                }
            } else {
                self.quantity_2.text = ""
            }
            
            // Кнопка
            if self.field_2!["has_variants"] as! Bool {
                self.button_2_Label.text = setLocale(name: "DETAILS")
                self.button_2_Minus.isHidden = true
                self.button_2_Plus.isHidden = true
                self.button_2_MinusImage.isHidden = true
                self.button_2_PlusImage.isHidden = true
            } else {
                let order = Order()
                var count = order.checkOfferInPoint(point_id: self.vc!.point_id, offer_id: self.field_2!["id"] as! Int)
                if self.field_2!["variants_type"] as! String == "combo" {
                    
                    count = order.checkOfferInPoint(point_id: self.vc!.point_id, offer_id: self.field_2!["id"] as! Int)
                }
                let price = String(format: "%g", self.field_2!["price"] as! Double)
                let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
                var txt = String(count) + " | " + price + " " + symbol
                
                if count > 0 {
                    if self.field_2!["variants_type"] as! String == "combo" {
                        txt = String(count) + " | " + setLocale(name: "INTO_BASKET")
                        self.button_2_Label.text = txt
                        self.button_2.tag = 999
                        self.button_2_Minus.isHidden = true
                        self.button_2_Plus.isHidden = true
                        self.button_2_MinusImage.isHidden = true
                        self.button_2_PlusImage.isHidden = true
                    } else {
                        self.button_2_Label.text = txt
                        self.button_2.tag = 111
                        self.button_2_Minus.isHidden = false
                        self.button_2_Plus.isHidden = false
                        self.button_2_MinusImage.isHidden = false
                        self.button_2_PlusImage.isHidden = false
                        
                    }
                    
                } else {
                    self.button_2.tag = 111
                    self.button_2_Label.text = setLocale(name: "INTO_BASKET")
                    self.button_2_Minus.isHidden = true
                    self.button_2_Plus.isHidden = true
                    self.button_2_MinusImage.isHidden = true
                    self.button_2_PlusImage.isHidden = true
                }
            }
            
            self.back_2.isHidden = false
        })
    }
    var field_2: [String: Any]?
    var index_2: Int = -1
    
    weak var vc: PointTwoLevelViewController?
}


class PointTwoLevelViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "PointTwoLevelVC"
    
    var IS_SHOWN = false
    
    @IBOutlet weak var headerlabel: UILabel!
    
    var current_default_delivery_address = [String: Any]()
    var current_catalog_id = 0
    var current_catalog_name = setLocale(name: "SECTIONS")
    
    var point_id: Int!
    var current_point: [String: Any]?
    var property_ids = [Int]()
    
    var offer_total_count = 0
    var offer_page_count = 0
    var offer_page_current = 1
    var offer_page_size = OFFER_LIST_CNT
    
    var offer_name = ""
    var sort = ""
    
    var can_refresh = true
    /// Флаг: нужно прокрутить каталог к выбранной категории при следующем reloadData
    /// Сбрасывается после первого срабатывания, чтобы анимация не дублировалась
    var needsCatalogScroll = false
    
    var point_in_basket = false
    
    var DELIVERY_PICKUP_VIEW: String = "delivery"
    var DELIVERY_PICKUP_METHOD: String = "delivery"
    
    // Сегментный контейнер над поиском
    var segmentContainerView: UIView?
    var segmentCell: PointDeliveryPickupSegmentCell?
    
    // ******************************************
    // СОБЫТИЯ ФОРМЫ (НАЧАЛО)
    // ******************************************
    override func viewDidLoad() {
        super.viewDidLoad()
        
        GloVar.shared.CUR_ACTIVITY = ACTIVITY_NAME
        
        // Скрываем клавиатуру при нажатии на любое место
        self.hideKeyboardWhenTappedAround()
        
        // BROADCAST
        DispatchQueue.main.async(execute: {
            // Устанавливаем надписи элементов
            self.setCurrentText()
            
            // Hide the old share button
            self.shareLinkFloatView?.isHidden = true
            self.shareLinkFloatButton?.isHidden = true
        })
        
        // Обновление списка
        if #available(iOS 10.0, *) {
            self.table_view.refreshControl = self.refresh_control
        } else {
            self.table_view.addSubview(self.refresh_control)
        }
        self.refresh_control.tintColor = COLOR_APP_PURPLE
        self.refresh_control.addTarget(self, action: #selector(refreshTable), for: .valueChanged)
        self.table_view.register(PointSortCell.self, forCellReuseIdentifier: "sort_cell")
        self.table_view.register(PointDeliveryPickupSegmentCell.self, forCellReuseIdentifier: "delivery_pickup_segment_cell")
        // Поиск по наименованию
        DispatchQueue.main.async(execute: {
            setKeyboard(field: self.textField, keyboard: .default, capitalize: false)
            
            self.textField.text = self.offer_name
            self.textField.attributedPlaceholder = NSAttributedString(string: setLocale(name: "WHAT_YOU_LOOKING_FOR"), attributes: [NSAttributedString.Key.foregroundColor: UIColor.appColorTextDark.withAlphaComponent(0.6)])
            
            let paddingLeftView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 8, height: 48))
            let paddingRightView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 112, height: 48))
            paddingRightView.isUserInteractionEnabled = false // Allow touches to pass through
            self.textField.rightView = paddingRightView
            self.textField.rightViewMode = .always
            self.textField.leftView = paddingLeftView
            self.textField.leftViewMode = .always
            
            self.textField.borderStyle = .none
            self.textField.backgroundColor = .clear // Transparent text field
            
            // Add custom gray background inside the text field, stopping 48pt short to leave room for the share button
            let customBgView = UIView()
            customBgView.backgroundColor = UIColor(red: 245/255, green: 245/255, blue: 245/255, alpha: 1)
            customBgView.layer.cornerRadius = 12
            customBgView.layer.masksToBounds = true
            customBgView.isUserInteractionEnabled = false
            self.textField.insertSubview(customBgView, at: 0)
            customBgView.snp.makeConstraints { make in
                make.leading.top.bottom.equalToSuperview()
                make.trailing.equalToSuperview().inset(40) // leaving 48pt of transparency
            }
            
            self.searchTextFieldButton?.isHidden = true
            self.clearTextFieldButton?.isHidden = true
            
            let shareButton = UIButton(type: .custom)
            if #available(iOS 13.0, *) {
                shareButton.setImage(UIImage(named: "share_icon_black")?.withTintColor(.appColorTextDark), for: .normal)
            } else {
                shareButton.setImage(UIImage(named: "share_icon_black"), for: .normal)
            }
            shareButton.addTarget(self, action: #selector(self.shareLinkFloatButton_Click(_:)), for: .touchUpInside)
            self.textField.addSubview(shareButton)
            
            let searchButton = UIButton(type: .custom)
            if #available(iOS 13.0, *) {
                searchButton.setImage(UIImage(named: "search_view_icon")?.withTintColor(.appColorTextDark), for: .normal)
            } else {
                searchButton.setImage(UIImage(named: "search_view_icon"), for: .normal)
            }
            if #available(iOS 15.0, *) {
                searchButton.configuration?.contentInsets = .init(top: 8, leading: 8, bottom: 8, trailing: 8)
            } else {
                searchButton.contentEdgeInsets = .init(top: 8, left: 8, bottom: 8, right: 8)
            }
            searchButton.addTarget(self, action: #selector(self.searchTextFieldButton_Click(_:)), for: .touchUpInside)
            self.textField.addSubview(searchButton)
            
            let clearButton = UIButton(type: .custom)
            if #available(iOS 13.0, *) {
                clearButton.setImage(UIImage(named: "icon_close_black")?.withTintColor(.appColorTextDark), for: .normal)
            } else {
                clearButton.setImage(UIImage(named: "icon_close_black"), for: .normal)
            }
            if #available(iOS 15.0, *) {
                clearButton.configuration?.contentInsets = .init(top: 8, leading: 8, bottom: 8, trailing: 8)
            } else {
                clearButton.contentEdgeInsets = .init(top: 8, left: 8, bottom: 8, right: 8)
            }
            clearButton.addTarget(self, action: #selector(self.clearTextFieldButton_Click(_:)), for: .touchUpInside)
            self.textField.addSubview(clearButton)
            
            shareButton.snp.makeConstraints {
                $0.centerY.equalToSuperview()
                $0.trailing.equalToSuperview()
                $0.size.equalTo(24)
            }
            
            searchButton.snp.makeConstraints {
                $0.centerY.equalToSuperview()
                $0.trailing.equalTo(shareButton.snp.leading).offset(-20) // gap between share and search
                $0.size.equalTo(24)
            }
            
            clearButton.snp.makeConstraints {
                $0.centerY.equalToSuperview()
                $0.trailing.equalTo(searchButton.snp.leading).offset(-8)
                $0.size.equalTo(24)
            }
            
            // Сегмент выше поиска (программно)
            guard let searchSuperView = self.textField.superview, let mainView = searchSuperView.superview else { return }
            
            let container = UIView()
            container.backgroundColor = .clear
            container.isHidden = true
            container.snp.makeConstraints { make in
                make.height.equalTo(56)
            }
            
            let searchWrapper = UIView()
            searchWrapper.backgroundColor = searchSuperView.backgroundColor
            searchSuperView.backgroundColor = .clear
            searchWrapper.snp.makeConstraints { make in
                make.height.equalTo(50)
            }
            
            self.textField.removeFromSuperview()
            searchWrapper.addSubview(self.textField)
            self.textField.snp.makeConstraints { make in
                make.edges.equalToSuperview().inset(UIEdgeInsets(top: 6, left: 20, bottom: 6, right: 20))
            }
            
            let stackView = UIStackView(arrangedSubviews: [container, searchWrapper])
            stackView.axis = .vertical
            stackView.spacing = 0
            
            mainView.addSubview(stackView)
            stackView.snp.makeConstraints { make in
                make.leading.trailing.equalTo(mainView)
                make.top.equalTo(searchSuperView.snp.top)
            }
            
            let seg = PointDeliveryPickupSegmentCell(style: .default, reuseIdentifier: nil)
            seg.onMethodChanged = { [weak self] method in
                guard let self = self else { return }
                let order = Order()
                let basket_list = order.getBasketOrderList()
                if basket_list.count > 0 {
                    let basket_delivery_pickup_method = (basket_list[0]["method"] as? String) ?? "delivery"
                    if basket_delivery_pickup_method != method {
                        if order.isBasketCompatible(with: method) {
                            var mutable_basket = basket_list
                            for i in 0...mutable_basket.count - 1 {
                                mutable_basket[i]["method"] = method
                            }
                            order.saveBasketOrderList(basket_list: mutable_basket)
                            self.refreshBasketLine()
                            self.refreshOffreListFromBasket()
                            self.DELIVERY_PICKUP_METHOD = method
                            self.refreshAll()
                            return
                        }
                        
                        let alert = UIAlertController(
                            title: setLocale(name: "WARNING"),
                            message: setLocale(name: "ALERT_HAVE_NOT_COMPLETE_ORDER"),
                            preferredStyle: .alert
                        )
                        let clearBasketAction = UIAlertAction(
                            title: setLocale(name: "CLEAR_BASKET"),
                            style: .default,
                            handler: { [weak self] _ in
                                guard let self = self else { return }
                                order.clearBasket()
                                self.refreshBasketLine()
                                self.refreshOffreListFromBasket()
                                self.DELIVERY_PICKUP_METHOD = method
                                self.refreshAll()
                            }
                        )
                        let okAction = UIAlertAction(
                            title: "OK",
                            style: .default,
                            handler: { [weak self] _ in
                                guard let self = self else { return }
                                let order = Order()
                                var basket_list = order.getBasketOrderList()
                                if basket_list.count > 0 {
                                    for i in 0...basket_list.count - 1 {
                                        basket_list[i]["method"] = method
                                    }
                                    order.saveBasketOrderList(basket_list: basket_list)
                                }
                                self.refreshBasketLine()
                                self.refreshOffreListFromBasket()
                                self.DELIVERY_PICKUP_METHOD = method
                                self.refreshAll()
                            }
                        )
                        alert.addAction(clearBasketAction)
                        alert.addAction(okAction)
                        self.present(alert, animated: true, completion: nil)
                        
                        seg.configure(selectedMethod: basket_delivery_pickup_method)
                        return
                    }
                }
                self.DELIVERY_PICKUP_METHOD = method
                self.refreshAll()
            }
            container.addSubview(seg.contentView)
            seg.contentView.snp.makeConstraints { make in
                make.edges.equalToSuperview()
            }
            self.segmentContainerView = container
            self.segmentCell = seg
        })
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        
        super.viewDidAppear(animated)
        
        if GloVar.shared.go_to_main_from_basket {
            self.performSegueToReturnBack()
            return
        }
        
        IS_SHOWN = true
        GloVar.shared.FOREGROUND_VC = self
        
        self.refreshBasketLine()
        
        if self.point_in_basket && self.LIST.count > 0 {
            self.refreshOffreListFromBasket()
        } else {
            self.refresh_control.beginRefreshing()
            self.refreshPoint()
        }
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
    
    @objc private func refreshTable(_ sender: Any) {
        if self.can_refresh == false {
            return
        }
        
        self.refresh_control.beginRefreshing()
        self.refreshPoint()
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
        if self.current_catalog_id == 0 {
            self.performSegueToReturnBack()
        } else {
            self.current_catalog_id = 0
            self.refreshPoint()
        }
    }
    
    @IBOutlet weak var tableViewBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var basketLineView: UIView!
    @IBOutlet weak var basketLineLabel: UILabel!
    @IBOutlet weak var basketLineTextLabel: UILabel!
    func refreshBasketLine() {
        DispatchQueue.main.async(execute: {
            self.basketLineLabel.text = setLocale(name: "BASKET")
            let order = Order()
            self.point_in_basket = order.pointInBasket(point_id: self.point_id)
            if self.point_in_basket {
                if self.current_point == nil {
                    return
                }
                self.basketLineView.isHidden = false
                self.tableViewBottomConstraint.constant = 90
                self.basketLineTextLabel.text = order.getBasketLineText(point_id: self.point_id)
            } else {
                self.basketLineView.isHidden = true
                self.tableViewBottomConstraint.constant = 0
                self.basketLineTextLabel.text = ""
            }
        })
    }
    @IBOutlet weak var basketLineButton: MKButton!
    @IBAction func basketLineButton_Click(_ sender: Any) {
        GloVar.shared.delay(basketLineButton.rippleDuration) {
            self.openBasketVC()
        }
    }
    
    @IBOutlet weak var shareLinkFloatView: UIView!
    @IBOutlet weak var shareLinkFloatButton: MKButton!
    @IBAction func sharLinkFloatButton_Click(_ sender: Any) {
        GloVar.shared.delay(shareLinkFloatButton.rippleDuration) {
            if let currentPoint = self.current_point, let shareLink = currentPoint["share_link"] as? String {
                let items = [shareLink]
                let activity = UIActivityViewController(activityItems: items, applicationActivities: nil)
                self.present(activity, animated: true, completion: nil)
            }
        }
    }
    
    @IBOutlet weak var showPointInfoButton: MKButton!
    @IBAction func showPointInfoButton_Click(_ sender: Any) {
        GloVar.shared.delay(backButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                if self.current_point == nil {
                    return
                }
                
                GloVar.shared.current_bottom_sheet_height = 420
                
                let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "BottomSheetPointInfoVC") as! BottomSheetPointInfoViewController
                smallVC.parentVC = self
                smallVC.current_point = self.current_point
                smallVC.transitioningDelegate = self
                smallVC.modalPresentationStyle = .custom
                self.present(smallVC, animated: true, completion: nil)
            })
        }
    }
    
    func openOfferBottomSheet(field: [String: Any], index: Int) {
        let order = Order()
        order.checkBasketDeliveryMethod(activity: self, delivery_pickup_method: self.DELIVERY_PICKUP_METHOD) { [weak self] in
            guard let self = self else { return }
            DispatchQueue.main.async(execute: {
                if self.current_point == nil {
                    return
                }
                
                GloVar.shared.current_bottom_sheet_height = self.view.frame.height - 70
                
                let smallVC = self.storyboard?.instantiateViewController(withIdentifier: "BottomSheetOfferInfoVC") as! BottomSheetOfferInfoViewController
                smallVC.parentVC = self
                smallVC.DELIVERY_PICKUP_METHOD = self.DELIVERY_PICKUP_METHOD
                smallVC.current_point = self.current_point
                smallVC.current_offer = field
                smallVC.sender_offer_index = index
                smallVC.transitioningDelegate = self
                smallVC.modalPresentationStyle = .fullScreen
                self.present(smallVC, animated: true, completion: nil)
            })
        }
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        
        //if segue.destination is BottomSheetCountryListViewController {
        segue.destination.transitioningDelegate = self
        segue.destination.modalPresentationStyle = .custom
        //}
    }
    
    // ***********************
    // Поиск по наименованию
    // ***********************
    @IBOutlet weak var textField: UITextField!
    @IBAction func textField_Change(_ sender: Any) {
        self.offer_name = self.textField.text!
    }
    @IBAction func tfdidEndediting(_ sender: Any) {
//        if !(textField.text?.isEmpty ?? true) {
//            DispatchQueue.main.async(execute: {
//                self.refreshPoint()
//            })
//        }
    }
    @IBOutlet weak var clearTextFieldButton: MKButton!
    @IBAction func clearTextFieldButton_Click(_ sender: Any) {
        GloVar.shared.delay(clearTextFieldButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.textField.text = ""
                self.offer_name = ""
                self.refreshPoint()
            })
        }
    }
    @IBOutlet weak var searchTextFieldButton: MKButton!
    @IBAction func searchTextFieldButton_Click(_ sender: Any) {
        GloVar.shared.delay(searchTextFieldButton.rippleDuration) {
            DispatchQueue.main.async(execute: {
                self.refreshPoint()
            })
        }
    }
    
    @IBAction func shareLinkFloatButton_Click(_ sender: Any) {
        if let currentPoint = self.current_point, let shareLink = currentPoint["share_link"] as? String {
            let items = [shareLink]
            let activity = UIActivityViewController(activityItems: items, applicationActivities: nil)
            self.present(activity, animated: true, completion: nil)
        }
    }
    // ******************************************
    // КНОПКИ (КОНЕЦ)
    // ******************************************
    
    // ******************************************
    // СПИСОК (НАЧАЛО)
    // ******************************************
    func setCurrentText() {
        
    }
    
    /// Быстрая загрузка: обновляет только товары (без перезагрузки заведения/баннеров/каталога)
    func refreshOffersOnly() {
        self.can_refresh = false
        self.needsCatalogScroll = true  // разрешаем один скролл к выбранной категории
        
        // Удаляем из LIST только строки с товарами и подкаталогами
        let removableCellTypes: Set<String> = ["two_offer_cell", "one_offer_cell", "catalog_two_cell"]
        self.LIST.removeAll { item in
            let cellType = item["cell"] as? String ?? ""
            return removableCellTypes.contains(cellType)
        }
        self.OFFER_LIST = Array<[String: Any]>()
        self.SUB_CATALOG_LIST = Array<[String: Any]>()
        self.offer_total_count = 0
        self.offer_page_count = 0
        self.offer_page_current = 1
        self.offer_page_size = OFFER_LIST_CNT
        
        // Обновляем название каталога в существующей ячейке
        if let nameIdx = self.LIST.firstIndex(where: { ($0["cell"] as? String) == "catalog_name_cell" }) {
            var updatedRow = self.LIST[nameIdx]
            updatedRow["_updated"] = Date().timeIntervalSince1970
            self.LIST[nameIdx] = updatedRow
        }
        
        self.table_view.reloadData()
        if !self.LIST.isEmpty {
            self.table_view.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: true)
        }
        
        // Загружаем только товары
        self.refreshOfferList(clear: true)
    }
    
    /// Быстрая загрузка: обновляет подкаталоги (без перезагрузки заведения/баннеров/каталога)
    func refreshChildrenOnly() {
        self.can_refresh = false
        self.needsCatalogScroll = true  // разрешаем один скролл к выбранной категории
        
        // Удаляем из LIST подкаталоги и товары
        let removableCellTypes2: Set<String> = ["catalog_two_cell", "two_offer_cell", "one_offer_cell"]
        self.LIST.removeAll { item in
            let cellType = item["cell"] as? String ?? ""
            return removableCellTypes2.contains(cellType)
        }
        self.SUB_CATALOG_LIST = Array<[String: Any]>()
        self.OFFER_LIST = Array<[String: Any]>()
        
        // Обновляем название каталога в существующей ячейке
        if let nameIdx = self.LIST.firstIndex(where: { ($0["cell"] as? String) == "catalog_name_cell" }) {
            var updatedRow = self.LIST[nameIdx]
            updatedRow["_updated"] = Date().timeIntervalSince1970
            self.LIST[nameIdx] = updatedRow
        }
        
        self.table_view.reloadData()
        if !self.LIST.isEmpty {
            self.table_view.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: true)
        }
        
        // Загружаем подкаталоги
        self.refreshChildrenList()
    }
    
    func refreshPoint() {
        self.can_refresh = false
        
        self.refreshAddress()
        
        let point = Point()
        var params = [String: Any]()
        params["lat"] = self.current_default_delivery_address["lat"]
        params["lng"] = self.current_default_delivery_address["lng"]
        point.getPointItemFromServer(
            activity: self,
            id: String(point_id),
            params: params as Any,
            success: {point_data in
                self.current_point = point_data
                
                let section = point_data["section"] as? [String: Any]
                let sectionKey = section?["key"] as? String ?? ""
                let isRestaurantOrShop = (sectionKey == "restaurant" || sectionKey == "shop")
                
                let has_pickup = (point_data["has_pickup"] as? Bool ?? false)
                let has_delivery = point_data["has_delivery"] as? Bool ?? false
                
                if has_pickup && has_delivery {
                    self.DELIVERY_PICKUP_VIEW = "both"
                    if self.DELIVERY_PICKUP_METHOD != "pickup" && self.DELIVERY_PICKUP_METHOD != "delivery" {
                        self.DELIVERY_PICKUP_METHOD = "delivery"
                    }
                } else if has_pickup {
                    self.DELIVERY_PICKUP_VIEW = "pickup"
                    self.DELIVERY_PICKUP_METHOD = "pickup"
                } else {
                    self.DELIVERY_PICKUP_VIEW = "delivery"
                    self.DELIVERY_PICKUP_METHOD = "delivery"
                }
                
                self.refreshBasketLine()
                DispatchQueue.main.async(execute: {
                    self.headerlabel.text = self.current_point!["name"] as? String
                    
//                    DispatchQueue.main.async {
//                        self.shareLinkFloatView.isHidden = !((point_data["share_link"] as? String ?? "") != "")
//                    }
                    
                    self.refreshAll()
                    
                    // AppMetrica - Отправка показа заведения
                    let point_param = self.current_point!
                    let offer_param = [String: Any]()
                    let order_param = [String: Any]()
                    GloVar.shared.sendAppMetrica(
                        activity: self,
                        event_name: "Show point",
                        point: point_param,
                        offer: offer_param,
                        order: order_param
                    )
                    // Facebook - Отправка показа заведения
                    GloVar.shared.sendFacebook(
                        activity: self,
                        event_name: "Show point",
                        point: point_param,
                        offer: offer_param,
                        order: order_param
                    )
                    
                    
                })
            },
            error: {error in
                self.showErrorAlert(error: error)
            }
        )
    }
    
    func refreshAll() {
        self.LIST = Array<[String: Any]>()
        self.BANNER_LIST = Array<[String: Any]>()
        self.SUB_CATALOG_LIST = Array<[String: Any]>()
        self.OFFER_LIST = Array<[String: Any]>()
        
        // Немедленно сбрасываем таблицу, так как мы уже на главном потоке
        self.table_view.reloadData()
        //APP_IMAGE_CACHE.removeAllObjects()
        
        if self.DELIVERY_PICKUP_VIEW == "both" {
            self.segmentContainerView?.isHidden = false
            self.segmentCell?.configure(selectedMethod: self.DELIVERY_PICKUP_METHOD)
            self.table_view.contentInset = UIEdgeInsets(top: 56, left: 0, bottom: 0, right: 0)
            self.table_view.scrollIndicatorInsets = UIEdgeInsets(top: 56, left: 0, bottom: 0, right: 0)
            // delivery_pickup_segment_cell добавляется как view выше поиска, не в таблицу
        } else {
            self.segmentContainerView?.isHidden = true
            self.table_view.contentInset = .zero
            self.table_view.scrollIndicatorInsets = .zero
        }
        
        // Минимальная стоимость заказа и доставка
        let point_min_cost_delivery_cell = [
            "cell": "point_min_cost_delivery_cell",
            "height": CGFloat(0)
        ] as! [String: Any]
        self.LIST.append(point_min_cost_delivery_cell)
        
        /*
         let search_offer_row = [
         "cell": "search_offer_cell",
         "height": CGFloat(50),
         "text": self.offer_name,
         "hint": setLocale(name: "WHAT_YOU_LOOKING_FOR"),
         "keyboard": UIKeyboardType.default,
         "capitalize": false
         ] as! [String: Any]
         self.LIST.append(search_offer_row)
         */
        
        // Открыто/закрыто
        if self.current_point!["working_status"] as! String != "open" {
            let point_close_row = [
                "cell": "point_close_cell",
                "height": CGFloat(0)
            ] as! [String: Any]
            self.LIST.append(point_close_row)
        }
        
        self.loadBanner()
    }
    
    func refreshAddress() {
        let geo = Geo()
        self.current_default_delivery_address = geo.getDefaultDeliveryAddress()
    }
    
    func loadBanner() {
        // Начальная загрузка баннеров
        let banner = Banner()
        var params = [String: Any]()
        params["city_id"] = self.current_default_delivery_address["city_id"] as Any
        params["type"] = ""
        params["point_id"] = self.current_point!["id"] as! Int
        params["page"] = 1
        params["page_size"] = BANNER_LIST_CNT
        banner.getBannerListFromServer(
            activity: self,
            params: params,
            success: { banner_data in
                let banner_list = banner_data["items"] as! Array<[String: Any]>
                
                if banner_list.count > 0 {
                    // Баннер
                    let banner_row = [
                        "cell": "banner_cell",
                        "height": CGFloat(0),
                        "total_count": banner_data["total_count"],
                        "page_count": banner_data["page_count"],
                        "page_current": banner_data["page_current"],
                        "page_size": banner_data["page_size"]
                    ] as! [String: Any]
                    self.LIST.append(banner_row)
                    
                    self.BANNER_LIST = banner_list
                }
                
                self.loadCatalog()
            },
            error: { error in
                DispatchQueue.main.async(execute: {
                    self.showErrorAlert(error: error)
                    self.refresh_control.endRefreshing()
                    self.can_refresh = true
                })
            }
        )
    }
    
    func loadCatalog() {
        let catalog = Catalog()
        var params = [String: Any]()
        params["point_id"] = self.current_point!["id"] as! Int
        params["name"] = ""
        params["method"] = self.DELIVERY_PICKUP_METHOD
        catalog.getCatalogListFromServer(
            activity: self,
            params: params,
            success: { catalog_data in
                // Защита от дублирования: если блок каталога уже есть — пропускаем
                let alreadyHasCatalogCell = self.LIST.contains(where: { ($0["cell"] as? String) == "catalog_cell" })
                guard !alreadyHasCatalogCell else {
                    if self.offer_name == "" {
                        self.SUB_CATALOG_LIST = Array<[String: Any]>()
                        self.refreshChildrenList()
                    } else {
                        self.OFFER_LIST = Array<[String: Any]>()
                        self.refreshOfferList(clear: true)
                    }
                    return
                }
                
                if catalog_data.count > 0 {
                    // Разделы (бесконечный скролл)
                    let infinity_catalog_row = [
                        "cell": "catalog_cell",
                        "height": CGFloat(0),
                        "catalog_list": catalog_data
                    ] as! [String: Any]
                    self.LIST.append(infinity_catalog_row)
                    
                    let catalog_name_row = [
                        "cell": "catalog_name_cell",
                        "height": CGFloat(50)
                    ] as! [String: Any]
                    self.LIST.append(catalog_name_row)
                    
                    
                    var sortItem = [String: Any]()
                    sortItem["cell"] = "sort_cell"
                    sortItem["height"] = CGFloat(0)
                    self.LIST.append(sortItem)
                    
                    if self.offer_name == "" {
                        // Список подкаталогов
                        self.SUB_CATALOG_LIST = Array<[String: Any]>()
                        self.refreshChildrenList()
                    } else {
                        // Список товаров
                        self.OFFER_LIST = Array<[String: Any]>()
                        self.refreshOfferList(clear: true)
                    }
                    
                } else {
                    
                    DispatchQueue.main.async(execute: {
                        self.table_view.reloadData()
                        self.refresh_control.endRefreshing()
                        self.can_refresh = true
                    })
                }
            },
            error: { error in
                self.LIST = Array<[String: Any]>()
                DispatchQueue.main.async(execute: {
                    self.showErrorAlert(error: error)
                    self.refresh_control.endRefreshing()
                    self.can_refresh = true
                })
            }
        )
    }
    
    func refreshChildrenList() {
        if self.current_catalog_id != 0 {
            self.can_refresh = false
            
            let catalog = Catalog()
            var params = [String: Any]()
            params["point_id"] = self.current_point!["id"] as! Int
            params["name"] = self.offer_name
            params["method"] = self.DELIVERY_PICKUP_METHOD
            catalog.getCatalogChildrenListFromServer(
                activity: self,
                catalog_id: self.current_catalog_id,
                params: params,
                success: { catalog_data in
                    
                    if catalog_data.count > 0 {
                        for i in 0...catalog_data.count - 1 {
                            var catalog_two_row = catalog_data[i]
                            catalog_two_row["cell"] = "catalog_two_cell"
                            catalog_two_row["height"] = CGFloat(92)
                            self.LIST.append(catalog_two_row)
                            self.SUB_CATALOG_LIST.append(catalog_two_row)
                        }
                        
                        DispatchQueue.main.async(execute: {
                            self.table_view.reloadData()
                            self.refresh_control.endRefreshing()
                            self.can_refresh = true
                        })
                        
                    } else {
                        
                        DispatchQueue.main.async(execute: {
                            self.table_view.reloadData()
                            self.refresh_control.endRefreshing()
                            self.can_refresh = true
                        })
                    }
                },
                error: { error in
                    self.LIST = Array<[String: Any]>()
                    self.SUB_CATALOG_LIST = Array<[String: Any]>()
                    DispatchQueue.main.async(execute: {
                        self.showErrorAlert(error: error)
                        self.refresh_control.endRefreshing()
                        self.can_refresh = true
                    })
                }
            )
        } else {
            let catalog = Catalog()
            var params = [String: Any]()
            params["point_id"] = self.current_point!["id"] as! Int
            params["name"] = ""
            params["method"] = self.DELIVERY_PICKUP_METHOD
            catalog.getCatalogListFromServer(
                activity: self,
                params: params,
                success: { catalog_data in
                    
                    if catalog_data.count > 0 {
                        for i in 0...catalog_data.count - 1 {
                            var catalog_two_row = catalog_data[i]
                            catalog_two_row["cell"] = "catalog_two_cell"
                            catalog_two_row["height"] = CGFloat(92)
                            self.LIST.append(catalog_two_row)
                            self.SUB_CATALOG_LIST.append(catalog_two_row)
                        }
                        
                        DispatchQueue.main.async(execute: {
                            self.table_view.reloadData()
                            self.refresh_control.endRefreshing()
                            self.can_refresh = true
                        })
                        
                    } else {
                        
                        DispatchQueue.main.async(execute: {
                            self.table_view.reloadData()
                            self.refresh_control.endRefreshing()
                            self.can_refresh = true
                        })
                    }
                },
                error: { error in
                    self.LIST = Array<[String: Any]>()
                    self.SUB_CATALOG_LIST = Array<[String: Any]>()
                    DispatchQueue.main.async(execute: {
                        self.showErrorAlert(error: error)
                        self.refresh_control.endRefreshing()
                        self.can_refresh = true
                    })
                }
            )
        }
    }
    
    func refreshOffreListFromBasket() {
        DispatchQueue.main.async(execute: {
            self.table_view.reloadData()
            self.table_view.setContentOffset(CGPoint(x: self.table_view.frame.minY, y: self.currentOffset), animated: false)
            self.refresh_control.endRefreshing()
            self.can_refresh = true
        })
    }
    
    func refreshOfferList(clear: Bool) {
        self.can_refresh = false
        
        if clear {
            offer_total_count = 0
            offer_page_count = 0
            offer_page_current = 0
            offer_page_size = OFFER_LIST_CNT
        }
        
        let offer = Offer()
        var params = [String: Any]()
        if self.current_catalog_id != 0 {
            params["catalog_id"] = self.current_catalog_id
        } else {
            params["catalog_id"] = ""
        }
        params["point_id"] = self.current_point!["id"] as! Int
        params["name"] = self.offer_name
        params["page"] = self.offer_page_current
        params["page_size"] = self.offer_page_size
        params["sort"] = self.sort
        if let section = self.current_point?["section"] as? [String: Any], let key = section["key"] as? String {
            if key == "restaurant" || key == "shop" {
                params["method"] = self.DELIVERY_PICKUP_METHOD
            }
        }
        offer.getOfferListFromServer(
            activity: self,
            params: params,
            success: { offer_data in
                
                self.offer_total_count = offer_data["total_count"] as! Int
                self.offer_page_count = offer_data["page_count"] as! Int
                self.offer_page_current = offer_data["page_current"] as! Int
                self.offer_page_size = offer_data["page_size"] as! Int
                
                let offer_list = offer_data["items"] as! Array<[String: Any]>
                
                if offer_list.count > 0 {
                    for i in 0...offer_list.count - 1 {
                        var item = offer_list[i]
                        item["cell"] = "two_offer_cell"
                        item["height"] = CGFloat(0)
                        self.LIST.append(item)
                        self.OFFER_LIST.append(item)
                    }
                }
                
                DispatchQueue.main.async(execute: {
                    self.table_view.reloadData()
                    self.refresh_control.endRefreshing()
                    self.can_refresh = true
                })
            },
            error: { error in
                self.LIST = Array<[String: Any]>()
                self.OFFER_LIST = Array<[String: Any]>()
                DispatchQueue.main.async(execute: {
                    self.showErrorAlert(error: error)
                    self.refresh_control.endRefreshing()
                    self.can_refresh = true
                })
            }
        )
    }
    
    func getOfferItemPrice(property_ids: [Int], offer_id: Int, completion: @escaping (String) -> Void) {
        let offer = Offer()
        var params = [String: Any]()
        params["property_ids"] = property_ids
        
        offer.getOfferItemPriceFromServer(activity: self,
                                          offer_id: offer_id,
                                          params: params) { results in
            let priceString = String(results["price"] as! Int)
            completion(priceString)
        } error: { err in
            completion("0")
        }
        
    }
    
    func openBasketVC() {
        DispatchQueue.main.async(execute: {
            let order = Order()
            var basket_list = order.getBasketOrderList()
            if basket_list.count > 0 {
                for i in 0...basket_list.count - 1 {
                    basket_list[i]["method"] = self.DELIVERY_PICKUP_METHOD
                }
                order.saveBasketOrderList(basket_list: basket_list)
            }
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "BasketPageVC") as! BasketPageViewController
            vc.is_float = true
            self.present(
                vc,
                animated: true,
                completion: {
                    ProgressHUD.dismiss()
                }
            )
        })
    }
    
    var BANNER_LIST = Array<[String: Any]>()
    
    @IBOutlet weak var table_view: UITableView!
    var LIST = Array<[String: Any]>()
    var SUB_CATALOG_LIST = Array<[String: Any]>()
    var OFFER_LIST = Array<[String: Any]>()
    
    let refresh_control = UIRefreshControl()
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        var before_rows = 0
        var div = 0
        var mod = 0
        
        if self.offer_name == "" {
            before_rows = self.LIST.count - self.SUB_CATALOG_LIST.count
            div = self.SUB_CATALOG_LIST.count % 2 > 0 ? 1 : 0
            mod = Int(self.SUB_CATALOG_LIST.count / 2)
        } else {
            before_rows = self.LIST.count - self.OFFER_LIST.count
            div = self.OFFER_LIST.count % 2 > 0 ? 1 : 0
            mod = Int(self.OFFER_LIST.count / 2)
        }
        return mod + div + before_rows
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        guard indexPath.row >= 0 && indexPath.row < self.LIST.count else {
            return 0
        }
        
        if let height = self.LIST[indexPath.row]["height"] as? CGFloat, height > 0 {
            return height
        } else {
            return UITableView.automaticDimension
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard indexPath.row >= 0 && indexPath.row < self.LIST.count else {
            return UITableViewCell()
        }
        let row = self.LIST[indexPath.row]
        
        let cell = tableView.dequeueReusableCell(
            withIdentifier: row["cell"] as! String,
            for: indexPath
        )
        
        switch row["cell"] as! String {
        case "delivery_pickup_segment_cell":
            let segmentCell = cell as! PointDeliveryPickupSegmentCell
            segmentCell.configure(selectedMethod: self.DELIVERY_PICKUP_METHOD)
            segmentCell.onMethodChanged = { [weak self] method in
                guard let self = self else { return }
                let order = Order()
                let basket_list = order.getBasketOrderList()
                if basket_list.count > 0 {
                    let basket_delivery_pickup_method = (basket_list[0]["method"] as? String) ?? "delivery"
                    if basket_delivery_pickup_method != method {
                        if order.isBasketCompatible(with: method) {
                            var mutable_basket = basket_list
                            for i in 0...mutable_basket.count - 1 {
                                mutable_basket[i]["method"] = method
                            }
                            order.saveBasketOrderList(basket_list: mutable_basket)
                            self.refreshBasketLine()
                            self.refreshOffreListFromBasket()
                            self.DELIVERY_PICKUP_METHOD = method
                            self.refreshAll()
                            return
                        }
                        
                        let alert = UIAlertController(
                            title: setLocale(name: "WARNING"),
                            message: setLocale(name: "ALERT_HAVE_NOT_COMPLETE_ORDER"),
                            preferredStyle: .alert
                        )
                        let clearBasketAction = UIAlertAction(
                            title: setLocale(name: "CLEAR_BASKET"),
                            style: .default,
                            handler: { [weak self] _ in
                                guard let self = self else { return }
                                order.clearBasket()
                                self.refreshBasketLine()
                                self.refreshOffreListFromBasket()
                                self.DELIVERY_PICKUP_METHOD = method
                                self.refreshAll()
                            }
                        )
                        let okAction = UIAlertAction(
                            title: "OK",
                            style: .default,
                            handler: { [weak self] _ in
                                guard let self = self else { return }
                                let order = Order()
                                var basket_list = order.getBasketOrderList()
                                if basket_list.count > 0 {
                                    for i in 0...basket_list.count - 1 {
                                        basket_list[i]["method"] = method
                                    }
                                    order.saveBasketOrderList(basket_list: basket_list)
                                }
                                self.refreshBasketLine()
                                self.refreshOffreListFromBasket()
                                self.DELIVERY_PICKUP_METHOD = method
                                self.refreshAll()
                            }
                        )
                        alert.addAction(clearBasketAction)
                        alert.addAction(okAction)
                        self.present(alert, animated: true, completion: nil)
                        
                        segmentCell.configure(selectedMethod: basket_delivery_pickup_method)
                        return
                    }
                }
                self.DELIVERY_PICKUP_METHOD = method
                self.refreshAll()
            }
            break
        case "point_min_cost_delivery_cell":
            (cell as! PointTwoLevelMinCostDeliveryCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "point_close_cell":
            (cell as! PointTwoLevelCloseCell).refreshField()
            break
            //case "search_offer_cell":
            //    (cell as! PointTwoLevelSearchOfferCell).refreshField(field: row, index: indexPath.row, vc: self)
            //    break
        case "banner_cell":
            (cell as! PointTwoLevelBannerCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "catalog_cell":
            (cell as! PointTwoLevelInfinityCatalogCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "catalog_name_cell":
            (cell as! PointTwoLevelCatalogNameCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "catalog_two_cell":
            let before_rows = self.LIST.count - self.SUB_CATALOG_LIST.count
            let index_1 = (indexPath.row - before_rows) * 2
            var index_2 = (indexPath.row - before_rows) * 2 + 1
            
            guard index_1 >= 0 && index_1 < self.SUB_CATALOG_LIST.count else {
                return cell
            }
            
            if index_2 >= self.SUB_CATALOG_LIST.count {
                index_2 = -1
            }
            
            (cell as! PointTwoLevelTwoCatalogCell).refreshField_1(
                field: self.SUB_CATALOG_LIST[index_1], index: indexPath.row, vc: self)
            
            if index_2 > -1 {
                (cell as! PointTwoLevelTwoCatalogCell).refreshField_2(field: self.SUB_CATALOG_LIST[index_2], index: indexPath.row)
            }
            break
        case "two_offer_cell":
            let before_rows = self.LIST.count - self.OFFER_LIST.count
            let index_1 = (indexPath.row - before_rows) * 2
            var index_2 = (indexPath.row - before_rows) * 2 + 1
            
            guard index_1 >= 0 && index_1 < self.OFFER_LIST.count else {
                return cell
            }
            
            if index_2 >= self.OFFER_LIST.count {
                index_2 = -1
            }
            
            (cell as! PointTwoLevelTwoOfferCell).refreshField_1(
                field: self.OFFER_LIST[index_1], index: indexPath.row, vc: self)
            
            if index_2 > -1 {
                (cell as! PointTwoLevelTwoOfferCell).refreshField_2(field: self.OFFER_LIST[index_2], index: indexPath.row)
            }
            
        case "sort_cell":
            (cell as! PointSortCell).configure(vc: self)
            break
        default:
            break
        }
        
        return cell
    }
    
    var currentOffset = 0.0
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        self.currentOffset = self.table_view.contentOffset.y
        if self.offer_name == "" {
            if self.can_refresh == false {
                return
            }
            
            let currentOffset = self.table_view.contentOffset.y
            let maximumOffset = self.table_view.contentSize.height - self.table_view.frame.size.height
            let deltaOffset = maximumOffset - currentOffset
            
            if deltaOffset <= 0 && self.table_view.contentOffset.y > 0 {
                if self.offer_page_current < self.offer_page_count {
                    self.offer_page_current = self.offer_page_current + 1
                    self.refreshOfferList(clear: false)
                }
            }
        }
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

extension PointTwoLevelViewController: BonsaiControllerDelegate {
    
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
