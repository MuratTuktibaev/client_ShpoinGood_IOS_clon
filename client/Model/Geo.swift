//
//  Geo.swift
//  client
//
//  Created by Nurlan Baimbetov on 24.06.2022.
//

import Foundation
import UIKit

public class Geo {
    let GEO_REQUEST_PATH = "/mobile/geo"
    
    public func getGeoRequestUrl() -> String {
        var url = GloVar.shared.getPref(key: PREF_CURRENT_COUNTRY_URL, def: DEFAULT_COUNTRY_URL)
        if url == "" {
            url = DEFAULT_COUNTRY_URL
        }
        url = url + self.GEO_REQUEST_PATH
        return url
    }
    
    public func saveCurrentCity(city: [String: Any]) {
        GloVar.shared.setPref(key: PREF_CURRENT_CITY_JSON, value: object_to_json_str(from: city)!)
    }
    
    public func getSavedCurrentCity() -> [String: Any] {
        var city = [String: Any]()
        
        let address_str = GloVar.shared.getPref(key: PREF_CURRENT_CITY_JSON, def: "{\"error\": true}")
        
        do {
            city = try json_str_to_object(string: address_str)
        } catch {
            city = [String: Any]()
            city["error"] = true
        }
        
        return city
    }
    
    public func saveDefaultDeliveryAddress(address: [String: Any]) {
        GloVar.shared.setPref(key: PREF_DEFAULT_DELIVERY_ADDRESS_JSON, value: object_to_json_str(from: address)!)
        
        do {
            var delivery_address_list = try json_str_to_array(string: GloVar.shared.getPref(key: PREF_DELIVERY_ADDRESS_LIST_JSON, def: "[]"))
            
            var find_address_index = -1
            if delivery_address_list.count > 0 {
                for i in 0...delivery_address_list.count - 1 {
                    if (
                        address["country_id"] is NSNull ||
                        delivery_address_list[i]["country_id"] is NSNull
                    ) {
                        
                    } else {
                        if (
                            address["address"] as! String == delivery_address_list[i]["address"] as! String &&
                            address["short"] as! String == delivery_address_list[i]["short"] as! String &&
                            address["city"] as! String == delivery_address_list[i]["city"] as! String &&
                            address["country_iso"] as! String == delivery_address_list[i]["country_iso"] as! String
                        ) {
                            find_address_index = i
                            break
                        }
                    }
                }
            }
            
            if (find_address_index == -1) {
                delivery_address_list.append(address)
            } else {
                delivery_address_list[find_address_index] = address
            }
            GloVar.shared.setPref(key: PREF_DELIVERY_ADDRESS_LIST_JSON, value: array_to_json_str(from: delivery_address_list)!)

        } catch {
            GloVar.shared.setPref(key: PREF_DELIVERY_ADDRESS_LIST_JSON, value: "")
        }
    }
    
    public func getDefaultDeliveryAddress() -> [String: Any] {
        var address = [String: Any]()
        
        let address_str = GloVar.shared.getPref(key: PREF_DEFAULT_DELIVERY_ADDRESS_JSON, def: "{\"error\": true}")
        do {
            address = try json_str_to_object(string: address_str)
        } catch {
            address = [String: Any]()
            address["error"] = true
        }
        
        return address
    }

    public func saveDeliveryAddressList(address_list: Array<[String: Any]>) {
        GloVar.shared.setPref(key: PREF_DELIVERY_ADDRESS_LIST_JSON, value: array_to_json_str(from: address_list)!)
    }
    
    public func getDeliveryAddressList() -> Array<[String: Any]> {
        var address_list = Array<[String: Any]>()
        
        let address_list_str = GloVar.shared.getPref(key: PREF_DELIVERY_ADDRESS_LIST_JSON, def: "[]")
        do {
            address_list = try json_str_to_array(string: address_list_str)
        } catch {
            address_list = Array<[String: Any]>()
        }
        
        return address_list
    }
    
    public func getAddressByCoordinatesFromServer(
        activity: UIViewController,
        params: Any,
        success: @escaping ([String: Any]?) -> Void,
        error: @escaping (String) -> Void
    ) {
        print("---------- /mobile/geo/coordinates")
        let server = Server()
        server.sendRequestToServer(
            url_string: GloVar.shared.getPref(key: PREF_CURRENT_COUNTRY_URL, def: DEFAULT_COUNTRY_URL) + "/mobile/geo/coordinates",
            req_type: "POST",
            req: params,
            headers: server.createDefaultHeaders(),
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
                        
                        var data: [String: Any]? = nil
                        if result["data"] is NSNull {
                            data = nil
                        } else {
                            data = (result["data"] as! [String: Any])
                        }
                        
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
    
    public func getCityByTextFromServer(
        activity: UIViewController,
        url: String,
        params: Any,
        success: @escaping (Array<[String: Any]>) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: url + "/mobile/geo/city",
            req_type: "POST",
            req: params,
            headers: server.createDefaultHeaders(),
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
                        
                        let data = result["data"] as! Array<[String: Any]>
                        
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
    
    public func getAddressByTextFromServer(
        activity: UIViewController,
        url: String,
        params: Any,
        success: @escaping (Array<[String: Any]>) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: url + "/mobile/geo/address",
            req_type: "POST",
            req: params,
            headers: server.createDefaultHeaders(),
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
                        
                        let data = result["data"] as! Array<[String: Any]>
                        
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
    
    public func getAddressByTextSuggestFromServer(
        activity: UIViewController,
        url: String,
        params: Any,
        success: @escaping (Array<[String: Any]>) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: url + "/mobile/geo/suggest",
            req_type: "POST",
            req: params,
            headers: server.createDefaultHeaders(),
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
                        
                        let data = result["data"] as! Array<[String: Any]>
                        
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
    
    public func getAddressByTextSuggestDetailFromServer(
        activity: UIViewController,
        url: String,
        params: Any,
        success: @escaping ([String: Any]) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: url + "/mobile/geo/detail",
            req_type: "POST",
            req: params,
            headers: server.createDefaultHeaders(),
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
}
