//
//  Constants.swift
//  client
//
//  Created by Nurlan Baimbetov on 02.05.2022.
//

import UIKit
import AVFoundation
import CoreLocation
import ObjectiveC
//import CryptoSwift

// ***********************
// ОБЪЕКТЫ СИСТЕМЫ
// ***********************
let PLATFORM = "ios"
let DEFAULT_LOCALE = "ru"

// URL сервера по умолчанию
//let DEFAULT_COUNTRY_URL = "https://demo-api.yaberry.shop"
let DEFAULT_COUNTRY_URL = "https://api.shopingud.ru"
// https://kz-api.yaberry.shop
// https://demo-api.yaberry.shop

let HTTP_PORT = 80
let HTTPS_PORT = 443

// Ключи для шифрации от приложения IOS
let ios_k = "YdWYVlnYhomhtprJ"
let ios_v = "DOxAjZaR2kKoE7Pi"

let APP_BUNDLE:String = "shop.yaberry.client"
let BUNDLE_VER = Bundle.main.infoDictionary!["CFBundleVersion"] as? String
let APP_VERSION = (Bundle.main.infoDictionary!["CFBundleShortVersionString"] as? String)!
let FULL_APP_VERSION = APP_VERSION + "." + BUNDLE_VER!

// Broadcast
let BROADCAST_OPEN_PROFILE_PERSONAL_PAGE: String = APP_BUNDLE + "_BROADCAST_OPEN_PROFILE_PERSONAL_PAGE"
let BROADCAST_FROM_ACTIVITY: String = APP_BUNDLE + "_BROADCAST_FROM_ACTIVITY"
let BROADCAST_CLOSE_ACTIVITY: String = APP_BUNDLE + "_BROADCAST_CLOSE_ACTIVITY"
let BROADCAST_CLOSE_CABINET: String = APP_BUNDLE + "_BROADCAST_CLOSE_CABINET"
let BROADCAST_CHANGE_LANGUAGE: String = APP_BUNDLE + "_BROADCAST_CHANGE_LANGUAGE"

let BROADCAST_OPEN_MAIN_PAGE: String = APP_BUNDLE + "_BROADCAST_OPEN_MAIN_PAGE"
let BROADCAST_OPEN_WELCOME_PAGE: String = APP_BUNDLE + "_BROADCAST_OPEN_WELCOME_PAGE"
let BROADCAST_REFRESH_MAIN_PAGE: String = APP_BUNDLE + "_BROADCAST_REFRESH_MAIN_PAGE"
let BROADCAST_REFRESH_PROFILE_NEW_ADDRESS_FIELD: String = APP_BUNDLE + "_BROADCAST_REFRESH_PROFILE_NEW_ADDRESS_FIELD"
let BROADCAST_REFRESH_PROFILE_PAGE: String = APP_BUNDLE + "_BROADCAST_REFRESH_PROFILE_PAGE"
let BROADCAST_CLOSE_MAIN_PAGE: String = APP_BUNDLE + "_BROADCAST_CLOSE_MAIN_PAGE"
let BROADCAST_CLOSE_SECTION_PAGE: String = APP_BUNDLE + "_BROADCAST_CLOSE_SECTION_PAGE"
let BROADCAST_CLOSE_BASKET_PAGE: String = APP_BUNDLE + "_BROADCAST_CLOSE_BASKET_PAGE"
let BROADCAST_CLOSE_FAVORITE_PAGE: String = APP_BUNDLE + "_BROADCAST_CLOSE_FAVORITE_PAGE"
let BROADCAST_CLOSE_PROFILE_PAGE: String = APP_BUNDLE + "_BROADCAST_CLOSE_PROFILE_PAGE"
let BROADCAST_PROFILE_MY_ORDER_UPDATE_TABS: String = APP_BUNDLE + "_BROADCAST_PROFILE_MY_ORDER_UPDATE_TABS"
let BROADCAST_TO_RENT_MY_BOOKING_UPDATE_TABS: String = APP_BUNDLE + "_BROADCAST_TO_RENT_MY_BOOKING_UPDATE_TABS"
let BROADCAST_OPEN_SURVEY_SUCCESS_PAGE: String = APP_BUNDLE + "_BROADCAST_OPEN_SURVEY_SUCCESS_PAGE"

let SHOW_NOTIFICATION = APP_BUNDLE + "_SHOW_NOTIFICATION"
let NOTIFICATION_RESULT = APP_BUNDLE + "_NOTIFICATION_RESULT"

// Предустановленные значения
let PREF_CABINET_TOKEN = "cabinet_token"
let PREF_USER_ID = "user_id"
let PREF_DEVICE_ID = "device_id"
let PREF_DEVICE_CABINET_ID = "device_cabinet_id"
let PREF_DEVICE_ID_IS_NEW = "device_id_is_new"
let PREF_STORIES_IS_NEW = "stories_is_new"

let PREF_LOCALE = "locale"
let PREF_COUNTRY_LIST_JSON = "country_list_json"
let PREF_COUNTRY_CODE_PHONE = "country_code_phone"

let PREF_CURRENT_COUNTRY_JSON = "current_country_json"
let PREF_CURRENT_COUNTRY_URL = "current_country_url"
let PREF_CURRENT_COUNTRY_LANGUAGE_LIST_JSON = "current_country_language_list_json"
let PREF_CURRENT_COUNTRY_LANGUAGE_JSON = "current_country_language_json"

let PREF_CURRENT_CITY_JSON = "current_city_json"

let PREF_DEFAULT_DELIVERY_ADDRESS_JSON = "default_delivery_address_json"
let PREF_DELIVERY_ADDRESS_LIST_JSON = "delivery_address_list_json"

let PREF_FAVORITE_LIST_JSON = "favorite_list_json"
let PREF_BASKET_LIST_JSON = "basket_list_json"

let PREF_USER_NAME = "user_name"
let PREF_PHONE = "phone"
let PREF_EMAIL = "email"
let PREF_USER_AVATAR = "user_avatar"

let PREF_SHOW_PUSH = "show_push"

let PREF_SHOW_ADDRESS_ALERT = "show_address_alert"

let PREF_REFERRAL_CODE = "referral_code"
let PREF_SHOW_REFERRAL_BANNER = "show_referral_banner"

let NO_PHOTO_BANENR_IMAGE = "no_photo_banner.png"
let NO_PHOTO_OFFER_IMAGE = "no_photo_offer.png"
let NO_PHOTO_POINT_IMAGE = "no_photo_point.png"

let PREF_APP_METRICA_ID = "appmetrica_device_id"
let PREF_REAL_APP_METRICA_ID = "real_appmetrica_device_id"
let PREF_APP_METRICA_ID_IS_NEW = "app_metrica_id_is_new"
let PREF_DEEP_LINK = "deep_link"
let PREF_LAST_BASE_URL = "last_base_url"

// Недвижимость (начало)
let BROADCAST_ESTATE_CHANGE_LANGUAGE: String = APP_BUNDLE + "_BROADCAST_ESTATE_CHANGE_LANGUAGE"
let BROADCAST_OPEN_REALTY_MAIN: String = APP_BUNDLE + "_BROADCAST_OPEN_REALTY_MAIN"
let BROADCAST_OPEN_ESTATE_MAIN_PAGE: String = APP_BUNDLE + "_BROADCAST_OPEN_ESTATE_MAIN_PAGE"
let BROADCAST_OPEN_REALTY_MAIN_PAGE: String = APP_BUNDLE + "_BROADCAST_OPEN_REALTY_MAIN_PAGE"

let BROADCAST_CLOSE_ESTATE_FAVORITE_PAGE: String = APP_BUNDLE + "_BROADCAST_CLOSE_ESTATE_FAVORITE_PAGE"
let BROADCAST_CLOSE_REALTY_FAVORITE_PAGE: String = APP_BUNDLE + "_BROADCAST_CLOSE_REALTY_FAVORITE_PAGE"
let BROADCAST_CLOSE_ESTATE_RENT_OUT_PAGE: String = APP_BUNDLE + "_BROADCAST_CLOSE_ESTATE_RENT_OUT_PAGE"
let BROADCAST_CLOSE_REALTY_SELL_OUT_PAGE: String = APP_BUNDLE + "_BROADCAST_CLOSE_REALTY_SELL_OUT_PAGE"
let BROADCAST_CLOSE_ESTATE_PROFILE_PAGE: String = APP_BUNDLE + "_BROADCAST_CLOSE_ESTATE_PROFILE_PAGE"
let BROADCAST_CLOSE_REALTY_PROFILE_PAGE: String = APP_BUNDLE + "_BROADCAST_CLOSE_REALTY_PROFILE_PAGE"

let BROADCAST_OPEN_ESTATE_FAVORITE_PAGE: String = APP_BUNDLE + "_BROADCAST_OPEN_ESTATE_FAVORITE_PAGE"
let BROADCAST_OPEN_REALTY_FAVORITE_PAGE: String = APP_BUNDLE + "_BROADCAST_OPEN_REALTY_FAVORITE_PAGE"
let BROADCAST_OPEN_ESTATE_RENT_OUT_PAGE: String = APP_BUNDLE + "_BROADCAST_CLOSE_ESTATE_RENT_OUT_PAGE"
let BROADCAST_OPEN_REALTY_SELL_OUT_PAGE: String = APP_BUNDLE + "_BROADCAST_CLOSE_REALTY_SELL_OUT_PAGE"
let BROADCAST_OPEN_ESTATE_PROFILE_PAGE: String = APP_BUNDLE + "_BROADCAST_CLOSE_ESTATE_PROFILE_PAGE"
let BROADCAST_OPEN_REALTY_PROFILE_PAGE: String = APP_BUNDLE + "_BROADCAST_CLOSE_REALTY_PROFILE_PAGE"

let BROADCAST_RENT_OUT_UPDATE_TABS: String = APP_BUNDLE + "_BROADCAST_RENT_OUT_UPDATE_TABS"
let BROADCAST_SELL_OUT_UPDATE_TABS: String = APP_BUNDLE + "_BROADCAST_SELL_OUT_UPDATE_TABS"
let BROADCAST_RENT_OUT_ITEM_UPDATE_TABS: String = APP_BUNDLE + "_BROADCAST_RENT_OUT_ITEM_UPDATE_TABS"
let BROADCAST_SELL_OUT_ITEM_UPDATE_TABS: String = APP_BUNDLE + "_BROADCAST_SELL_OUT_ITEM_UPDATE_TABS"
let GET_ESTATE_RENT_OUT_PHOTO_RESULT = APP_BUNDLE + "_GET_ESTATE_RENT_OUT_PHOTO_RESULT"
let GET_REALTY_SELL_OUT_PHOTO_RESULT = APP_BUNDLE + "_GET_REALTY_SELL_OUT_PHOTO_RESULT"

let PREF_ESTATE_CABINET_TOKEN = "estate_cabinet_token"
let PREF_REALTY_CABINET_TOKEN = "realty_cabinet_token"
let PREF_ESTATE_DEVICE_CABINET_ID = "estate_device_cabinet_id"
let PREF_REALTY_DEVICE_CABINET_ID = "realty_device_cabinet_id"
let PREF_ESTATE_DEVICE_ID_IS_NEW = "estate_device_id_is_new"
let PREF_REALTY_DEVICE_ID_IS_NEW = "realty_device_id_is_new"
let PREF_ESTATE_STORIES_IS_NEW = "estate_stories_is_new"
let PREF_REALTY_STORIES_IS_NEW = "realty_stories_is_new"
let PREF_SHOW_ESTATE_WELCOME = "show_estate_welcome"
let PREF_SHOW_REALTY_WELCOME = "show_realty_welcome"

let PREF_ESTATE_TO_RENT_FILTER = "estate_to_rent_filter"
let PREF_REALTY_TO_BUY_FILTER = "realty_to_buy_filter"
let PREF_ESTATE_TO_RENT_FILTER_SHORT = "estate_to_rent_filter_short"
let PREF_REALTY_TO_BUY_FILTER_SHORT = "realty_to_buy_filter_short"
let PREF_ESTATE_LOCALE = "estate_locale"
let PREF_ESTATE_COUNTRY_LIST_JSON = "estate_country_list_json"
let PREF_ESTATE_COUNTRY_CODE_PHONE = "estate_country_code_phone"
let PREF_ESTATE_CURRENT_COUNTRY_JSON = "estate_current_country_json"
let PREF_ESTATE_CURRENT_COUNTRY_URL = "estate_current_country_url"
let PREF_REALTY_CURRENT_COUNTRY_URL = "estate_current_country_url"
let PREF_ESTATE_CURRENT_COUNTRY_LANGUAGE_LIST_JSON = "estate_current_country_language_list_json"
let PREF_ESTATE_CURRENT_COUNTRY_LANGUAGE_JSON = "estate_current_country_language_json"
let PREF_ESTATE_FAVORITE_LIST_JSON = "estate_favorite_list_json"
let PREF_REALTY_FAVORITE_LIST_JSON = "realty_favorite_list_json"
let PREF_ESTATE_RENT_OUT_ANKETA = "estate_rent_out_anketa"
let PREF_REALTY_SELL_OUT_ANKETA = "realty_sell_out_anketa"

//let PREF_REALTY_TO_BUY_ANKETA_ITEM_LANG = "realty_to_buy_anketa_item_lang"

let TO_RENT_LIST_CNT = 20
let RENT_OUT_LIST_CNT = 20

let TO_BUY_LIST_CNT = 20
let SELL_OUT_LIST_CNT = 20

func setEstateLocale(name: String) -> String {
    //return NSLocalizedString(name, comment: "")
    return name.localized(GloVar.shared.getCurrentEstateLocale()).formattedNewlines
}
// Недвижимость (конец)

let TIMEOUT = 60

let BANNER_LIST_CNT = 20
let POINT_LIST_CNT = 20
let OFFER_LIST_CNT = 20
let ORDER_LIST_CNT = 20
let NOTIFICATION_LIST_CNT = 20

let IS_SINGLE_ORDER = true

// Константы для поиска по геокодеру
let GEOCODER_CITY_RESULT_COUNT = 10
let GEOCODER_ADDRESS_RESULT_COUNT = 20
let GEOCODER_MIN_SYMBOLS = 4
let TAG_MIN_SYMBOLS = 2
let TIMER_SEARCH_DURATION = 2.0

// Константы для таймера показа курьера на карте
let TIMER_DELIVERY_DURATION = 5.0

// Константы для поиска по наименованию
let SEARCH_HINT_RESULT_COUNT = 20
let SEARCH_HINT_MIN_SYMBOLS = 3
let TIMER_SEARCH_HINT_DURATION = 2.0

let SEARCH_FULL_RESULT_COUNT = 20
let SEARCH_ESTATE_FILTER_CITY_RESULT_COUNT = 20
let SEARCH_REALTY_FILTER_CITY_RESULT_COUNT = 20

// Константы для карты
let MAP_MAX_ZOOM: Float = 18
let MAP_MIN_ZOOM: Float = 3
let MAP_DEFAULT_ZOOM: Float = 17

let MY_MARKER_HEIGHT = 50
let MY_MARKER_WIDTH = 50

let SELL_MARKER_HEIGHT = 60
let SELL_MARKER_WIDTH = 52

// Ключ карты
var MAP_KEY = "AIzaSyDtRqf9hmcL9jpzVOgz0fxfyuTt-DB5mHE"

// Цвета приложения
/*
let COLOR_APP_GREY                  = UIColor.init(hexString: "#FFEBEDF0")
let COLOR_APP_BACK	                = UIColor.init(hexString: "#FFFAFAFA")
let COLOR_APP_GREEN                 = UIColor.init(hexString: "#FF7CB917")
let COLOR_APP_RED                   = UIColor.init(hexString: "#FFFF2D2D")
let COLOR_APP_PURPLE                = UIColor.init(hexString: "#FFA24CCB")
let COLOR_APP_YELLOW                = UIColor.init(hexString: "#FFFFEB3B")
let COLOR_APP_TEXT_LIGHT            = UIColor.init(hexString: "#FFFFFFFF")
let COLOR_APP_TEXT_MIDDLE           = UIColor.init(hexString: "#FF6D7885")
let COLOR_APP_TEXT_DARK             = UIColor.init(hexString: "#FF333333")
let COLOR_APP_BLACK                 = UIColor.init(hexString: "#FF000000")
let COLOR_APP_WHITE                 = UIColor.init(hexString: "#FFFFFFFF")

let COLOR_APP_SHADOW                = UIColor.init(hexString: "#4D000000")
let COLOR_APP_CLEAR                 = UIColor.init(hexString: "#00000000")
*/
let COLOR_APP_BLUE                  = UIColor.init(hexString: "#007AFF", alpha: 1)
let COLOR_APP_GREY                  = UIColor.init(hexString: "#EBEDF0", alpha: 1)
let COLOR_APP_LIGHT_GREY            = UIColor.init(hexString: "#CBCBCB", alpha: 1)
let COLOR_APP_BACK                  = UIColor.init(hexString: "#FAFAFA", alpha: 1)
let COLOR_APP_GREEN                 = UIColor.init(hexString: "#7CB917", alpha: 1)
let COLOR_APP_GREEN_LIGHT           = UIColor.init(hexString: "#E1FBB4", alpha: 1)
let COLOR_APP_RED                   = UIColor.init(hexString: "#FF2D2D", alpha: 1)
let COLOR_APP_RED_LIGHT             = UIColor.init(hexString: "#FBC8C8", alpha: 1)
let COLOR_APP_RED_BACK              = UIColor.init(hexString: "#FBE9E9", alpha: 1)
//let COLOR_APP_PURPLE                = UIColor.init(hexString: "#A24CCB", alpha: 1)
let COLOR_APP_PURPLE                = UIColor.init(hexString: "#FF8015", alpha: 1)
//let COLOR_APP_PURPLE_LIGHT          = UIColor.init(hexString: "#E4CAF0", alpha: 1)
let COLOR_APP_PURPLE_LIGHT          = UIColor.init(hexString: "#FFE2CA", alpha: 1)
let COLOR_APP_YELLOW                = UIColor.init(hexString: "#FFEB3B", alpha: 1)
let COLOR_APP_TEXT_LIGHT            = UIColor.init(hexString: "#FFFFFF", alpha: 1)
let COLOR_APP_TEXT_MIDDLE           = UIColor.init(hexString: "#6D7885", alpha: 1)
let COLOR_APP_TEXT_DARK             = UIColor.init(hexString: "#333333", alpha: 1)
let COLOR_APP_BLACK                 = UIColor.init(hexString: "#000000", alpha: 1)
let COLOR_APP_WHITE                 = UIColor.init(hexString: "#FFFFFF", alpha: 1)

let COLOR_APP_SHADOW                = UIColor.init(hexString: "#000000", alpha: 0.05)
let COLOR_APP_CLEAR                 = UIColor.init(hexString: "#000000", alpha: 1)
let COLOR_APP_BACK_ORANGE           = UIColor.init(hexString: "#FFE9B1", alpha: 1)
let COLOR_APP_BACK_BLUE             = UIColor.init(hexString: "#D3E5FF", alpha: 1)
let COLOR_APP_BROWN                 = UIColor.init(hexString: "#814004", alpha: 1)
let COLOR_APP_ORANGE                = UIColor.init(hexString: "#FF9C09", alpha: 1)

let COLOR_BLACK_TRANSPARENT   = UIColor(red: 0, green: 0, blue: 0, alpha: 0.8)

let DURATION_TRANSFER = 0.01

// ***********************
// ГЛОБАЛЬНЫЙ ФУНКЦИОНАЛ
// ***********************
// Перевод секунд в формат ЧЧ:мм:сс/мм:сс/сс
let TIMER_AUTH_SECOND_MAX = 90
func secondsToHoursMinutesSeconds(seconds_in: Int) -> String {
    let hours_dbl: Double = Double(seconds_in) / 3600
    let hours = Int(hours_dbl)
    let minutes_dbl: Double = (hours_dbl - Double(hours)) * 60
    let minutes = Int(minutes_dbl)
    let seconds_dbl: Double = (minutes_dbl - Double(minutes)) * 60
    let seconds = Int(seconds_dbl)
    
    var result = ""
    
    if hours > 0 {
        result = hours > 9 ? String(hours) : "0" + String(hours)
    }
    
    if minutes > 0 {
        let minutes_str = minutes > 9 ? String(minutes) : "0" + String(minutes)
        if result == "" {
            result = minutes_str
        } else {
            result = result + ":" + minutes_str
        }
    }
    
    let seconds_str = seconds > 9 ? String(seconds) : "0" + String(seconds)
    if result == "" {
        result = seconds_str
    } else {
        result = result + ":" + seconds_str
    }

    return result
}

func buildRatingText(str_rating: String) -> String {
    var rating_str = str_rating
    let rating = Float(str_rating)
    if rating == 0 {
        rating_str = rating_str + " (" + setLocale(name: "NO_RATING") + ")"
    } else if rating! > 0 && rating! <= 2.5 {
        rating_str = rating_str + " (" + setLocale(name: "BADLY") + ")"
    } else if rating! > 2.5 && rating! <= 3.5 {
        rating_str = rating_str + " (" + setLocale(name: "FINE") + ")"
    } else if rating! > 3.5 && rating! <= 4.5 {
        rating_str = rating_str + " (" + setLocale(name: "GOOD") + ")"
    } else {
        rating_str = rating_str + " (" + setLocale(name: "EXCELLENT") + ")"
    }
    
    return rating_str
}

func buildEstateRatingText(str_rating: String) -> String {
    var rating_str = str_rating
    let rating = Float(str_rating)
    if rating == 0 {
        rating_str = rating_str + " (" + setEstateLocale(name: "NO_RATING") + ")"
    } else if rating! > 0 && rating! <= 2.5 {
        rating_str = rating_str + " (" + setEstateLocale(name: "BADLY") + ")"
    } else if rating! > 2.5 && rating! <= 3.5 {
        rating_str = rating_str + " (" + setEstateLocale(name: "FINE") + ")"
    } else if rating! > 3.5 && rating! <= 4.5 {
        rating_str = rating_str + " (" + setEstateLocale(name: "GOOD") + ")"
    } else {
        rating_str = rating_str + " (" + setEstateLocale(name: "EXCELLENT") + ")"
    }
    
    return rating_str
}

// Подбор клавиатуры
func setKeyboard(field: UITextField, keyboard: UIKeyboardType, capitalize: Bool) {
    
    field.keyboardType = keyboard
    
    if capitalize {
        switch keyboard {
        case .default:
            field.autocapitalizationType = .sentences
            break
        case .asciiCapable:
            field.autocapitalizationType = .sentences
            break
        default:
            break
        }
    }
}

// Смена языка
let APPLE_LANGUAGE_KEY = "AppleLanguages"
class LanguageManager {
    
    // Получаем текущий язык IOS
    class func currentAppleLanguage() -> String {
        let langArray = UserDefaults.standard.array(forKey: APPLE_LANGUAGE_KEY)
        let currentLanguage = langArray?.first as! String
        return currentLanguage
    }
    
    // Устанавливаем выбранный язык первым в массиве языков
    class func setAppleLanguageTo(lang: String) {
        let UserDef = UserDefaults.standard
        UserDef.setValue([lang, currentAppleLanguage()], forKey: APPLE_LANGUAGE_KEY)
        UserDef.synchronize()
    }
}

/*
// Шифрование
public func encrypt_str(decrypted: String, key: String, iv: String) -> String {
    do {
        let aes = try AES(key: key, iv: iv)
        let result = try Data(aes.encrypt([UInt8](decrypted.data(using: .utf8)!))).hexEncodedString().uppercased()
        return result
    } catch {
        if (GloVar.shared.IS_DEBUG) {
            _$l("error encrypt: " + decrypted)
        }
        return ""
    }
}

// Дешифрование
public func decrypt_str(encrypted: String, key: String, iv: String) -> String {
    do {
        let aes = try AES(key: key, iv: iv)
        let data = Array<UInt8>(hex: encrypted)
        let result = try String(decoding: aes.decrypt(data), as: UTF8.self)
        return result
    } catch {
        if (GloVar.shared.IS_DEBUG) {
            _$l("error decrypt: " + encrypted)
        }
        return ""
    }
}
*/

// Получение даты из форматированной строки
public func getDateFromFormatString(date_str: String, format_string: String) -> Date? {
    let dateFormatterGet = DateFormatter()
    dateFormatterGet.dateFormat = format_string
    
    return dateFormatterGet.date(from: date_str)
}

// Получение форматированной строки из даты
public func getFormatStringFromDate(date: Date, format_string: String) -> String {
    let dateFormatterPrint = DateFormatter()
    dateFormatterPrint.dateFormat = format_string
    return dateFormatterPrint.string(from: date)
}
public func getFormatStringFromDate(date: Date, format_string: String, locale: Locale) -> String {
    let dateFormatterPrint = DateFormatter()
    dateFormatterPrint.locale = locale
    dateFormatterPrint.dateFormat = format_string
    return dateFormatterPrint.string(from: date)
}

// Приведение строки даты к стандартному формату (dd.MM.yyyy)
public func formatDateToStandard(_ dateStr: String, targetFormat: String = "dd.MM.yyyy") -> String {
    let trimmed = dateStr.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return "" }
    
    let inputFormats = [
        "dd.MM.yyyy",
        "yyyy-MM-dd",
        "yyyy-MM-dd HH:mm:ss",
        "yyyy-MM-dd'T'HH:mm:ssZ",
        "yyyy-MM-dd'T'HH:mm:ss.SSSZ",
        "dd.MM.yyyy HH:mm:ss",
        "dd.MM.yyyy HH:mm"
    ]
    
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "ru_RU")
    
    for format in inputFormats {
        formatter.dateFormat = format
        if let date = formatter.date(from: trimmed) {
            let outputFormatter = DateFormatter()
            outputFormatter.locale = Locale(identifier: "ru_RU")
            outputFormatter.dateFormat = targetFormat
            return outputFormatter.string(from: date)
        }
    }
    
    return trimmed
}

func hasLocationPermission() -> Bool {
    var hasPermission = false
    if CLLocationManager.locationServicesEnabled() {
        switch CLLocationManager.authorizationStatus() {
        case .notDetermined, .restricted, .denied:
            hasPermission = false
        case .authorizedAlways, .authorizedWhenInUse:
            hasPermission = true
        @unknown default:
            hasPermission = false
        }
    } else {
        hasPermission = false
    }

    return hasPermission
}

func formatNewlinesInJson(_ object: Any) -> Any {
    if let str = object as? String {
        return str.formattedNewlines
    } else if let dict = object as? [String: Any] {
        var cleanDict = [String: Any](minimumCapacity: dict.count)
        for (k, v) in dict {
            cleanDict[k] = formatNewlinesInJson(v)
        }
        return cleanDict
    } else if let arr = object as? [Any] {
        return arr.map { formatNewlinesInJson($0) }
    }
    return object
}

func json_str_to_object(string: String) throws -> [String: Any] {
    let data = string.data(using: .utf8)!
    guard let jsonObject = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] else {
        throw NSError(domain: NSCocoaErrorDomain, code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid JSON"])
    }
    return (formatNewlinesInJson(jsonObject) as? [String: Any]) ?? jsonObject
}

func json_str_to_array(string: String) throws -> Array<[String: Any]> {
    let data = string.data(using: .utf8)!
    guard let jsonObject = try JSONSerialization.jsonObject(with: data, options: []) as? [AnyObject] else {
        throw NSError(domain: NSCocoaErrorDomain, code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid JSON"])
    }
    return ((formatNewlinesInJson(jsonObject) as? [AnyObject]) ?? jsonObject).map { $0 as! [String: Any] }
}

func array_to_json_str(from object: Array<[String: Any]>!) -> String? {
    guard let data = try? JSONSerialization.data(withJSONObject: object as Any, options: []) else {
        return "[]"
    }
    return String(data: data, encoding: String.Encoding.utf8)
}

func object_to_json_str(from object: [String: Any]!) -> String? {
    guard let data = try? JSONSerialization.data(withJSONObject: object as Any, options: []) else {
        return "{}"
    }
    return String(data: data, encoding: String.Encoding.utf8)
}

// Функция получения DEVICE_ID
func getNotificationSettings() {
    if #available(iOS 10.0, *) {
        UNUserNotificationCenter.current().getNotificationSettings { (settings) in
            
//            if GloVar.shared.IS_DEBUG {
//                _$l("Notification settings: \(settings)")
//            }
            guard settings.authorizationStatus == .authorized else { return }
            DispatchQueue.main.async(execute: {
                UIApplication.shared.registerForRemoteNotifications()
            })
        }
    } else {
        UIApplication.shared.registerForRemoteNotifications()
    }
}

// Изменение размера картинки
func imageWithImage(image: UIImage, scaledToSize newSize: CGSize) -> UIImage{
    UIGraphicsBeginImageContextWithOptions(newSize, false, 0.0)
    image.draw(in: CGRect(x: 0, y: 0, width: newSize.width, height: newSize.height))
    let newImage:UIImage = UIGraphicsGetImageFromCurrentImageContext()!
    UIGraphicsEndImageContext()
    return newImage
}

// Подчеркивание
// NSMutableAttributedString.Key.underlineStyle = NSUnderlineStyle.single.rawValue
// NSMutableAttributedString.Key.underlineStyle = NSUnderlineStyle.thick.rawValue
// NSMutableAttributedString.Key.underlineStyle = NSUnderlineStyle.double.rawValue
// NSMutableAttributedString.Key.underlineStyle = NSUnderlineStyle.patternDot.rawValue
// NSMutableAttributedString.Key.underlineStyle = NSUnderlineStyle.patternDash.rawValue
// NSMutableAttributedString.Key.underlineStyle = NSUnderlineStyle.patternDashDot.rawValue
// NSMutableAttributedString.Key.underlineStyle = NSUnderlineStyle.patternDashDotDot.rawValue
// NSMutableAttributedString.Key.underlineStyle = NSUnderlineStyle.byWord.rawValue
func underLineText(text: String) -> NSMutableAttributedString {
      let attributedText = NSMutableAttributedString(string: text)
      attributedText.addAttribute(NSMutableAttributedString.Key.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: NSRange(location: 0, length: attributedText.length))
     return attributedText
}

func getStatusBarHeight() -> CGFloat {
    var statusBarHeight: CGFloat = 0
    if #available(iOS 13.0, *) {
        let window = UIApplication.shared.windows.filter {$0.isKeyWindow}.first
        statusBarHeight = window?.windowScene?.statusBarManager?.statusBarFrame.height ?? 0
    } else {
        statusBarHeight = UIApplication.shared.statusBarFrame.height
    }
    
    return statusBarHeight
}

func setLocale(name: String) -> String {
    //return NSLocalizedString(name, comment: "")
    return name.localized(GloVar.shared.getCurrentLocale()).formattedNewlines
}

func addLeftImageToTextField(textField: UITextField, andImage img: UIImage) {
    let leftImageView = UIImageView(frame: CGRect(x: 0.0, y: 0.0, width: 30, height: 20))
    leftImageView.image = img
    leftImageView.contentMode = .scaleAspectFit
    textField.leftView = leftImageView
    textField.leftViewMode = .always
    
    let rightPaddingView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 4, height: textField.frame.height))
    textField.rightView = rightPaddingView
    textField.rightViewMode = .always
    
    textField.clipsToBounds = true
}

func addRightImageToToTextField(textField: UITextField, andImage img: UIImage) {
    let rightImageView = UIImageView(frame: CGRect(x: 0.0, y: 0.0, width: 30, height: 20))
    rightImageView.image = img
    rightImageView.contentMode = .scaleAspectFit
    textField.rightView = rightImageView
    textField.rightViewMode = .always
    
    let leftPaddingView = UIView(frame: CGRect(x: 0.0, y: 0.0, width: 4, height: textField.frame.height))
    textField.leftView = leftPaddingView
    textField.leftViewMode = .always
    
    textField.clipsToBounds = true
}

func getErrorAnswer(error: String, answer: String) -> String {
    var alert_text = ""
    switch error {
    case "wrong_version":
        alert_text = "Wrong version"
        break
    case "can't to deliver":
        alert_text = setLocale(name: "ALERT_SMS_PHONE_NO_DELIVER")
        break
    default:
        alert_text = setLocale(name: "ALERT_ANONIMOUS_ANSWER") + ": " + error + "------------------------\n" + answer
//        _$l(alert_text)
    }
    
    return alert_text
}

// ***********************
// РАСШИРЕНИЯ ДЛЯ ТИПОВ
// ***********************

// ================
// UIColor
// ================
extension UIColor {
   // Расширение для получения цвета из int
   convenience init(red: Int, green: Int, blue: Int) {
       assert(red >= 0 && red <= 255, "Invalid red component")
       assert(green >= 0 && green <= 255, "Invalid green component")
       assert(blue >= 0 && blue <= 255, "Invalid blue component")

       self.init(red: CGFloat(red) / 255.0, green: CGFloat(green) / 255.0, blue: CGFloat(blue) / 255.0, alpha: 1.0)
   }

    // Расширение для получения цвета из hex
    convenience init(rgb: Int) {
        self.init(
            red: (rgb >> 16) & 0xFF,
            green: (rgb >> 8) & 0xFF,
            blue: rgb & 0xFF
        )
    }
    
    public convenience init?(hex: String) {
        var hex_str = hex
        let r, g, b, a: CGFloat

        if hex_str.hasPrefix("#") {
            if hex_str.count == 7 {
                hex_str = hex_str + "ff"
            }
            let start = hex_str.index(hex_str.startIndex, offsetBy: 1)
            let hexColor = String(hex_str[start...])

            if hexColor.count == 8 {
                let scanner = Scanner(string: hexColor)
                var hexNumber: UInt64 = 0

                if scanner.scanHexInt64(&hexNumber) {
                    r = CGFloat((hexNumber & 0xff000000) >> 24) / 255
                    g = CGFloat((hexNumber & 0x00ff0000) >> 16) / 255
                    b = CGFloat((hexNumber & 0x0000ff00) >> 8) / 255
                    a = CGFloat(hexNumber & 0x000000ff) / 255

                    self.init(red: r, green: g, blue: b, alpha: a)
                    return
                }
            }
        }
        return nil
    }
    
    convenience init(hexString: String, alpha: CGFloat = 1.0) {
        let scanner = Scanner(string: hexString)
        
        if (hexString.hasPrefix("#")) {
            scanner.scanLocation = 1
        }
        
        var color:UInt32 = 0
        scanner.scanHexInt32(&color)

        let mask = 0x000000FF
        let r = Int(color >> 16) & mask
        let g = Int(color >> 8) & mask
        let b = Int(color) & mask

        let red   = CGFloat(r) / 255.0
        let green = CGFloat(g) / 255.0
        let blue  = CGFloat(b) / 255.0

        self.init(red:red, green:green, blue:blue, alpha: alpha)
    }
    
   
}

// ================
// UIAlertAction
// ================
extension UIAlertAction {
    var titleTextColor: UIColor? {
        get {
            return self.value(forKey: "titleTextColor") as? UIColor
        } set {
            self.setValue(newValue, forKey: "titleTextColor")
        }
    }
}

extension UIButton {
    // Расширение для картинки для показа из URL
    func downloaded(from url_str: String, contentMode mode: UIView.ContentMode = .scaleAspectFill, no_photo: String) {
        self.clipsToBounds = true
        if url_str == "" {
            self.setImage(UIImage(named: no_photo)?.withRenderingMode(.alwaysOriginal), for: .normal)
            self.contentMode = mode
            return
        }
        let url = URL(string: url_str)!
        URLSession.shared.dataTask(with: url) { data, response, error in
            guard
                let httpURLResponse = response as? HTTPURLResponse, httpURLResponse.statusCode == 200,
                let mimeType = response?.mimeType, mimeType.hasPrefix("image"),
                let data = data, error == nil,
                let image = UIImage(data: data)
            else {
                DispatchQueue.main.async() {
                    self.setImage(UIImage(named: no_photo)?.withRenderingMode(.alwaysOriginal), for: .normal)
                    self.contentMode = mode
                }
                return
            }
            DispatchQueue.main.async() {
                self.setImage(image.withRenderingMode(.alwaysOriginal), for: .normal)
                self.contentMode = mode
            }
        }.resume()
    }
    
}

// ================
// UIImageView
// ================
extension UIImageView {
    // Расширение для картинки для показа из URL
    func downloaded(from url_str: String, contentMode mode: UIView.ContentMode = .scaleAspectFill, no_photo: String) {
        self.clipsToBounds = true
        if url_str == "" {
            self.image = UIImage(named: no_photo)
            self.contentMode = contentMode
            return
        }
        let url = URL(string: url_str)!
        URLSession.shared.dataTask(with: url) { data, response, error in
            guard
                let httpURLResponse = response as? HTTPURLResponse, httpURLResponse.statusCode == 200,
                let mimeType = response?.mimeType, mimeType.hasPrefix("image"),
                let data = data, error == nil,
                let image = UIImage(data: data)
            else {
                DispatchQueue.main.async() {
                    self.image = UIImage(named: no_photo)
                    self.contentMode = mode
                }
                return
            }
            DispatchQueue.main.async() {
                self.image = image
                self.contentMode = mode
            }
        }.resume()
    }

    func downloaded(from url_str: String, contentMode mode: UIView.ContentMode = .scaleAspectFill, no_photo: String, imageScrollView: ImageScrollView) {
        self.clipsToBounds = true
        if url_str == "" {
            self.image = UIImage(named: no_photo)
            self.contentMode = mode
            return
        }
        let url = URL(string: url_str)!
        URLSession.shared.dataTask(with: url) { data, response, error in
            guard
                let httpURLResponse = response as? HTTPURLResponse, httpURLResponse.statusCode == 200,
                let mimeType = response?.mimeType, mimeType.hasPrefix("image"),
                let data = data, error == nil,
                let image = UIImage(data: data)
            else {
                DispatchQueue.main.async() {
                    self.image = UIImage(named: no_photo)
                    self.contentMode = mode
                    
//                    imageScrollView.contentSize = self.image!.size
                    imageScrollView.addSubview(self)
                }
                return
            }
            DispatchQueue.main.async() {
                self.image = image
                self.contentMode = mode
                
//                imageScrollView.contentSize = self.image!.size
                imageScrollView.addSubview(self)
            }
        }.resume()
    }
}

// ================
// UIViewController
// ================
extension UIViewController {
    // Для скрытия клавиатуры
    func hideKeyboardWhenTappedAround() {
        let tap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(UIViewController.dismissKeyboard))
        tap.cancelsTouchesInView = false
        DispatchQueue.main.async() {
            self.view.addGestureRecognizer(tap)
        }
    }
    
    @objc func dismissKeyboard() {
        DispatchQueue.main.async() {
            if self.view != nil {
                self.view.endEditing(true)
            }
        }
    }
    
    // Для возврата на предыдущее окно по навигации
    func performSegueToReturnBack()  {
        DispatchQueue.main.async(execute: {
            if let nav = self.navigationController {
                nav.popViewController(animated: true)
            } else {
                self.dismiss(animated: true, completion: nil)
            }
        })
    }
}

// ================
// String
// ================
extension String {
    // Расширение для показа текста по указанному языку
    func localized(_ lang:String) ->String {
        
        var path = Bundle.main.path(forResource: lang, ofType: "lproj")
        if path == nil {
            path = Bundle.main.path(forResource: DEFAULT_LOCALE, ofType: "lproj")
        }
        let bundle = Bundle(path: path!)
        
        return NSLocalizedString(self, tableName: nil, bundle: bundle!, value: "", comment: "")
    }

    // Динамическая высота строки под родительский объект
    func heightWithConstrainedWidth(width: CGFloat, font: UIFont) -> CGFloat {
        let constraintRect = CGSize(width: width, height: .greatestFiniteMagnitude)
        let boundingBox = self.boundingRect(with: constraintRect, options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: [NSAttributedString.Key.font: font], context: nil)
        return boundingBox.height
    }

    // Первая буква заглавная
    func capitalizingFirstLetter() -> String {
        return prefix(1).capitalized + dropFirst()
    }

    mutating func capitalizeFirstLetter() {
        self = self.capitalizingFirstLetter()
    }
    
    var htmlAttributedString: NSAttributedString? {
        guard let data = data(using: .utf8) else { return nil }
        do {
            let myArrtString: NSMutableAttributedString = try NSMutableAttributedString(data: data, options: [.documentType: NSAttributedString.DocumentType.html, .characterEncoding: String.Encoding.utf8.rawValue], documentAttributes: nil)
            myArrtString.addAttributes([NSAttributedString.Key.font: UIFont(name: "Rubik", size: 14.0) as Any], range: NSRange(location: 0, length: myArrtString.length))
            return myArrtString
        } catch {
            return nil
        }
        
        var htmlToString: String {
            return htmlAttributedString?.string ?? ""
        }
    }
    
    func slice(from: String, to: String) -> String? {
        return (range(of: from)?.upperBound).flatMap { substringFrom in
            (range(of: to, range: substringFrom..<endIndex)?.lowerBound).map { substrionTo in
                String(self[substringFrom..<substrionTo])
            }
        }
    }
    
    // ==========================================
    // Обработка переносов строк из ответа сервера
    // ==========================================
    /// Заменяет экранированные переносы строк (\r\n, \n, \\r\\n, \\n) из ответа сервера на реальные символы перевода строки \n
    var formattedNewlines: String {
        return self
            .replacingOccurrences(of: "\\r\\n", with: "\n")
            .replacingOccurrences(of: "\\n", with: "\n")
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
    }

    /// Алиас для formattedNewlines
    var normalizedNewlines: String {
        return self.formattedNewlines
    }

    /// Метод для вызова в цепочках: text.replacingNewlines()
    func replacingNewlines() -> String {
        return self.formattedNewlines
    }

    /// Метод для вызова: text.replaceNewlines()
    func replaceNewlines() -> String {
        return self.formattedNewlines
    }

    /// Мутирующий метод для изменения строки на месте
    mutating func formatNewlines() {
        self = self.formattedNewlines
    }
}

// ==========================================
// Optional String
// ==========================================
extension Optional where Wrapped == String {
    /// Обработка переносов строк для опциональной строки (например: (response["text"] as? String).formattedNewlines)
    var formattedNewlines: String? {
        return self?.formattedNewlines
    }

    func replacingNewlines() -> String? {
        return self?.formattedNewlines
    }

    func replaceNewlines() -> String? {
        return self?.formattedNewlines
    }
}

// ==========================================
// UILabel
// ==========================================
extension UILabel {
    /// Устанавливает текст с форматированием переносов строк (\n) из ответа сервера и автоматической поддержкой многострочности (numberOfLines = 0)
    func setTextWithNewlines(_ text: String?, numberOfLines: Int = 0) {
        self.numberOfLines = numberOfLines
        self.text = text?.formattedNewlines
    }
}
// ================
// UIView
// ================
extension UIView {
    
    @discardableResult
    func spacer(_ space: CGFloat) -> UIView {
        let spacerView = UIView()
        spacerView.translatesAutoresizingMaskIntoConstraints = false
        spacerView.heightAnchor.constraint(equalToConstant: space).isActive = true
        self.addSubview(spacerView)
        return spacerView
    }
    
    func findViewController() -> UIViewController? {
        if let nextResponder = self.next as? UIViewController {
            return nextResponder
        } else if let nextResponder = self.next as? UIView {
            return nextResponder.findViewController()
        } else {
            return nil
        }
    }
    
    func roundedTopLeft(){
        let maskPath1 = UIBezierPath(roundedRect: bounds,
                                     byRoundingCorners: [.topLeft],
                                     cornerRadii: CGSize(width: 15, height: 15))
        let maskLayer1 = CAShapeLayer()
        maskLayer1.frame = bounds
        maskLayer1.path = maskPath1.cgPath
        layer.mask = maskLayer1
    }
    
    func roundedTopRight(){
        let maskPath1 = UIBezierPath(roundedRect: bounds,
                                     byRoundingCorners: [.topRight],
                                     cornerRadii: CGSize(width: 15, height: 15))
        let maskLayer1 = CAShapeLayer()
        maskLayer1.frame = bounds
        maskLayer1.path = maskPath1.cgPath
        layer.mask = maskLayer1
    }
    func roundedBottomLeft(){
        let maskPath1 = UIBezierPath(roundedRect: bounds,
                                     byRoundingCorners: [.bottomLeft],
                                     cornerRadii: CGSize(width: 15, height: 15))
        let maskLayer1 = CAShapeLayer()
        maskLayer1.frame = bounds
        maskLayer1.path = maskPath1.cgPath
        layer.mask = maskLayer1
    }
    func roundedBottomRight(){
        let maskPath1 = UIBezierPath(roundedRect: bounds,
                                     byRoundingCorners: [.bottomRight],
                                     cornerRadii: CGSize(width: 15, height: 15))
        let maskLayer1 = CAShapeLayer()
        maskLayer1.frame = bounds
        maskLayer1.path = maskPath1.cgPath
        layer.mask = maskLayer1
    }
    func roundedBottom(){
        let maskPath1 = UIBezierPath(roundedRect: bounds,
                                     byRoundingCorners: [.bottomRight , .bottomLeft],
                                     cornerRadii: CGSize(width: 15, height: 15))
        let maskLayer1 = CAShapeLayer()
        maskLayer1.frame = bounds
        maskLayer1.path = maskPath1.cgPath
        layer.mask = maskLayer1
    }
    func roundedTop(){
        let maskPath1 = UIBezierPath(roundedRect: bounds,
                                     byRoundingCorners: [.topRight , .topLeft],
                                     cornerRadii: CGSize(width: 15, height: 15))
        let maskLayer1 = CAShapeLayer()
        maskLayer1.frame = bounds
        maskLayer1.path = maskPath1.cgPath
        layer.mask = maskLayer1
    }
    func roundedLeft(){
        let maskPath1 = UIBezierPath(roundedRect: bounds,
                                     byRoundingCorners: [.topLeft , .bottomLeft],
                                     cornerRadii: CGSize(width: 15, height: 15))
        let maskLayer1 = CAShapeLayer()
        maskLayer1.frame = bounds
        maskLayer1.path = maskPath1.cgPath
        layer.mask = maskLayer1
    }
    func roundedRight(){
        let maskPath1 = UIBezierPath(roundedRect: bounds,
                                     byRoundingCorners: [.topRight , .bottomRight],
                                     cornerRadii: CGSize(width: 15, height: 15))
        let maskLayer1 = CAShapeLayer()
        maskLayer1.frame = bounds
        maskLayer1.path = maskPath1.cgPath
        layer.mask = maskLayer1
    }
    func roundedAllCorner(radius: CGFloat){
        let maskPath1 = UIBezierPath(roundedRect: bounds,
                                     byRoundingCorners: [.topRight , .bottomRight , .topLeft , .bottomLeft],
                                     cornerRadii: CGSize(width: radius, height: radius))
        let maskLayer1 = CAShapeLayer()
        maskLayer1.frame = bounds
        maskLayer1.path = maskPath1.cgPath
        layer.mask = maskLayer1
    }

    func roundCorners(_ corners: UIRectCorner, radius: CGFloat) {
        let path = UIBezierPath(
            roundedRect: bounds,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        let mask = CAShapeLayer()
        mask.path = path.cgPath
        layer.mask = mask
    }
}

// ================
// Data
// ================
extension Data {
    func hexEncodedString() -> String {
        return map { String(format: "%02hhx", $0) }.joined()
    }

    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}

// ================
// UIApplication
// ================
extension UIApplication {
  class func topViewController(controller: UIViewController? = UIApplication.shared.keyWindow?.rootViewController) -> UIViewController? {
    if let tabController = controller as? UITabBarController {
      return topViewController(controller: tabController.selectedViewController)
    }
    if let navController = controller as? UINavigationController {
      return topViewController(controller: navController.visibleViewController)
    }
    if let presented = controller?.presentedViewController {
      return topViewController(controller: presented)
    }
    return controller
  }
}

// ================
// UIButton
// ================
var disabledColorHandle: UInt8 = 0
var highlightedColorHandle: UInt8 = 0
var selectedColorHandle: UInt8 = 0
extension UIButton {
    private func image(withColor color: UIColor) -> UIImage? {
        let rect = CGRect(x: 0.0, y: 0.0, width: 1.0, height: 1.0)
        UIGraphicsBeginImageContext(rect.size)
        let context = UIGraphicsGetCurrentContext()

        context?.setFillColor(color.cgColor)
        context?.fill(rect)

        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        return image
    }

    func setBackgroundColor(_ color: UIColor, for state: UIControl.State) {
        self.setBackgroundImage(image(withColor: color), for: state)
    }

    @IBInspectable
    var disabledColor: UIColor? {
        get {
            if let color = objc_getAssociatedObject(self, &disabledColorHandle) as? UIColor {
                return color
            }
            return nil
        }
        set {
            if let color = newValue {
                self.setBackgroundColor(color, for: .disabled)
                objc_setAssociatedObject(self, &disabledColorHandle, color, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            } else {
                self.setBackgroundImage(nil, for: .disabled)
                objc_setAssociatedObject(self, &disabledColorHandle, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            }
        }
    }

    @IBInspectable
    var highlightedColor: UIColor? {
        get {
            if let color = objc_getAssociatedObject(self, &highlightedColorHandle) as? UIColor {
                return color
            }
            return nil
        }
        set {
            if let color = newValue {
                self.setBackgroundColor(color, for: .highlighted)
                objc_setAssociatedObject(self, &highlightedColorHandle, color, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            } else {
                self.setBackgroundImage(nil, for: .highlighted)
                objc_setAssociatedObject(self, &highlightedColorHandle, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            }
        }
    }

    @IBInspectable
    var selectedColor: UIColor? {
        get {
            if let color = objc_getAssociatedObject(self, &selectedColorHandle) as? UIColor {
                return color
            }
            return nil
        }
        set {
            if let color = newValue {
                self.setBackgroundColor(color, for: .selected)
                objc_setAssociatedObject(self, &selectedColorHandle, color, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            } else {
                self.setBackgroundImage(nil, for: .selected)
                objc_setAssociatedObject(self, &selectedColorHandle, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            }
        }
    }
}
// ================
// Dictionary
// ================
extension Dictionary {
    mutating func merge(dict: [Key: Value]) {
        for (k, v) in dict {
            updateValue(v, forKey: k)
        }
    }
}
// ================
// UITextView
// ================
extension UITextView: UITextViewDelegate {
    
    /// Resize the placeholder when the UITextView bounds change
    override open var bounds: CGRect {
        didSet {
            self.resizePlaceholder()
        }
    }
    
    /// The UITextView placeholder text
    public var placeholder: String? {
        get {
            var placeholderText: String?
            
            if let placeholderLabel = self.viewWithTag(100) as? UILabel {
                placeholderText = placeholderLabel.text
            }
            
            return placeholderText
        }
        set {
            if let placeholderLabel = self.viewWithTag(100) as! UILabel? {
                placeholderLabel.text = newValue
                placeholderLabel.sizeToFit()
            } else {
                self.addPlaceholder(newValue!)
            }
        }
    }
    
    /// When the UITextView did change, show or hide the label based on if the UITextView is empty or not
    ///
    /// - Parameter textView: The UITextView that got updated
    public func textViewDidChange(_ textView: UITextView) {
        if let placeholderLabel = self.viewWithTag(100) as? UILabel {
            placeholderLabel.isHidden = !self.text.isEmpty
        }
    }
    
    /// Resize the placeholder UILabel to make sure it's in the same position as the UITextView text
    private func resizePlaceholder() {
        if let placeholderLabel = self.viewWithTag(100) as! UILabel? {
            let labelX = self.textContainer.lineFragmentPadding
            let labelY = self.textContainerInset.top - 2
            let labelWidth = self.frame.width - (labelX * 2)
            let labelHeight = placeholderLabel.frame.height

            placeholderLabel.frame = CGRect(x: labelX, y: labelY, width: labelWidth, height: labelHeight)
        }
    }
    
    /// Adds a placeholder UILabel to this UITextView
    private func addPlaceholder(_ placeholderText: String) {
        let placeholderLabel = UILabel()
        
        placeholderLabel.text = placeholderText
        placeholderLabel.sizeToFit()
        
        placeholderLabel.font = self.font
        placeholderLabel.textColor = COLOR_APP_TEXT_MIDDLE //UIColor.lightGray
        placeholderLabel.tag = 100
        
        placeholderLabel.isHidden = !self.text.isEmpty
        
        self.addSubview(placeholderLabel)
        self.resizePlaceholder()
        self.delegate = self
    }
}
// ================
// UITableView
// ================
extension UITableView {
    func reloadData(completion:@escaping ()->()) {
        UIView.animate(withDuration: 0, animations: reloadData)
            { _ in completion() }
    }
}

// ================
// UICollectionView с динамической высотой
// ================
class DynamicHeightCollectionView: UICollectionView {
    override func layoutSubviews() {
        super.layoutSubviews()
        if !__CGSizeEqualToSize(bounds.size, self.intrinsicContentSize) {
            self.invalidateIntrinsicContentSize()
        }
    }
    
    override var intrinsicContentSize: CGSize {
        return contentSize
    }
}
class CollectionViewFlowLayout: UICollectionViewFlowLayout {
    var tempCellAttributesArray = [UICollectionViewLayoutAttributes]()
    let leftEdgeInset: CGFloat = 0
    
    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        let cellAttributesArray = super.layoutAttributesForElements(in: rect)
        //Oth position cellAttr is InConvience Emoji Cell, from 1st onwards info cells are there, thats why we start count from 2nd position.
        if(cellAttributesArray != nil && cellAttributesArray!.count > 1) {
            for i in 1..<(cellAttributesArray!.count) {
                let prevLayoutAttributes: UICollectionViewLayoutAttributes = cellAttributesArray![i - 1]
                let currentLayoutAttributes: UICollectionViewLayoutAttributes = cellAttributesArray![i]
                let maximumSpacing: CGFloat = 0
                let prevCellMaxX: CGFloat = prevLayoutAttributes.frame.maxX
                //UIEdgeInset 30 from left
                let collectionViewSectionWidth = self.collectionViewContentSize.width - leftEdgeInset
                let currentCellExpectedMaxX = prevCellMaxX + maximumSpacing + (currentLayoutAttributes.frame.size.width )
                if currentCellExpectedMaxX < collectionViewSectionWidth {
                    var frame: CGRect? = currentLayoutAttributes.frame
                    frame?.origin.x = prevCellMaxX + maximumSpacing
                    frame?.origin.y = prevLayoutAttributes.frame.origin.y
                    currentLayoutAttributes.frame = frame ?? CGRect.zero
                } else {
                    // self.shiftCellsToCenter()
                    currentLayoutAttributes.frame.origin.x = leftEdgeInset
                    //To Avoid InConvience Emoji Cell
                    if (prevLayoutAttributes.frame.origin.x != 0) {
                        currentLayoutAttributes.frame.origin.y = prevLayoutAttributes.frame.origin.y + prevLayoutAttributes.frame.size.height + 08
                    }
                }
                // _$l(currentLayoutAttributes.frame)
            }
            //_$l("Main For Loop End")
        }
        // self.shiftCellsToCenter()
        return cellAttributesArray
    }
    
    func shiftCellsToCenter() {
        if (tempCellAttributesArray.count == 0) {return}
        let lastCellLayoutAttributes = self.tempCellAttributesArray[self.tempCellAttributesArray.count-1]
        let lastCellMaxX: CGFloat = lastCellLayoutAttributes.frame.maxX
        let collectionViewSectionWidth = self.collectionViewContentSize.width - leftEdgeInset
        let xAxisDifference = collectionViewSectionWidth - lastCellMaxX
        if xAxisDifference > 0 {
            for each in self.tempCellAttributesArray{
                each.frame.origin.x += xAxisDifference/2
            }
        }
        
    }
}
