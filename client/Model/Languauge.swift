//
//  Languauge.swift
//  client
//
//  Created by Nurlan Baimbetov on 24.06.2022.
//

import Foundation
import UIKit

public class Language {
    let LANGUAGE_REQUEST_PATH = "/mobile/languages"
    
    public func getLanguageRequestUrl() -> String {
        var url = GloVar.shared.getPref(key: PREF_CURRENT_COUNTRY_URL, def: DEFAULT_COUNTRY_URL)
        if url == "" {
            url = DEFAULT_COUNTRY_URL
        }
        url = url + self.LANGUAGE_REQUEST_PATH
        return url
    }
    
    public func saveLanguageList(language_list: String) {
        GloVar.shared.setPref(key: PREF_CURRENT_COUNTRY_LANGUAGE_LIST_JSON, value: language_list)
    }
    
    public func getSavedCurrentLanguageList() -> Array<[String: Any]> {
        var language_list = Array<[String: Any]>()
        
        let language_list_str = GloVar.shared.getPref(key: PREF_CURRENT_COUNTRY_LANGUAGE_LIST_JSON, def: "[]")
        do {
            language_list = try json_str_to_array(string: language_list_str)
        } catch {
            language_list = Array<[String: Any]>()
        }
        
        return language_list
    }
    
    public func getCurrentLanguage(default_language: String) -> String {
        return GloVar.shared.getPref(key: PREF_LOCALE, def: default_language)
    }
    
    public func getCurrentLanguageJson(default_language: String) -> String {
        return GloVar.shared.getPref(key: PREF_CURRENT_COUNTRY_LANGUAGE_JSON, def: default_language)
    }
    
    public func setCurrentLanguage(language_json: [String: Any]) {
        GloVar.shared.setPref(key: PREF_LOCALE, value: language_json["url"] as! String)
        GloVar.shared.setPref(key: PREF_CURRENT_COUNTRY_LANGUAGE_JSON, value: object_to_json_str(from: language_json)!)
        LanguageManager.setAppleLanguageTo(lang: language_json["url"] as! String)
    }

    public func getLanguageListFromServer(
        activity: UIViewController,
        params: Any,
        success: @escaping (Array<[String: Any]>) -> Void,
        error: @escaping (String) -> Void
    ) {
        
        let server = Server()
        server.sendRequestToServer(
            url_string: self.getLanguageRequestUrl(),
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
