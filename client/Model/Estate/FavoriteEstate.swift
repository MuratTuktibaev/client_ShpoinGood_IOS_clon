//
//  FavoriteEstate.swift
//  client
//
//  Created by Nurlan Baimbetov on 28.06.2023.
//

import Foundation
import UIKit

// Определение протокола, который должны реализовать оба класса
protocol FavoriteProtocol {
    func getSavedFavoriteList() -> Array<[String: Any]>
    func saveFavoriteList(favorite_list: Array<[String: Any]>)
}

public class FavoriteEstate: FavoriteProtocol {
    let FAVORITE_REQUEST_PATH = "/mobile/favorite"
    
    public func getFavoriteRequestUrl() -> String {
        var url = GloVar.shared.getPref(key: PREF_ESTATE_CURRENT_COUNTRY_URL, def: DEFAULT_COUNTRY_URL)
        if url == "" {
            url = DEFAULT_COUNTRY_URL
        }
        url = url + self.FAVORITE_REQUEST_PATH
        return url
    }
    
    public func getSavedFavoriteList() -> Array<[String: Any]> {
        var favorite_list = Array<[String: Any]>()
        
        let favorite_list_str = GloVar.shared.getPref(key: PREF_ESTATE_FAVORITE_LIST_JSON, def: "[]")
        do {
            favorite_list = try json_str_to_array(string: favorite_list_str)
        } catch {
            favorite_list = Array<[String: Any]>()
        }
        
        return favorite_list
    }
    
    public func saveFavoriteList(favorite_list: Array<[String: Any]>) {
        GloVar.shared.setPref(key: PREF_ESTATE_FAVORITE_LIST_JSON, value: array_to_json_str(from: favorite_list)!)
    }
}

public class FavoriteRealty: FavoriteProtocol {
    let FAVORITE_REQUEST_PATH = "/mobile/favorite"
    
    public func getFavoriteRequestUrl() -> String {
        var url = GloVar.shared.getPref(key: PREF_ESTATE_CURRENT_COUNTRY_URL, def: DEFAULT_COUNTRY_URL)
        if url == "" {
            url = DEFAULT_COUNTRY_URL
        }
        url = url + self.FAVORITE_REQUEST_PATH
        return url
    }
    
    public func getSavedFavoriteList() -> Array<[String: Any]> {
        var favorite_list = Array<[String: Any]>()
        
        let favorite_list_str = GloVar.shared.getPref(key: PREF_REALTY_FAVORITE_LIST_JSON, def: "[]")
        do {
            favorite_list = try json_str_to_array(string: favorite_list_str)
        } catch {
            favorite_list = Array<[String: Any]>()
        }
        
        return favorite_list
    }
    
    public func saveFavoriteList(favorite_list: Array<[String: Any]>) {
        GloVar.shared.setPref(key: PREF_REALTY_FAVORITE_LIST_JSON, value: array_to_json_str(from: favorite_list)!)
    }
}
