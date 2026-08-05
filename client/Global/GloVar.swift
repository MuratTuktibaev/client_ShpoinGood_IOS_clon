//
//  GloVar.swift
//  client
//
//  Created by Nurlan Baimbetov on 02.05.2022.
//

import UIKit
import AVFoundation
import CoreLocation
import SwiftKeychainWrapper
//import YandexMobileMetrica
import FBSDKCoreKit

class GloVar {
    static let shared = GloVar()
    
    private init() {
    }
    
    //var launchVC: LaunchViewController?
    //var open_main_form = false
    var main_frame: CGRect?

    var current_main_menu = ""

    // Признак отладки
    var IS_DEBUG = true
    
    //Мурат айди города
    var city_id = 0
    var link_about_city = ""
    var call_phone = ""

    // Сервер на техническом обслуживании
    var NOW_UNDER_CONSTRUCTION = false

    // Мои последние координаты
    var MY_LAT = 0.0
    var MY_LNG = 0.0
    
    var current_bottom_sheet_height: CGFloat = 320

    // Настройки приложения
    var SETTINGS = [String: Any]()

    // Признак перехода на главную из корзины
    var go_to_main_from_basket = false

    // Недвижимость
    var estate_current_main_menu = ""
    var realty_current_main_menu = ""
    var SETTINGS_ESTATE = [String: Any]()
    var estate_back_active = false
    var go_to_estate_main_from_booking = false
    var rent_out_item_after_complete: Int?
    var estate_filter_selected_city_id: Int?

    //var CUR_LANG = ""
    public func getCurrentLocale() -> String {
        return KeychainWrapper.standard.string(forKey: PREF_LOCALE) ?? DEFAULT_LOCALE
    }
    
    public func setCurrentLocale(locale: String) {
        KeychainWrapper.standard.set(locale, forKey: PREF_LOCALE)
    }

    // Недвижимость (начало)
    public func getCurrentEstateLocale() -> String {
        //return KeychainWrapper.standard.string(forKey: PREF_ESTATE_LOCALE) ?? DEFAULT_LOCALE
        return DEFAULT_LOCALE
    }
    
    public func setCurrentEstateLocale(locale: String) {
        KeychainWrapper.standard.set(locale, forKey: PREF_ESTATE_LOCALE)
    }
    // Недвижимость (конец)

    var CUR_ACTIVITY = ""
    
    // Работа с преференцами
    public func setPref(key: String, value: String) {
        KeychainWrapper.standard.set(value, forKey: key)
    }
    
    public func getPref(key: String, def: String) -> String {
        return KeychainWrapper.standard.string(forKey: key) ?? def
    }
    
    var NOTIFICATION_BODY: [String: Any]? = nil
    
    weak var FOREGROUND_VC: UIViewController? = nil
    
    public func delay(_ delay:Double, closure:@escaping ()->()) {
        DispatchQueue.main.asyncAfter(
            deadline: DispatchTime.now() + Double(Int64(delay * Double(NSEC_PER_SEC))) / Double(NSEC_PER_SEC), execute: closure)
    }
    
    public func getErrorAnswer(error: String, answer: String) -> String {
        var result: String = ""
        switch (error) {
        case "wrong_version":
            result = "Wrong version"
            break
        case "can't to deliver":
            result = setLocale(name: "ALERT_SMS_PHONE_NO_DELIVER")
            break
        case "":
            if IS_DEBUG {
                result = answer
            } else {
                var err = ""
                do {
                    let err_obj = try json_str_to_object(string: answer)
                    err = err_obj["error"] as! String
                } catch {
                    err = answer
                }
                
                result = err
            }
            break
        default:
            if IS_DEBUG {
                result = setLocale(name: "ALERT_ANONIMOUS_ANSWER") + ": " + error + "\n--------------------------------\n" + answer
            } else {
                result = error
            }
            break
        }
        
        return result
    }
    
    // **********************
    // AppMetrica - НАЧАЛО
    // **********************
    func sendAppMetrica(
        activity: UIViewController,
        event_name: String,
        point: [String: Any],
        offer: [String: Any],
        order: [String: Any]
    ) {
        let profile = Profile()
        if profile.getCabinetToken() != "" {
            profile.getProfilePersonalDataFromServer(
                activity: activity,
                params: "",
                success: {personal_data in
                    let eventParameters = self.getSendingParamsAppMetrica(
                        event_name: event_name,
                        point: point,
                        offer: offer,
                        personal_data: personal_data,
                        order: order
                    )
                    self.sendMetricaEvent(event_name: event_name, parameters: eventParameters)
                },
                error: {error in
                    let personal_data = [
                        "first_name": "",
                        "phone": "",
                        "email": ""
                    ] as! [String: Any]
                    let eventParameters = self.getSendingParamsAppMetrica(
                        event_name: event_name,
                        point: point,
                        offer: offer,
                        personal_data: personal_data,
                        order: order
                    )
                    self.sendMetricaEvent(event_name: event_name, parameters: eventParameters)
                }
            )
        } else {
            let personal_data = [
                "first_name": "",
                "phone": "",
                "email": ""
            ] as! [String: Any]
            let eventParameters = self.getSendingParamsAppMetrica(
                event_name: event_name,
                point: point,
                offer: offer,
                personal_data: personal_data,
                order: order
            )
            self.sendMetricaEvent(event_name: event_name, parameters: eventParameters)
        }
    }
    
    func getSendingParamsAppMetrica(
        event_name: String,
        point: [String: Any],
        offer: [String: Any],
        personal_data: [String: Any],
        order: [String: Any]
    ) -> [AnyHashable: Any] {
        var event = [AnyHashable: Any]()
        
        let first_name = personal_data["first_name"] is NSNull ? "" : personal_data["first_name"] as! String
        let phone = personal_data["phone"] is NSNull ? "" : personal_data["phone"] as! String
        let email = personal_data["email"] is NSNull ? "" : personal_data["email"] as! String
        
        let dt_str = getFormatStringFromDate(date: Date(), format_string: "dd.MM.yyyy HH:mm:ss")
        let device = Device()
        
        switch event_name {
        case "Install":
            event["dt"] = dt_str
            break
        case "Show point":
            event["country_id"] = (point["country"] as! [String: Any])["id"] as! Int
            event["country_name"] = (point["country"] as! [String: Any])["name"] as! String
            event["city_id"] = (point["city"] as! [String: Any])["id"] as! Int
            event["city_name"] = (point["city"] as! [String: Any])["name"] as! String
            event["point_id"] = point["id"] as! Int
            event["point_name"] = point["name"] as! String
            
            event["first_name"] = first_name
            event["phone"] = phone
            event["email"] = email
            
//            event["device_id"] = device.getDeviceId()
            event["dt"] = dt_str
            break
        case "Show offer":
            event["country_id"] = (point["country"] as! [String: Any])["id"] as! Int
            event["country_name"] = (point["country"] as! [String: Any])["name"] as! String
            event["city_id"] = (point["city"] as! [String: Any])["id"] as! Int
            event["city_name"] = (point["city"] as! [String: Any])["name"] as! String
            event["point_id"] = point["id"] as! Int
            event["point_name"] = point["name"] as! String
            
            event["offer_id"] = offer["id"] as! Int
            event["offer_name"] = offer["name"] as! String
            event["property_ids"] = offer["property_ids"] as? [Int]
            event["first_name"] = first_name
            event["phone"] = phone
            event["email"] = email
            
//            event["device_id"] = device.getDeviceId()
            event["dt"] = dt_str
            break
        case "Add offer to basket":
            event["country_id"] = (point["country"] as! [String: Any])["id"] as! Int
            event["country_name"] = (point["country"] as! [String: Any])["name"] as! String
            event["city_id"] = (point["city"] as! [String: Any])["id"] as! Int
            event["city_name"] = (point["city"] as! [String: Any])["name"] as! String
            event["point_id"] = point["id"] as! Int
            event["point_name"] = point["name"] as! String
            
            event["offer_id"] = offer["id"] as! Int
            event["offer_name"] = offer["name"] as! String
            event["property_ids"] = offer["property_ids"] as? [Int]
            event["first_name"] = first_name
            event["phone"] = phone
            event["email"] = email
            
//            event["device_id"] = device.getDeviceId()
            event["dt"] = dt_str
            break
        case "Placing basket order":
            event["country_id"] = (order["country"] as! [String: Any])["id"] as! Int
            event["country_name"] = (order["country"] as! [String: Any])["name"] as! String
            event["city_id"] = (order["city"] as! [String: Any])["id"] as! Int
            event["city_name"] = (order["city"] as! [String: Any])["name"] as! String
            event["point_id"] = order["id"] as! Int
            event["point_name"] = order["name"] as! String
            
            event["first_name"] = first_name
            event["phone"] = phone
            event["email"] = email
            
//            event["device_id"] = device.getDeviceId()
            event["dt"] = dt_str
            break
        case "Finish basket order":
            event["country_id"] = (point["country"] as! [String: Any])["id"] as! Int
            event["country_name"] = (point["country"] as! [String: Any])["name"] as! String
            event["city_id"] = (point["city"] as! [String: Any])["id"] as! Int
            event["city_name"] = (point["city"] as! [String: Any])["name"] as! String
            event["point_id"] = point["id"] as! Int
            event["point_name"] = point["name"] as! String
            
            event["payment_id"] = point["payment_id"] as! String
            
            event["first_name"] = first_name
            event["phone"] = phone
            event["email"] = email
            
//            event["device_id"] = device.getDeviceId()
            event["dt"] = dt_str
            break
        case "Rating order":
            event["country_id"] = (order["country"] as! [String: Any])["id"] as! Int
            event["country_name"] = (order["country"] as! [String: Any])["name"] as! String
            event["city_id"] = (order["city"] as! [String: Any])["id"] as! Int
            event["city_name"] = (order["city"] as! [String: Any])["name"] as! String
            event["point_id"] = (order["point"] as! [String: Any])["id"] as! Int
            event["point_name"] = (order["point"] as! [String: Any])["name"] as! String
            
            event["order_id"] = order["id"] as! Int
            event["order_number"] = order["number"] as! Int
            event["order_date"] = order["date"] as! String
            event["order_rate"] = order["rate"] as! Int

            event["first_name"] = first_name
            event["phone"] = phone
            event["email"] = email
            
//            event["device_id"] = device.getDeviceId()
            event["dt"] = dt_str
            break
        default:
            break
        }
        
        return event
    }
    
    func sendMetricaEvent(
        event_name: String,
        parameters: [AnyHashable: Any]
    ) {
//        YMMYandexMetrica.reportEvent(
//            event_name,
//            parameters: parameters,
//            onFailure: { (error) in
//                print("DID FAIL REPORT EVENT: %@", event_name)
//                print("REPORT ERROR: %@", error.localizedDescription)
//            }
//        )
    }
    // **********************
    // AppMetrica - КОНЕЦ
    // **********************

    // **********************
    // FaceBook - НАЧАЛО
    // **********************
    // Facebook
    // https://youtu.be/e4PS5JEDk-o
    // https://youtu.be/vKX8TheLGr0
    
    // https://medium.com/%E5%BD%BC%E5%BE%97%E6%BD%98%E7%9A%84-swift-ios-app-%E9%96%8B%E7%99%BC%E6%95%99%E5%AE%A4/fb-sdk-show-target-fbsdksharekit-has-invalid-header-layout-umbrella-header-found-at-error-msg-7b108593efca
    // https://github.com/facebook/facebook-ios-sdk

    func sendFacebook(
        activity: UIViewController,
        event_name: String,
        point: [String: Any],
        offer: [String: Any],
        order: [String: Any]
    ) {
        let profile = Profile()
        if profile.getCabinetToken() != "" {
            profile.getProfilePersonalDataFromServer(
                activity: activity,
                params: "",
                success: {personal_data in
                    let eventParameters = self.getSendingParamsFacebook(
                        event_name: event_name,
                        point: point,
                        offer: offer,
                        personal_data: personal_data,
                        order: order
                    )
                    self.sendFacebookEvent(
                        event_name: event_name,
                        parameters: eventParameters,
                        point: point,
                        offer: offer,
                        personal_data: personal_data,
                        order: order
                    )
                },
                error: {error in
                    let personal_data = [
                        "first_name": "",
                        "phone": "",
                        "email": ""
                    ] as! [String: Any]
                    let eventParameters = self.getSendingParamsFacebook(
                        event_name: event_name,
                        point: point,
                        offer: offer,
                        personal_data: personal_data,
                        order: order
                    )
                    self.sendFacebookEvent(
                        event_name: event_name,
                        parameters: eventParameters,
                        point: point,
                        offer: offer,
                        personal_data: personal_data,
                        order: order
                    )
                }
            )
        } else {
            let personal_data = [
                "first_name": "",
                "phone": "",
                "email": ""
            ] as! [String: Any]
            let eventParameters = self.getSendingParamsFacebook(
                event_name: event_name,
                point: point,
                offer: offer,
                personal_data: personal_data,
                order: order
            )
            self.sendFacebookEvent(
                event_name: event_name,
                parameters: eventParameters,
                point: point,
                offer: offer,
                personal_data: personal_data,
                order: order
            )
        }
    }
    
    func getSendingParamsFacebook(
        event_name: String,
        point: [String: Any],
        offer: [String: Any],
        personal_data: [String: Any],
        order: [String: Any]
    ) -> [AppEvents.ParameterName: Any] {
        var event = [AppEvents.ParameterName: Any]()
        
        let first_name = personal_data["first_name"] is NSNull ? "" : personal_data["first_name"] as! String
        let phone = personal_data["phone"] is NSNull ? "" : personal_data["phone"] as! String
        let email = personal_data["email"] is NSNull ? "" : personal_data["email"] as! String
        
        let dt_str = getFormatStringFromDate(date: Date(), format_string: "dd.MM.yyyy HH:mm:ss")
        let device = Device()
        
        event[.eventName] = event_name
        event[.init("platform")] = "ios"
        event[.init("dt")] = dt_str
        
        switch event_name {
        case "Install":
            
            event[.init("dt")] = dt_str
            break
        case "Show point":
            event[.init("country_id")] = (point["country"] as! [String: Any])["id"] as! Int
            event[.init("country_name")] = (point["country"] as! [String: Any])["name"] as! String
            event[.init("city_id")] = (point["city"] as! [String: Any])["id"] as! Int
            event[.init("city_name")] = (point["city"] as! [String: Any])["name"] as! String
            event[.init("point_id")] = point["id"] as! Int
            event[.init("point_name")] = point["name"] as! String
            
            event[.init("first_name")] = first_name
            event[.init("phone")] = phone
            event[.init("email")] = email
            
//            event["device_id"] = device.getDeviceId()
            break
        case "Show offer":
            
            event[.init("country_id")] = (point["country"] as! [String: Any])["id"] as! Int
            event[.init("country_name")] = (point["country"] as! [String: Any])["name"] as! String
            event[.init("city_id")] = (point["city"] as! [String: Any])["id"] as! Int
            event[.init("city_name")] = (point["city"] as! [String: Any])["name"] as! String
            event[.init("point_id")] = point["id"] as! Int
            event[.init("point_name")] = point["name"] as! String
            
            event[.init("offer_id")] = offer["id"] as! Int
            event[.init("offer_name")] = offer["name"] as! String
            event[.init("property_ids")] = offer["property_ids"] as? [Int]
            event[.init("first_name")] = first_name
            event[.init("phone")] = phone
            event[.init("email")] = email
            
//            event["device_id"] = device.getDeviceId()
            break
        case "Add offer to basket":
            
            event[.init("country_id")] = (point["country"] as! [String: Any])["id"] as! Int
            event[.init("country_name")] = (point["country"] as! [String: Any])["name"] as! String
            event[.init("city_id")] = (point["city"] as! [String: Any])["id"] as! Int
            event[.init("city_name")] = (point["city"] as! [String: Any])["name"] as! String
            event[.init("point_id")] = point["id"] as! Int
            event[.init("point_name")] = point["name"] as! String
            
            event[.init("offer_id")] = offer["id"] as! Int
            event[.init("offer_name")] = offer["name"] as! String
            event[.init("property_ids")] = offer["property_ids"] as? [Int]
            event[.init("first_name")] = first_name
            event[.init("phone")] = phone
            event[.init("email")] = email
            
//            event["device_id"] = device.getDeviceId()
            break
        case "Placing basket order":
            event[.init("country_id")] = (order["country"] as! [String: Any])["id"] as! Int
            event[.init("country_name")] = (order["country"] as! [String: Any])["name"] as! String
            event[.init("city_id")] = (order["city"] as! [String: Any])["id"] as! Int
            event[.init("city_name")] = (order["city"] as! [String: Any])["name"] as! String
            event[.init("point_id")] = order["id"] as! Int
            event[.init("point_name")] = order["name"] as! String
            
            event[.init("first_name")] = first_name
            event[.init("phone")] = phone
            event[.init("email")] = email
            
//            event["device_id"] = device.getDeviceId()
            break
        case "Finish basket order":
            event[.init("country_id")] = (point["country"] as! [String: Any])["id"] as! Int
            event[.init("country_name")] = (point["country"] as! [String: Any])["name"] as! String
            event[.init("city_id")] = (point["city"] as! [String: Any])["id"] as! Int
            event[.init("city_name")] = (point["city"] as! [String: Any])["name"] as! String
            event[.init("point_id")] = point["id"] as! Int
            event[.init("point_name")] = point["name"] as! String
            
            event[.init("payment_id")] = point["payment_id"] as! String
            event[.init("total_cost")] = point["value_to_parameters"] as! Double

            event[.init("first_name")] = first_name
            event[.init("phone")] = phone
            event[.init("email")] = email
            
//            event["device_id"] = device.getDeviceId()
            break
        case "Rating order":
            
            event[.init("country_id")] = (order["country"] as! [String: Any])["id"] as! Int
            event[.init("country_name")] = (order["country"] as! [String: Any])["name"] as! String
            event[.init("city_id")] = (order["city"] as! [String: Any])["id"] as! Int
            event[.init("city_name")] = (order["city"] as! [String: Any])["name"] as! String
            event[.init("point_id")] = (order["point"] as! [String: Any])["id"] as! Int
            event[.init("point_name")] = (order["point"] as! [String: Any])["name"] as! String
            
            event[.init("order_id")] = order["id"] as! Int
            event[.init("order_number")] = order["number"] as! Int
            event[.init("order_date")] = order["date"] as! String
            event[.init("order_rate")] = order["rate"] as! Int

            event[.init("first_name")] = first_name
            event[.init("phone")] = phone
            event[.init("email")] = email
            
//            event["device_id"] = device.getDeviceId()
            break
        default:
            break
        }
        
        return event
    }
    
    func sendFacebookEvent(
        event_name: String,
        parameters: [AppEvents.ParameterName: Any],
        point: [String: Any],
        offer: [String: Any],
        personal_data: [String: Any],
        order: [String: Any]
    ) {
        switch event_name {
        //case "Install":
        //    AppEvents.logEvent(FBSDKAppEventName., parameters: parameters)
        //    break
        case "Show point":
            AppEvents.shared.logEvent(.viewedContent, parameters: parameters)
            break
        case "Show offer":
            AppEvents.shared.logEvent(.viewedContent, parameters: parameters)
            break
        case "Add offer to basket":
            AppEvents.shared.logEvent(.addedToCart, parameters: parameters)
            break
        case "Placing basket order":
            AppEvents.shared.logEvent(.initiatedCheckout, parameters: parameters)
            break
        case "Finish basket order":
            let cur = SETTINGS["currency_code"] as! String
            let value = order["value_to_parameters"] as! Double
            AppEvents.shared.logPurchase(amount: value, currency: cur, parameters: parameters)
            //AppEvents.logEvent(.purchased, parameters: parameters)
            break
        case "Rating order":
            AppEvents.shared.logEvent(.rated, parameters: parameters)
            break
        default:
            break
        }
        // AppEvents.logEvent(.customizeProduct, parameters: parameters)
        
    }
    // **********************
    // FaceBook - КОНЕЦ
    // **********************
}
