//
//  PointOneLevelCouponViewController.swift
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

class PointOneLevelCouponMinCostDeliveryCell: UITableViewCell {
    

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
    
    func refreshField(field: [String: Any], index: Int, vc: PointOneLevelCouponViewController) {
        self.field = field
        self.index = index
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            let section = self.vc?.current_point?["section"] as? [String: Any]
            let sectionKey = section?["key"] as? String ?? ""
            let isRestaurantOrShop = (sectionKey == "restaurant" || sectionKey == "shop")
            
            let hasDelivery = self.vc?.current_point?["has_delivery"] as? Bool ?? true
            let hasPickup  = (self.vc?.current_point?["has_pickup"]  as? Bool ?? false) && isRestaurantOrShop
            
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
                
            } else if !hasDelivery && hasPickup {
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
                
                if hasDelivery {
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
                
                if hasDelivery {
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
    weak var vc: PointOneLevelCouponViewController?
}

class PointOneLevelCouponCloseCell: UITableViewCell {
    @IBOutlet weak var pointCloseLabel: UILabel!
    
    func refreshField() {
        DispatchQueue.main.async(execute: {
            self.pointCloseLabel.text = setLocale(name: "POINT_IS_CLOSED_NEW")
        })
    }
}

class PointOneLevelCouponBannerItemCell: FSPagerViewCell {
    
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
    
    func refreshField(field: [String: Any], index: Int, vc: PointOneLevelCouponViewController) {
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
    weak var vc: PointOneLevelCouponViewController?
}
class PointOneLevelCouponBannerCell: UITableViewCell, FSPagerViewDelegate, FSPagerViewDataSource {
    
    // Dummy property to satisfy Storyboard KVC compliance (stale outlet reference)
    @IBOutlet var collectionView: UICollectionView?
    
    var pagerView: FSPagerView!
    
    func refreshField(field: [String: Any], index: Int, vc: PointOneLevelCouponViewController) {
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
        pagerView.register(PointOneLevelCouponBannerItemCell.self, forCellWithReuseIdentifier: "banner_item_cell")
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
    weak var vc: PointOneLevelCouponViewController?
    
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
        let cell = pagerView.dequeueReusableCell(withReuseIdentifier: "banner_item_cell", at: index) as! PointOneLevelCouponBannerItemCell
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

class PointOneLevelCouponTitleCell: UITableViewCell {
    @IBOutlet weak var txtLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: PointOneLevelCouponViewController) {
        
        self.index = index
        self.field = field
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.txtLabel.text = self.field!["text"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: PointOneLevelCouponViewController?
}

class PointOneLevelCouponDescCell: UITableViewCell {
    @IBOutlet weak var txtLabel: UILabel!
    
    func refreshField(field: [String: Any], index: Int, vc: PointOneLevelCouponViewController) {
        
        self.index = index
        self.field = field
        self.vc = vc
        
        DispatchQueue.main.async(execute: {
            self.txtLabel.text = self.field!["text"] as? String
        })
    }
    
    var index: Int = -1
    var field: [String: Any]?
    weak var vc: PointOneLevelCouponViewController?
}

class PointOneLevelCouponViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate {
    var DELIVERY_PICKUP_METHOD: String = "delivery"
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    let ACTIVITY_NAME = "PointOneLevelCouponVC"
    
    var IS_SHOWN = false
    
    @IBOutlet weak var headerlabel: UILabel!
    
    var current_default_delivery_address = [String: Any]()
    
    var point_id: Int!
    var current_point: [String: Any]?
    
    var current_coupon: [String: Any]?
    
    var can_refresh = true
    
    var point_in_basket = false
    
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
        
        DispatchQueue.main.async(execute: {
            // Устанавливаем надписи элементов
            self.setCurrentText()
            
            // Обновление списка
            if #available(iOS 10.0, *) {
                self.table_view.refreshControl = self.refresh_control
            } else {
                self.table_view.addSubview(self.refresh_control)
            }
            self.refresh_control.tintColor = COLOR_APP_PURPLE
            self.refresh_control.addTarget(self, action: #selector(self.refreshTable), for: .valueChanged)
            
            self.basketButton.setTitle(setLocale(name: "BUY_COUPON"), for: .normal)
            self.basketButtonMinusImage.isHidden = true
            self.basketButtonMinus.isHidden = true
            self.basketButtonPlusImage.isHidden = true
            self.basketButtonPlus.isHidden = true
            
            self.basketButtonFloatButton.layer.borderColor = COLOR_APP_PURPLE.cgColor
            self.basketButtonFloatButton.layer.borderWidth = 0.5
            self.basketButtonFloatButton.setTitle(setLocale(name: "GO"), for: .normal)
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
        
        DispatchQueue.main.async(execute: {
            self.IS_SHOWN = true
            GloVar.shared.FOREGROUND_VC = self
            
            self.basketButtonLeftConstraint.constant = 20
            self.basketButtonFloatView.isHidden = true
            let order = Order()
            self.point_in_basket = order.pointInBasket(point_id: self.point_id)
            if self.point_in_basket {
                self.basketButtonLeftConstraint.constant = 170
                self.basketButtonFloatView.isHidden = false
            }
            
            self.refresh_control.beginRefreshing()
            self.refreshPoint()
        })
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
        self.performSegueToReturnBack()
    }
    
    @IBOutlet weak var basketButtonLeftConstraint: NSLayoutConstraint!
    @IBOutlet weak var basketButtonFloatView: UIView!
    @IBOutlet weak var basketButtonFloatButton: MKButton!
    @IBAction func basketButtonFloatButton_Click(_ sender: Any) {
        GloVar.shared.delay(basketButtonFloatButton.rippleDuration) {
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
    }
    
    @IBOutlet weak var basketFloatView: UIView!
    @IBOutlet weak var basketFloatButton: MKButton!
    @IBAction func basketFloatButton_Click(_ sender: Any) {
        GloVar.shared.delay(basketFloatButton.rippleDuration) {
            if let currentPoint = self.current_point, let shareLink = currentPoint["share_link"] as? String {
                let items = [shareLink]
                let activity = UIActivityViewController(activityItems: items, applicationActivities: nil)
                self.present(activity, animated: true, completion: nil)
            }
        }
        //        GloVar.shared.delay(basketFloatButton.rippleDuration) {
        //            DispatchQueue.main.async(execute: {
        //                let vc = self.storyboard?.instantiateViewController(withIdentifier: "BasketPageVC") as! BasketPageViewController
        //                vc.is_float = true
        //                self.present(
        //                    vc,
        //                    animated: true,
        //                    completion: {
        //                        ProgressHUD.dismiss()
        //                    }
        //                )
        //            })
        //        }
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
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        
        //if segue.destination is BottomSheetCountryListViewController {
        segue.destination.transitioningDelegate = self
        segue.destination.modalPresentationStyle = .custom
        //}
    }
    
    @IBOutlet weak var basketButton: MKButton!
    @IBAction func basketButton_Click(_ sender: Any) {
        GloVar.shared.delay(basketButton.rippleDuration) {
            if self.current_coupon == nil {
                return
            }
            
            if (
                self.current_point!["has_delivery"] as! Bool &&
                self.current_point!["zone_status"] as! String == "out"
            ) {
                self.showErrorAlert(error: setLocale(name: "DELIVERY_OUT"))
                return
            }
            
            
            let order = Order()
            let recommendations_type = self.current_coupon!["recommendations_type"] as? String ?? "add"
            let needToReplace = (recommendations_type != "add")
            

            
            if let recommendations = self.current_coupon!["recommendations"] as? [[String: Any]], recommendations.count > 0 {
                let recVC = BottomSheetRecommendationsVC(recommendations)
                recVC.addNewProduct = { [weak self] product in
                    guard let self = self else { return }
                    order.addItemToBasket(
                        activity: self,
                        point: self.current_point!,
                        offer: self.current_coupon!, delivery_pickup_method: self.DELIVERY_PICKUP_METHOD) { _ in
                        }
                }
                
                recVC.noThanks = { [weak self] in
                    guard let self = self else { return }
                    
                    if needToReplace {
                        order.addItemToBasket(
                            activity: self,
                            point: self.current_point!,
                            offer: self.current_coupon!, delivery_pickup_method: self.DELIVERY_PICKUP_METHOD) { button_text in
                                self.basketButton.setTitle(button_text, for: .normal)
                                
                                
                                
                                if button_text == setLocale(name: "BUY_COUPON") {
                                    self.basketButtonMinus.isHidden = true
                                    self.basketButtonPlus.isHidden = true
                                    self.basketButtonMinusImage.isHidden = true
                                    self.basketButtonPlusImage.isHidden = true
                                } else {
                                    self.basketButtonMinus.isHidden = false
                                    self.basketButtonPlus.isHidden = false
                                    self.basketButtonMinusImage.isHidden = false
                                    self.basketButtonPlusImage.isHidden = false
                                }
                                
                                self.basketFloatView.isHidden = true
                                self.basketButtonLeftConstraint.constant = 20
                                self.basketButtonFloatView.isHidden = true
                                self.point_in_basket = order.pointInBasket(point_id: self.point_id)
                                if self.point_in_basket {
                                    self.basketFloatView.isHidden = false
                                    self.basketButtonLeftConstraint.constant = 170
                                    self.basketButtonFloatView.isHidden = false
                                }
                            }
                    }
                }
                
                if !needToReplace {
                    
                    order.addItemToBasket(
                        activity: self,
                        point: self.current_point!,
                        offer: self.current_coupon!, delivery_pickup_method: self.DELIVERY_PICKUP_METHOD) { button_text in
                            self.basketButton.setTitle(button_text, for: .normal)
                            
                            
                            
                            if button_text == setLocale(name: "BUY_COUPON") {
                                self.basketButtonMinus.isHidden = true
                                self.basketButtonPlus.isHidden = true
                                self.basketButtonMinusImage.isHidden = true
                                self.basketButtonPlusImage.isHidden = true
                            } else {
                                self.basketButtonMinus.isHidden = false
                                self.basketButtonPlus.isHidden = false
                                self.basketButtonMinusImage.isHidden = false
                                self.basketButtonPlusImage.isHidden = false
                            }
                            
                            self.basketFloatView.isHidden = true
                            self.basketButtonLeftConstraint.constant = 20
                            self.basketButtonFloatView.isHidden = true
                            self.point_in_basket = order.pointInBasket(point_id: self.point_id)
                            if self.point_in_basket {
                                self.basketFloatView.isHidden = false
                                self.basketButtonLeftConstraint.constant = 170
                                self.basketButtonFloatView.isHidden = false
                            }
                        }
                }
                
                self.presentPanModal(recVC)
            } else {
                
                order.addItemToBasket(
                    activity: self,
                    point: self.current_point!,
                    offer: self.current_coupon!, delivery_pickup_method: self.DELIVERY_PICKUP_METHOD) { button_text in
                        self.basketButton.setTitle(button_text, for: .normal)
                        
                        
                        
                        if button_text == setLocale(name: "BUY_COUPON") {
                            self.basketButtonMinus.isHidden = true
                            self.basketButtonPlus.isHidden = true
                            self.basketButtonMinusImage.isHidden = true
                            self.basketButtonPlusImage.isHidden = true
                        } else {
                            self.basketButtonMinus.isHidden = false
                            self.basketButtonPlus.isHidden = false
                            self.basketButtonMinusImage.isHidden = false
                            self.basketButtonPlusImage.isHidden = false
                        }
                        
                        self.basketFloatView.isHidden = true
                        self.basketButtonLeftConstraint.constant = 20
                        self.basketButtonFloatView.isHidden = true
                        self.point_in_basket = order.pointInBasket(point_id: self.point_id)
                        if self.point_in_basket {
                            self.basketFloatView.isHidden = false
                            self.basketButtonLeftConstraint.constant = 170
                            self.basketButtonFloatView.isHidden = false
                        }
                    }
            }
        }
    }
    @IBOutlet weak var basketButtonMinusImage: UIImageView!
    @IBOutlet weak var basketButtonMinus: MKButton!
    @IBAction func basketButtonMinus_Click(_ sender: Any) {
        GloVar.shared.delay(basketButtonMinus.rippleDuration) {
            DispatchQueue.main.async(execute: {
                if self.current_coupon == nil {
                    return
                }
                
                let order = Order()
                let button_text = order.removeItemFromBasket(
                    activity: self,
                    point: self.current_point!,
                    offer: self.current_coupon!
                )
                self.basketButton.setTitle(button_text, for: .normal)
                if button_text == setLocale(name: "BUY_COUPON") {
                    self.basketButtonMinus.isHidden = true
                    self.basketButtonPlus.isHidden = true
                    self.basketButtonMinusImage.isHidden = true
                    self.basketButtonPlusImage.isHidden = true
                }
                
                self.basketFloatView.isHidden = true
                self.basketButtonLeftConstraint.constant = 20
                self.basketButtonFloatView.isHidden = true
                self.point_in_basket = order.pointInBasket(point_id: self.point_id)
                if self.point_in_basket {
                    self.basketFloatView.isHidden = false
                    self.basketButtonLeftConstraint.constant = 170
                    self.basketButtonFloatView.isHidden = false
                }
            })
        }
    }
    @IBOutlet weak var basketButtonPlusImage: UIImageView!
    @IBOutlet weak var basketButtonPlus: MKButton!
    @IBAction func basketButtonPlus_Click(_ sender: Any) {
        GloVar.shared.delay(basketButtonPlus.rippleDuration) {
            if self.current_coupon == nil {
                return
            }
            
            let order = Order()
            order.addItemToBasket(
                activity: self,
                point: self.current_point!,
                offer: self.current_coupon!, delivery_pickup_method: self.DELIVERY_PICKUP_METHOD) { button_text in
                    self.basketButton.setTitle(button_text, for: .normal)
                    
                    self.basketButtonLeftConstraint.constant = 20
                    self.basketButtonFloatView.isHidden = true
                    self.point_in_basket = order.pointInBasket(point_id: self.point_id)
                    if self.point_in_basket {
                        self.basketButtonLeftConstraint.constant = 170
                        self.basketButtonFloatView.isHidden = false
                    }
                }
            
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
                DispatchQueue.main.async(execute: {
                    self.headerlabel.text = self.current_point!["name"] as? String
                    
                    DispatchQueue.main.async {
                        self.basketFloatView.isHidden = !((point_data["share_link"] as? String ?? "") != "")
                    }
                    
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
        DispatchQueue.main.async(execute: {
            self.table_view.reloadData()
        })
        //APP_IMAGE_CACHE.removeAllObjects()
        
        // Минимальная стоимость заказа и доставка
        let point_min_cost_delivery_cell = [
            "cell": "point_min_cost_delivery_cell",
            "height": CGFloat(0)
        ] as! [String: Any]
        self.LIST.append(point_min_cost_delivery_cell)
        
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
                
                self.refreshOfferList()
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
    
    func refreshOfferList() {
        if self.can_refresh {
            return
        }
        
        self.can_refresh = false
        
        let offer = Offer()
        var params = [String: Any]()
        params["catalog_id"] = ""
        params["point_id"] = self.current_point!["id"] as! Int
        params["name"] = ""
        params["page"] = 1
        params["page_size"] = OFFER_LIST_CNT
        offer.getOfferListFromServer(
            activity: self,
            params: params,
            success: { offer_data in
                
                let offer_list = offer_data["items"] as! Array<[String: Any]>
                if offer_list.count == 0 {
                    DispatchQueue.main.async(execute: {
                        self.performSegueToReturnBack()
                        return
                    })
                }
                
                self.current_coupon = offer_list[0]
                
                // Заголовок
                let price = String(format: "%g", self.current_coupon!["price"] as! Double)
                let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
                let title_cell = [
                    "cell": "coupon_title_cell",
                    "height": CGFloat(0),
                    "text": setLocale(name: "COUPON_PRICE") + " - " + price + symbol
                ] as! [String: Any]
                self.LIST.append(title_cell)
                
                // Описание
                var desc = ""
                if self.current_coupon!["description"] is NSNull {
                    desc = ""
                } else {
                    desc = self.current_coupon!["description"] as! String
                }
                let desc_cell = [
                    "cell": "coupon_desc_cell",
                    "height": CGFloat(0),
                    "text": desc
                ] as! [String: Any]
                self.LIST.append(desc_cell)
                
                DispatchQueue.main.async(execute: {
                    let order = Order()
                    let count = order.checkOfferInPoint(
                        point_id: self.current_point!["id"] as! Int, offer_id: self.current_coupon!["id"] as! Int)
                    
                    if count > 0 {
                        let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
                        let button_text = String(count) + " | " + String(format: "%g", self.current_coupon!["price"] as! Double) + symbol
                        self.basketButton.setTitle(button_text, for: .normal)
                        self.basketButtonMinus.isHidden = false
                        self.basketButtonPlus.isHidden = false
                        self.basketButtonMinusImage.isHidden = false
                        self.basketButtonPlusImage.isHidden = false
                    } else {
                        self.basketButton.setTitle(setLocale(name: "BUY_COUPON"), for: .normal)
                        self.basketButtonMinus.isHidden = true
                        self.basketButtonPlus.isHidden = true
                        self.basketButtonMinusImage.isHidden = true
                        self.basketButtonPlusImage.isHidden = true
                    }
                    
                    self.table_view.reloadData()
                    self.refresh_control.endRefreshing()
                    self.can_refresh = true
                })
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
    
    var BANNER_LIST = Array<[String: Any]>()
    
    @IBOutlet weak var table_view: UITableView!
    var LIST = Array<[String: Any]>()
    
    let refresh_control = UIRefreshControl()
    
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
        case "point_min_cost_delivery_cell":
            (cell as! PointOneLevelCouponMinCostDeliveryCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "point_close_cell":
            (cell as! PointOneLevelCouponCloseCell).refreshField()
            break
        case "banner_cell":
            (cell as! PointOneLevelCouponBannerCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "coupon_title_cell":
            (cell as! PointOneLevelCouponTitleCell).refreshField(field: row, index: indexPath.row, vc: self)
            break
        case "coupon_desc_cell":
            (cell as! PointOneLevelCouponDescCell).refreshField(field: row, index: indexPath.row, vc: self)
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

extension PointOneLevelCouponViewController: BonsaiControllerDelegate {
    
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

