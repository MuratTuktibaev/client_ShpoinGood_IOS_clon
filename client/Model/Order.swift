//
//  Order.swift
//  client
//
//  Created by Nurlan Baimbetov on 02.07.2022.
//

import Foundation
import UIKit

public class Order {
    let ORDER_REQUEST_PATH = "/mobile/orders"
    
    public func getOrderRequestUrl() -> String {
        var url = GloVar.shared.getPref(key: PREF_CURRENT_COUNTRY_URL, def: DEFAULT_COUNTRY_URL)
        if url == "" {
            url = DEFAULT_COUNTRY_URL
        }
        url = url + self.ORDER_REQUEST_PATH
        return url
    }
    
    public func clearBasket() {
        GloVar.shared.setPref(key: PREF_BASKET_LIST_JSON, value: "[]")
    }
    
    public func getBasketOrderList() -> Array<[String: Any]> {
        var basket_order_list = Array<[String: Any]>()
        
        let basket_order_list_str = GloVar.shared.getPref(key: PREF_BASKET_LIST_JSON, def: "[]")
        do {
            basket_order_list = try json_str_to_array(string: basket_order_list_str)
        } catch {
            basket_order_list = Array<[String: Any]>()
        }
        
        return basket_order_list
    }
    
    public func saveBasketOrderList(basket_list: Array<[String: Any]>) {
        GloVar.shared.setPref(key: PREF_BASKET_LIST_JSON, value: array_to_json_str(from: basket_list)!)
    }
    
    public func pointInBasket(point_id: Int) -> Bool {
        var in_basket = false
        
        let basket_list = self.getBasketOrderList()
        if IS_SINGLE_ORDER {
            if basket_list.count == 1 {
                let order = basket_list[0]
                if order["id"] as! Int == point_id {
                    in_basket = true
                }
            }
        } else {
            // TODO Когда можно делать заказы с разных заведений одновременно
        }
        
        return in_basket
    }
    
    public func checkPointId(point_id: Int) -> Bool {
        var valid = false
        
        let basket_list = self.getBasketOrderList()
        if IS_SINGLE_ORDER {
            if basket_list.count == 0 {
                valid = true
            } else if basket_list.count == 1 {
                let order = basket_list[0]
                if order["id"] as! Int == point_id {
                    valid = true
                }
            }
        } else {
            // TODO Когда можно делать заказы с разных заведений одновременно
        }
        
        return valid
    }
    
    public func checkOfferInPoint(
        point_id: Int,
        offer_id: Int) -> Int {
            var count = 0
            
            let basket_list = self.getBasketOrderList()
            
            if basket_list.count > 0 {
                for i in 0...basket_list.count - 1 {
                    let order = basket_list[i]
                    if order["id"] as! Int == point_id {
                        let items = order["items"] as! Array<[String: Any]>
                        if items.count > 0 {
                            for j in 0...items.count - 1 {
                                if items[j]["id"] as! Int == offer_id {
                                    if items[j]["variants_type"] as! String == "combo" {
                                        count = count + (items[j]["count"] as! Int)
                                    } else {
                                        count = count + (items[j]["count"] as! Int)
                                        //                                break ^^^^^^^^^^^^^^^^^^^ count = items[j]["count"] as! Int
                                    }
                                }
                            }
                        }
                    }
                }
            }
            
            return count
        }
    
    public func getBasketLineText(point_id: Int) -> String {
        var button_text = ""
        
        let basket_list = getBasketOrderList()
        var count: Int = 0
        var price: Double = 0.0
        if basket_list.count > 0 {
            for i in 0...basket_list.count - 1 {
                if basket_list[i]["id"] as! Int == point_id {
                    let items = basket_list[i]["items"] as! Array<[String: Any]>
                    if items.count > 0 {
                        for j in 0...items.count - 1 {
                            let item = items[j]
                            if item["has_variants"] as! Bool {
                                let variant = item["variant"] as! [String: Any]
                                count = count + (variant["count"] as! Int)
                                price = price + (Double((variant["count"] as! Int)) * (variant["price"] as! Double))
                            } else {
                                count = count + (item["count"] as! Int)
                                price = price + (Double((item["count"] as! Int)) * (item["price"] as! Double))
                            }
                        }
                    }
                    break
                }
            }
        }
        
        let price_str = String(format: "%.0f", price)
        let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
        button_text = String(count) + " | " + price_str + " " + symbol
        
        return button_text
    }
    
    private func calculateCombo(mainProperties: [[String: Any]], point: [String : Any], offer: [String: Any], activity: UIViewController, delivery_pickup_method: String, completion: @escaping (_ text: String) -> Void) {
        
        let point_id = point["id"] as! Int
        
        let selectedItemsIds: [Int] = mainProperties.compactMap { property in
            (property["items"] as? [[String: Any]])?
                .filter { $0["status"] as? String == "selected" }
                .compactMap { $0["id"] as? Int }
        }.flatMap { $0 }.enumerated().sorted { $0.element < $1.element }.map { $0.element }
        
        let resultIndex: String = selectedItemsIds.map { "\($0)" }.joined(separator: "")
            
        var comboPrice = 0.0
        let params = ["property_ids": selectedItemsIds]
        let offerReq = Offer()
        offerReq.getOfferItemPriceFromServer(activity: activity, offer_id: offer["id"] as! Int, params: params, success: { result in
            comboPrice = Double(result["price"] as! Int)
            completion(self.addComboItem(point, offer, activity, point_id, resultIndex, comboPrice, delivery_pickup_method: delivery_pickup_method))
        }, error: { _ in
            completion(self.addComboItem(point, offer, activity, point_id, resultIndex, comboPrice, delivery_pickup_method: delivery_pickup_method))
        })
    }
    
    private func addItem(_ point: [String : Any], _ offer: [String : Any], _ activity: UIViewController, _ point_id: Int, delivery_pickup_method: String) -> String {
        var button_text = setLocale(name: "INTO_BASKET")
        
        let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
        
        var basket_list = self.getBasketOrderList()
        if basket_list.count == 0 {
            
            // Добавляем новый заказ
            var new_order = point
            new_order["method"] = delivery_pickup_method
            new_order["method"] = delivery_pickup_method
            var new_offer = offer
            new_offer["count"] = 1
            var items = Array<[String: Any]>()
            items.append(new_offer)
            new_order["items"] = items
            
            button_text = "1 | " + String(format: "%g", new_offer["price"] as! Double) + " " + symbol
            basket_list.append(new_order)
            
//            // AppMetrica - Отправка добавление товара в корзину
//            let point_param = point
//            let offer_param = offer
//            let order_param = new_order
//            GloVar.shared.sendAppMetrica(
//                activity: activity,
//                event_name: "Add offer to basket",
//                point: point_param,
//                offer: offer_param,
//                order: order_param
//            )
//            // Facebook - Отправка добавление товара в корзину
//            GloVar.shared.sendFacebook(
//                activity: activity,
//                event_name: "Add offer to basket",
//                point: point_param,
//                offer: offer_param,
//                order: order_param
//            )
            
            // Пересохраняем список заказов в корзине
            self.saveBasketOrderList(basket_list: basket_list)
            return button_text
            
        } else {
            
            // Добавляем товар в существующий заказ
            if basket_list.count > 0 {
                for i in 0...basket_list.count - 1 {
                    if basket_list[i]["id"] as! Int == point_id {
                        let new_offer = offer
                        let items = basket_list[i]["items"] as! Array<[String: Any]>
                        var offer_index = -1
                        if items.count > 0 {
                            for j in 0...items.count - 1 {
                                if items[j]["id"] as! Int == new_offer["id"] as! Int {
                                    offer_index = j
                                    break
                                }
                            }
                        }
                        
                        if offer_index < 0 {
                            var new_order = basket_list[i]
                            var items = new_order["items"] as! Array<[String: Any]>
                            var new_offer = offer
                            new_offer["count"] = 1
                            items.append(new_offer)
                            new_order["items"] = items
                            
                            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
                            button_text = "1 | " + String(format: "%g", new_offer["price"] as! Double) + " " + symbol
                            basket_list[i] = new_order
                        } else {
                            var new_order = basket_list[i]
                            var items = new_order["items"] as! Array<[String: Any]>
                            var new_offer = items[offer_index]
                            new_offer["count"] = new_offer["count"] as! Int + 1
                            items[offer_index] = new_offer
                            new_order["items"] = items
                            
                            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
                            button_text = String(new_offer["count"] as! Int) + " | " + String(format: "%0f", new_offer["price"] as! Double) + " " + symbol
                            basket_list[i] = new_order
                        }
                        // Пересохраняем список заказов в корзине
                        self.saveBasketOrderList(basket_list: basket_list)
                        return button_text
                        
                    }
                }
            }
        }
        
        return button_text
    }
    
    private func addComboItem(_ point: [String : Any], _ offer: [String : Any], _ activity: UIViewController, _ point_id: Int, _ comboIndex: String,  _ comboPrice: Double, delivery_pickup_method: String) -> String {
        var button_text = setLocale(name: "INTO_BASKET")
        
        let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
        
        var basket_list = self.getBasketOrderList()
        if basket_list.count == 0 {
            // Добавляем новый заказ
            var new_order = point
            new_order["method"] = delivery_pickup_method
            new_order["method"] = delivery_pickup_method
            var new_offer = offer
            new_offer["count"] = 1
            new_offer["combo_index"] = comboIndex
            new_offer["property_ids"] = offer["property_ids"]
            new_offer["price"] = comboPrice
            
            var items = Array<[String: Any]>()
            items.append(new_offer)
            new_order["items"] = items
            
            button_text = "1 | " + String(format: "%g", new_offer["price"] as! Double) + " " + symbol
            basket_list.append(new_order)
            
//            // AppMetrica - Отправка добавление товара в корзину
//            let point_param = point
//            let offer_param = offer
//            let order_param = new_order
//            GloVar.shared.sendAppMetrica(
//                activity: activity,
//                event_name: "Add offer to basket",
//                point: point_param,
//                offer: offer_param,
//                order: order_param
//            )
//            // Facebook - Отправка добавление товара в корзину
//            GloVar.shared.sendFacebook(
//                activity: activity,
//                event_name: "Add offer to basket",
//                point: point_param,
//                offer: offer_param,
//                order: order_param
//            )
            
            // Пересохраняем список заказов в корзине
            self.saveBasketOrderList(basket_list: basket_list)
            return button_text
        } else {
            for i in 0..<basket_list.count {
                if basket_list[i]["id"] as! Int == point_id {
                    var new_offer = offer
                    new_offer["combo_index"] = comboIndex
                    let items = basket_list[i]["items"] as! Array<[String: Any]>
                    var offer_index = -1
                    
                    if items.count > 0 {
                        for j in 0..<items.count {
                            if items[j]["id"] as! Int == new_offer["id"] as! Int {
//
                                if items[j]["combo_index"] as? String == new_offer["combo_index"] as? String && (new_offer["randomIdentityForCombo"] as? Int == items[j]["randomIdentityForCombo"] as? Int) {
                                    offer_index = j
                                    break
                                }
                            }
                        }
                    }
                    
                    if offer_index < 0 {
//                        //_____________________________________________________________________________________
//                        //Если редактирует в корзине
//                        
//                        if edit_offer_index > 0 {
//                            
//                            var items = basket_list[i]["items"] as! Array<[String: Any]>
//                            var new_offer = items[edit_offer_index]
//                            
//                            new_offer["count"] = (new_offer["count"] as! Int)
//                            new_offer["combo_index"] = comboIndex
//                            new_offer["property_ids"] = offer["property_ids"]
//                            new_offer["price"] = comboPrice
//                            items[edit_offer_index] = new_offer
//                            basket_list[i]["items"] = items
//                            
//                            button_text = setLocale(name: "CLOSE_IT") + " | " + String(new_offer["price"] as! Double) + " " + symbol
//                            
//                            
//                            // Пересохраняем список заказов в корзине
//                            self.saveBasketOrderList(basket_list: basket_list)
//                            
//                            return button_text
//                        }
                        
                        //_____________________________________________________________________________________
                        // Добавляем новый заказ
                        var new_order = basket_list[i]
                        var items = new_order["items"] as! Array<[String: Any]>
                        var new_offer = offer
                        new_offer["count"] = 1
                        new_offer["combo_index"] = comboIndex
                        new_offer["property_ids"] = offer["property_ids"]
                        new_offer["price"] = comboPrice
                        new_offer["randomIdentityForCombo"] = offer["randomIdentityForCombo"]
                        
                        items.append(new_offer)
                        new_order["items"] = items
                        basket_list[i] = new_order
                        
                        button_text = "1 | " + String(format: "%g", new_offer["price"] as! Double) + " " + symbol
                        
                        // Пересохраняем список заказов в корзине
                        self.saveBasketOrderList(basket_list: basket_list)
                        
                        return button_text
                    } else {
                        // Добавляем в уже существующий комбо
                        var new_order = basket_list[i]
                        var items = new_order["items"] as! Array<[String: Any]>
                        var new_offer = items[offer_index]
                        
                        new_offer["count"] = (new_offer["count"] as! Int) + 1
                        new_offer["combo_index"] = comboIndex
                        new_offer["property_ids"] = new_offer["property_ids"]
                        new_offer["price"] = comboPrice
                        new_offer["randomIdentityForCombo"] = new_offer["randomIdentityForCombo"]
                        
                        items[offer_index] = new_offer
                        new_order["items"] = items
                        basket_list[i] = new_order
                        
                        let price = Double((new_offer["count"] as! Int)) * (new_offer["price"] as! Double)
                        button_text = String(new_offer["count"] as! Int) + " | " + String(format: "%0f", price) + " " + symbol
                        
                        // Пересохраняем список заказов в корзине
                        self.saveBasketOrderList(basket_list: basket_list)
                        
                        return button_text
                    }
                    
                    
                }
            }
        }
        return button_text
    }
    
    public func addItemToBasket(
        activity: UIViewController,
        point: [String: Any],
        offer: [String: Any],
        delivery_pickup_method: String = "delivery",
        completion: @escaping (String) -> Void) {
            var button_text = setLocale(name: "INTO_BASKET")
            
            if activity is PointOneLevelCouponViewController {
                button_text = setLocale(name: "BUY_COUPON")
            }
            
            var alert_text = ""
            let point_id = point["id"] as! Int
            if self.checkPointId(point_id: point_id) {
                
                if let variantsType = offer["variants_type"] as? String,
                   variantsType == "combo",
                   let mainProperties = offer["properties"] as? [[String: Any]] {
                    self.calculateCombo(mainProperties: mainProperties, point: point, offer: offer, activity: activity, delivery_pickup_method: delivery_pickup_method) { text in
                        
                        DispatchQueue.main.async {
                            button_text = text
                            completion(button_text)
                        }
                    }
                    
                } else {
                    DispatchQueue.main.async {
                        button_text = self.addItem(point, offer, activity, point_id, delivery_pickup_method: delivery_pickup_method)
                        completion(button_text)
                    }
                }
            } else {
                alert_text = setLocale(name: "ALERT_HAVE_NOT_COMPLETE_ORDER")
                if alert_text != "" {
                    DispatchQueue.main.async(execute: {
                        let alert = UIAlertController(
                            title: setLocale(name: "WARNING"),
                            message: alert_text,
                            preferredStyle: .alert
                        )
                        let clearBasketAction = UIAlertAction(
                            title: setLocale(name: "CLEAR_BASKET"),
                            style: .default,
                            handler: {_ in
                                let order = Order()
                                order.clearBasket()
                            }
                        )
                        let okAction = UIAlertAction(
                            title: "OK",
                            style: .default,
                            handler: nil
                        )
                        alert.addAction(clearBasketAction)
                        alert.addAction(okAction)
                        activity.present(
                            alert,
                            animated: true,
                            completion: {
                                
                            }
                        )
                    })
                }
//                DispatchQueue.main.async {
//                    completion(alert_text)
//                }
            }
            
            
        }
    
    public func addItemToBasketEventVariant(
        activity: UIViewController,
        point: [String: Any],
        offer: [String: Any],
        select_time: String,
        select_date: String,
        time_list: Array<[String: Any]>,
        delivery_pickup_method: String = "delivery"
    ) {
        var alert_text = ""
        let point_id = point["id"] as! Int
        if self.checkPointId(point_id: point_id) {
            
            var basket_list = self.getBasketOrderList()
            if basket_list.count == 0 {
                
                // Добавляем новый заказ
                var new_order = point
                new_order["method"] = "pickup"
                
                var selected_time = [String: Any]()
                selected_time["error"] = true
                if time_list.count > 0 {
                    for i in 0...time_list.count - 1 {
                        if time_list[i]["time"] as! String == select_time {
                            selected_time = time_list[i]
                        }
                    }
                }
                
                var items = Array<[String: Any]>()
                if !selected_time.keys.contains("error") {
                    var selected_variants = selected_time["variants"] as! Array<[String: Any]>
                    if selected_variants.count > 0 {
                        for i in 0...selected_variants.count - 1 {
                            var variant_offer = offer
                            
                            selected_variants[i]["date"] = select_date
                            selected_variants[i]["time"] = select_time
                            
                            variant_offer["variant"] = selected_variants[i]
                            items.append(variant_offer)
                        }
                    }
                }
                
                new_order["items"] = items
                basket_list.append(new_order)
                
//                // AppMetrica - Отправка добавление товара в корзину
//                let point_param = point
//                let offer_param = offer
//                let order_param = new_order
//                GloVar.shared.sendAppMetrica(
//                    activity: activity,
//                    event_name: "Add offer to basket",
//                    point: point_param,
//                    offer: offer_param,
//                    order: order_param
//                )
//                // Facebook - Отправка добавление товара в корзину
//                GloVar.shared.sendFacebook(
//                    activity: activity,
//                    event_name: "Add offer to basket",
//                    point: point_param,
//                    offer: offer_param,
//                    order: order_param
//                )
                
            } else {
                
                // Добавляем товар в существующий заказ
                if basket_list.count > 0 {
                    for i in 0...basket_list.count - 1 {
                        if basket_list[i]["id"] as! Int == point_id {
                            
                            var new_order = basket_list[i]
                            if new_order["method"] as? String == nil {
                                new_order["method"] = delivery_pickup_method
                            }
                            if new_order["method"] as? String == nil {
                                new_order["method"] = delivery_pickup_method
                            }
                            
                            var selected_time = [String: Any]()
                            selected_time["error"] = true
                            if time_list.count > 0 {
                                for i in 0...time_list.count - 1 {
                                    if time_list[i]["time"] as! String == select_time {
                                        selected_time = time_list[i]
                                    }
                                }
                            }
                            
                            var selected_variants = Array<[String: Any]>()
                            if !selected_time.keys.contains("error") {
                                selected_variants = selected_time["variants"] as! Array<[String: Any]>
                            }
                            
                            var items = Array<[String: Any]>()
                            if selected_variants.count > 0 {
                                for j in 0...selected_variants.count - 1 {
                                    var variant_offer = offer
                                    
                                    selected_variants[j]["date"] = select_date
                                    selected_variants[j]["time"] = select_time
                                    
                                    variant_offer["variant"] = selected_variants[j]
                                    items.append(variant_offer)
                                }
                            }
                            
                            new_order["items"] = items
                            basket_list.append(new_order)
                            
                        }
                    }
                }
            }
            // Пересохраняем список заказов в корзине
            self.saveBasketOrderList(basket_list: basket_list)
            
        } else {
            alert_text = setLocale(name: "ALERT_HAVE_NOT_COMPLETE_ORDER")
        }
        
        if alert_text != "" {
            DispatchQueue.main.async(execute: {
                let alert = UIAlertController(
                    title: setLocale(name: "WARNING"),
                    message: alert_text,
                    preferredStyle: .alert
                )
                let clearBasketAction = UIAlertAction(
                    title: setLocale(name: "CLEAR_BASKET"),
                    style: .default,
                    handler: {_ in
                        let order = Order()
                        order.clearBasket()
                    }
                )
                let okAction = UIAlertAction(
                    title: "OK",
                    style: .default,
                    handler: nil
                )
                alert.addAction(clearBasketAction)
                alert.addAction(okAction)
                activity.present(
                    alert,
                    animated: true,
                    completion: {
                        
                    }
                )
            })
        }
    }
    
    public func removeItemFromBasket(
        activity: UIViewController,
        point: [String: Any],
        offer: [String: Any]
    ) -> String {
        var button_text: String = setLocale(name: "INTO_BASKET")
        
        if activity is PointOneLevelCouponViewController {
            button_text = setLocale(name: "BUY_COUPON")
        }
        
        guard let point_id = point["id"] as? Int else {
            return button_text
        }
        
        var resultIndex = ""
        
        if checkPointId(point_id: point_id) {
            if let mainProperties: [[String : Any]] = offer["properties"] as? [[String: Any]] {
                let selectedItemsIds: [Int] = mainProperties.compactMap { property in
                    (property["items"] as? [[String: Any]])?
                        .filter { $0["status"] as? String == "selected" }
                        .compactMap { $0["id"] as? Int }
                }.flatMap { $0 }.enumerated().sorted { $0.element < $1.element }.map { $0.element }
                
                resultIndex = selectedItemsIds.map { "\($0)" }.joined(separator: "")
            }
            var basket_list = self.getBasketOrderList()
            if basket_list.count > 0 {
                
                for i in 0..<basket_list.count {
                    guard let basketPointId = basket_list[i]["id"] as? Int else {
                        continue
                    }
                    
                    if basketPointId == point_id {
                        
                        var items = basket_list[i]["items"] as! Array<[String: Any]>
                        if items.count > 0 {
                            
                            for d in 0..<items.count {
                                let j = min(d, items.count - 1)
                                guard let itemId = items[j]["id"] as? Int else {
                                    continue
                                }
                                
                                if itemId == offer["id"] as? Int {
                                    if items[j]["count"] as? Int == 1 {
                                        // Удаляем позицию заказа
                                        if offer["variants_type"] as? String == "combo" {
                                            if resultIndex == (items[j]["combo_index"] as? String ?? "2") && items[j]["randomIdentityForCombo"] as? Int == offer["randomIdentityForCombo"] as? Int {
                                                items.remove(at: j)
                                            }
                                        } else {
                                            items.remove(at: j)
                                        }
                                        
                                        basket_list[i]["items"] = items
                                        button_text = setLocale(name: "INTO_BASKET")
                                        if activity is PointOneLevelCouponViewController {
                                            button_text = setLocale(name: "BUY_COUPON")
                                        }
                                        
                                        // Удаляем заказ
                                        if items.count == 0 {
                                            if offer["variants_type"] as? String == "combo" {
                                                basket_list.remove(at: i)
                                            } else {
                                                basket_list.remove(at: i)
                                                break
                                            }
                                        }
                                    } else {
                                        if offer["variants_type"] as? String == "combo" {
                                            if resultIndex == (items[j]["combo_index"] as? String ?? "2") && items[j]["randomIdentityForCombo"] as? Int == offer["randomIdentityForCombo"] as? Int {
                                                // Уменьшаем количество товара из заказа
                                                var new_order = basket_list[i]
                                                var items = new_order["items"] as! Array<[String: Any]>
                                                var new_offer = items[j]
                                                new_offer["count"] = new_offer["count"] as! Int - 1
                                                items[j] = new_offer
                                                new_order["items"] = items
                                                let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
                                                button_text = String(new_offer["count"] as! Int) + " | " + String(format: "%0f",  (Double(new_offer["count"] as! Int) * (new_offer["price"] as! Double))) + " " + symbol
                                                basket_list[i] = new_order
                                                break
                                            }
                                        } else {
                                            // Уменьшаем количество товара из заказа
                                            var new_order = basket_list[i]
                                            var items = new_order["items"] as! Array<[String: Any]>
                                            var new_offer = items[j]
                                            new_offer["count"] = new_offer["count"] as! Int - 1
                                            items[j] = new_offer
                                            new_order["items"] = items
                                            let symbol = GloVar.shared.SETTINGS["currency_symbol"] as! String
                                            button_text = String(new_offer["count"] as! Int) + " | " + String(format: "%0f", new_offer["price"] as! Double) + " " + symbol
                                            basket_list[i] = new_order
                                            break
                                        }
                                    }
                                }
                            }
                            
                            break
                        }
                    }
                }
                // Пересохраняем список заказов в корзине
                self.saveBasketOrderList(basket_list: basket_list)
            }
        }
        
        return button_text
    }
    
    public func sendPrepareOrderToServer (
        activity: UIViewController,
        params: Any,
        success: @escaping ([String: Any]) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: self.getOrderRequestUrl() + "/prepare",
            req_type: "POST",
            req: params,
            headers: server.createDefaultHeaders(bearer: true),
            result: { response in
                let answer = response!["answer"] as! String
                let err = response!["error"] as! String
                let result = response!["result"] as! [String: Any]
                
                if answer == "ok" {
                    
                    // Проводятся технические работы
                    let server = result["server"] as! [String: Any]
                    if server["active"] as! Bool == false {
                        
                        if activity is LaunchViewController {
                            let vc = activity.storyboard?.instantiateViewController(withIdentifier: "UnderConstructionVC") as! UnderConstructionViewController
                            activity.present(vc, animated: true, completion: nil)
                        } else {
                            activity.dismiss(animated: true, completion: {
                                let vc = activity.storyboard?.instantiateViewController(withIdentifier: "UnderConstructionVC") as! UnderConstructionViewController
                                activity.present(vc, animated: true, completion: nil)
                            })
                        }
                        
                        return
                    }
                    
                    // Проверяем статус ответа
                    let status = result["status"] as! String
                    if status == "ok" {
                        
                        let data = result["data"] as! [String: Any]
                        
                        success(data)
                        
                    } else {
                        let alert_text = GloVar.shared.getErrorAnswer(error: err, answer: object_to_json_str(from: result)!)
                        
                        error(alert_text)
                    }
                } else {
                    let alert_text = GloVar.shared.getErrorAnswer(error: err, answer: object_to_json_str(from: result)!)
                    
                    error(alert_text)
                }
            }
        )
    }
    
    public func sendCheckPromoOrderToServer (
        activity: UIViewController,
        params: Any,
        success: @escaping ([String: Any]) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: self.getOrderRequestUrl() + "/promo",
            req_type: "POST",
            req: params,
            headers: server.createDefaultHeaders(bearer: true),
            result: { response in
                let answer = response!["answer"] as! String
                let err = response!["error"] as! String
                let result = response!["result"] as! [String: Any]
                
                if answer == "ok" {
                    
                    // Проводятся технические работы
                    let server = result["server"] as! [String: Any]
                    if server["active"] as! Bool == false {
                        
                        if activity is LaunchViewController {
                            let vc = activity.storyboard?.instantiateViewController(withIdentifier: "UnderConstructionVC") as! UnderConstructionViewController
                            activity.present(vc, animated: true, completion: nil)
                        } else {
                            activity.dismiss(animated: true, completion: {
                                let vc = activity.storyboard?.instantiateViewController(withIdentifier: "UnderConstructionVC") as! UnderConstructionViewController
                                activity.present(vc, animated: true, completion: nil)
                            })
                        }
                        
                        return
                    }
                    
                    // Проверяем статус ответа
                    let status = result["status"] as! String
                    if status == "ok" {
                        
                        let data = result["data"] as! [String: Any]
                        
                        success(data)
                        
                    } else {
                        let alert_text = GloVar.shared.getErrorAnswer(error: err, answer: object_to_json_str(from: result)!)
                        
                        error(alert_text)
                    }
                } else {
                    let alert_text = GloVar.shared.getErrorAnswer(error: err, answer: object_to_json_str(from: result)!)
                    
                    error(alert_text)
                }
            }
        )
    }
    
    public func sendNewOrderToServer (
        activity: UIViewController,
        params: Any,
        success: @escaping ([String: Any]) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: self.getOrderRequestUrl(),
            req_type: "POST",
            req: params,
            headers: server.createDefaultHeaders(bearer: true),
            result: { response in
                let answer = response!["answer"] as! String
                let err = response!["error"] as! String
                let result = response!["result"] as! [String: Any]
                
                if answer == "ok" {
                    
                    // Проводятся технические работы
                    let server = result["server"] as! [String: Any]
                    if server["active"] as! Bool == false {
                        
                        if activity is LaunchViewController {
                            let vc = activity.storyboard?.instantiateViewController(withIdentifier: "UnderConstructionVC") as! UnderConstructionViewController
                            activity.present(vc, animated: true, completion: nil)
                        } else {
                            activity.dismiss(animated: true, completion: {
                                let vc = activity.storyboard?.instantiateViewController(withIdentifier: "UnderConstructionVC") as! UnderConstructionViewController
                                activity.present(vc, animated: true, completion: nil)
                            })
                        }
                        
                        return
                    }
                    
                    // Проверяем статус ответа
                    let status = result["status"] as! String
                    if status == "ok" {
                        
                        let data = result["data"] as! [String: Any]
                        
                        success(data)
                        
                    } else {
                        let alert_text = GloVar.shared.getErrorAnswer(error: err, answer: object_to_json_str(from: result)!)
                        
                        error(alert_text)
                    }
                } else {
                    let alert_text = GloVar.shared.getErrorAnswer(error: err, answer: object_to_json_str(from: result)!)
                    
                    error(alert_text)
                }
            }
        )
    }

    private func getBoolValue(from dict: [String: Any], key: String) -> Bool? {
        if let val = dict[key] as? Bool {
            return val
        }
        if let val = dict[key] as? Int {
            return val != 0
        }
        if let val = dict[key] as? Double {
            return val != 0.0
        }
        if let val = dict[key] as? String {
            let lower = val.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
            return lower == "true" || lower == "1" || lower == "yes"
        }
        return nil
    }

    public func isBasketCompatible(with method: String) -> Bool {
        let basket_list = self.getBasketOrderList()
        if basket_list.count > 0 {
            for order in basket_list {
                if let items = order["items"] as? [Any] {
                    for itemObj in items {
                        if let item = itemObj as? [String: Any] {
                            if method == "delivery" {
                                let hasDelivery = getBoolValue(from: item, key: "has_delivery")
                                let hasPickup = getBoolValue(from: item, key: "has_pickup")
                                
                                var isCompatible = true
                                if let hd = hasDelivery {
                                    isCompatible = hd
                                } else if hasPickup != nil {
                                    isCompatible = false
                                }
                                
                                if !isCompatible {
                                    return false
                                }
                            } else if method == "pickup" {
                                let hasDelivery = getBoolValue(from: item, key: "has_delivery")
                                let hasPickup = getBoolValue(from: item, key: "has_pickup")
                                
                                var isCompatible = true
                                if let hp = hasPickup {
                                    isCompatible = hp
                                } else if hasDelivery != nil {
                                    isCompatible = false
                                }
                                
                                if !isCompatible {
                                    return false
                                }
                            }
                        }
                    }
                }
            }
        }
        return true
    }

    public func checkBasketDeliveryMethod(
        activity: UIViewController,
        delivery_pickup_method: String,
        onSuccess: @escaping () -> Void
    ) {
        let basket_list = self.getBasketOrderList()
        if basket_list.count > 0 {
            let basket_delivery_pickup_method = (basket_list[0]["method"] as? String) ?? "delivery"
            if basket_delivery_pickup_method != delivery_pickup_method {
                if self.isBasketCompatible(with: delivery_pickup_method) {
                    var mutable_basket = basket_list
                    for i in 0...mutable_basket.count - 1 {
                        mutable_basket[i]["method"] = delivery_pickup_method
                    }
                    self.saveBasketOrderList(basket_list: mutable_basket)
                    
                    if let oneVC = activity as? PointOneLevelViewController {
                        oneVC.refreshBasketLine()
                        oneVC.refreshOffreListFromBasket()
                        oneVC.refreshAll()
                    } else if let twoVC = activity as? PointTwoLevelViewController {
                        twoVC.refreshBasketLine()
                        twoVC.refreshOffreListFromBasket()
                        twoVC.refreshAll()
                    } else if let childVC = activity as? PointTwoLevelChildrenViewController {
                        childVC.refreshBasketLine()
                        childVC.refreshOffreListFromBasket()
                        childVC.refreshAll()
                    }
                    onSuccess()
                    return
                }
                
                let alert_text = setLocale(name: "ALERT_HAVE_NOT_COMPLETE_ORDER")
                DispatchQueue.main.async(execute: {
                    let alert = UIAlertController(
                        title: setLocale(name: "WARNING"),
                        message: alert_text,
                        preferredStyle: .alert
                    )
                    let clearBasketAction = UIAlertAction(
                        title: setLocale(name: "CLEAR_BASKET"),
                        style: .default,
                        handler: { _ in
                            let order = Order()
                            order.clearBasket()
                            if let oneVC = activity as? PointOneLevelViewController {
                                oneVC.refreshBasketLine()
                                oneVC.refreshOffreListFromBasket()
                                oneVC.refreshAll()
                            } else if let twoVC = activity as? PointTwoLevelViewController {
                                twoVC.refreshBasketLine()
                                twoVC.refreshOffreListFromBasket()
                                twoVC.refreshAll()
                            } else if let childVC = activity as? PointTwoLevelChildrenViewController {
                                childVC.refreshBasketLine()
                                childVC.refreshOffreListFromBasket()
                                childVC.refreshAll()
                            } else if let couponVC = activity as? PointOneLevelCouponViewController {
                                couponVC.refreshAll()
                            }
                            onSuccess()
                        }
                    )
                    let okAction = UIAlertAction(
                        title: "OK",
                        style: .default,
                        handler: nil
                    )
                    alert.addAction(clearBasketAction)
                    alert.addAction(okAction)
                    activity.present(
                        alert,
                        animated: true,
                        completion: nil
                    )
                })
                return
            }
        }
        onSuccess()
    }
}
