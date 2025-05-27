//
//  SalesPageRealtyBuyResponse.swift
//  client
//
//  Created by Ualikhan Sabden on 25.12.2023.
//

import Foundation

struct SalesPageRealtyBuyResponse: Codable {
    let status: String
    let data: SalesPageRealtyBuyData
    let server: RealtyServerStatus
    let request: SalesPageRealtyBuyRequest
}

struct SalesPageRealtyBuyData: Codable {
    let items: [SalesPageRealtyBuyItem]
    let ids: [Int]?
}

struct SalesPageRealtyBuyItem: Codable {
    // Define the properties for the SalesPageItem as needed
}

struct SalesPageRealtyBuyRequest: Codable {
    let query: SalesPageRealtyBuyQuery
}

struct SalesPageRealtyBuyQuery: Codable {
    let id: String
}

//{{base_url}}/realty/1 get SalesPageRealtyBuyRequest
extension SalesPageRealtyBuyResponse {
    static func jsonExample() -> String {
     """
            {
                "status": "ok",
                "data": [],
                "server": {
                    "active": true
                },
                "request": {
                    "query": {
                        "id": "1"
                    }
                }
            }
     """
    }
}
