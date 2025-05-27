//
//  Country.swift
//  client
//
//  Created by Nurlan Baimbetov on 22.06.2022.
//

import Foundation
import UIKit

public class Country {
    let COUNTRY_REQUEST_PATH = "/mobile/countries"
    
    public func getCountryRequestUrl() -> String {
        var url = GloVar.shared.getPref(key: PREF_CURRENT_COUNTRY_URL, def: DEFAULT_COUNTRY_URL)
        if url == "" {
            url = DEFAULT_COUNTRY_URL
        }
        url = url + self.COUNTRY_REQUEST_PATH
        return url
    }
    
    public func getPhoneCountryCode() -> String {
        return GloVar.shared.getPref(key: PREF_COUNTRY_CODE_PHONE, def: "")
    }
    
    public func saveCountryList(country_list: String) {
        GloVar.shared.setPref(key: PREF_COUNTRY_LIST_JSON, value: country_list)
    }
    
    public func getSavedCountryList() -> Array<[String: Any]> {
        var country_list = Array<[String: Any]>()
        
        let country_list_str = GloVar.shared.getPref(key: PREF_COUNTRY_LIST_JSON, def: "[]")
        do {
            country_list = try json_str_to_array(string: country_list_str)
        } catch {
            country_list = Array<[String: Any]>()
        }
        
        return country_list
    }
    
    public func getCountryByCode(country_code: String) -> [String: Any] {
        var country = [String: Any]()
        
        let country_list_str = GloVar.shared.getPref(key: PREF_COUNTRY_LIST_JSON, def: "[]")
        do {
            let country_list = try json_str_to_array(string: country_list_str)
            if country_code != "" {
                var is_finded = false
                for i in 0...country_list.count - 1 {
                    if country_list[i]["iso"] as! String == country_code {
                        country = country_list[i]
                        is_finded = true
                        break
                    }
                }
                
                if is_finded == false {
                    country = [String: Any]()
                    country["error"] = true
                    return country
                }
                
            } else {
                country["error"] = true
                return country
            }
        } catch {
            country = [String: Any]()
            country["error"] = true
        }
        
        return country
    }
    
    public func getCountryByIndex(index: Int) -> [String: Any] {
        var country = [String: Any]()
        
        let country_list_str = GloVar.shared.getPref(key: PREF_COUNTRY_LIST_JSON, def: "[]")
        do {
            let country_list = try json_str_to_array(string: country_list_str)
            if country_list.count > 0 {
                country = country_list[index]
                return country
            }
        } catch {
            country = [String: Any]()
            country["error"] = true
        }
        
        return country
    }

    public func getCountryByUrl(url: String) -> [String: Any] {
        var country = [String: Any]()
        
        let country_list_str = GloVar.shared.getPref(key: PREF_COUNTRY_LIST_JSON, def: "[]")
        do {
            let country_list = try json_str_to_array(string: country_list_str)
            if url != "" {
                for i in 0...country_list.count - 1 {
                    if country_list[i]["domain_api"] as! String == url {
                        country = country_list[i]
                        break
                    }
                }
            } else {
                country["error"] = true
                return country
            }
        } catch {
            country = [String: Any]()
            country["error"] = true
        }
        
        return country
    }
    
    public func saveDefaultAsCurrentCountry(success: @escaping ([String: Any]?) -> Void, wrong: @escaping (String) -> Void) {
        if DEFAULT_COUNTRY_URL == "" {
            wrong("default url is empty")
            return
        }
        
        let country = self.getCountryByUrl(url: DEFAULT_COUNTRY_URL)
        if country.keys.contains("error") {
            wrong("Selected url not found in country list(" + DEFAULT_COUNTRY_URL + ")")
            return
        }
        
        GloVar.shared.setPref(key: PREF_CURRENT_COUNTRY_JSON, value: object_to_json_str(from: country)!)
        GloVar.shared.setPref(key: PREF_CURRENT_COUNTRY_URL, value: country["domain_api"] as! String)
        
        success(country)
    }
    
    public func saveCurrentCountry(country: [String: Any]) {
        GloVar.shared.setPref(key: PREF_CURRENT_COUNTRY_JSON, value: object_to_json_str(from: country)!)
        GloVar.shared.setPref(key: PREF_CURRENT_COUNTRY_URL, value: country["domain_api"] as! String)
        
        //GloVar.shared.setPref(key: PREF_CABINET_TOKEN, value: "")
    }
    
    public func getCurrentCountry() -> [String: Any] {
        var country = [String: Any]()
        
        let country_str = GloVar.shared.getPref(key: PREF_CURRENT_COUNTRY_JSON, def: "")
        if country_str != "" {
            do {
                country = try json_str_to_object(string: country_str)
            } catch {
                country = [String: Any]()
                country["error"] = true
            }
        } else {
            country = [String: Any]()
            country["error"] = true
        }
        
        return country
    }
    
    public func getCountryListFromServer(
        activity: UIViewController,
        params: Any,
        success: @escaping (Array<[String: Any]>) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: self.getCountryRequestUrl(),
            req_type: "GET",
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
                        // Получаем список стран
                        GloVar.shared.setPref(key: PREF_COUNTRY_LIST_JSON, value: array_to_json_str(from: data)!)
                        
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
    
    public func getCountryListByUrlFromServer(
        activity: UIViewController,
        url: String,
        params: Any,
        success: @escaping (Array<[String: Any]>) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: url,
            req_type: "GET",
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
                        // Получаем список стран
                        GloVar.shared.setPref(key: PREF_COUNTRY_LIST_JSON, value: array_to_json_str(from: data)!)
                        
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
    
    public func getAllCountryListFromServer(
        activity: UIViewController,
        params: Any,
        success: @escaping (Array<[String: Any]>) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: self.getCountryRequestUrl() + "/all",
            req_type: "GET",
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
}
