//
//  ComplaintRealtyResponse.swift
//  client
//
//  Created by Ualikhan Sabden on 25.12.2023.
//

import Foundation

struct ComplaintRealtyBuyResponse: Codable {
    let status: String
    let data: [ComplaintRealtyBuyItem]
    let server: RealtyServerStatus
    let request: ComplaintRealtyBuyRequest
}

struct ComplaintRealtyBuyItem: Codable {
    // Define the properties for the ComplaintRealtyItem as needed
}

struct ComplaintRealtyBuyRequest: Codable {
    let query: ComplaintRealtyBuyQuery
}

struct ComplaintRealtyBuyQuery: Codable {
    let id: String
}
//{{base_url}}/realty/1/complaint post ComplaintRealtyBuyRequest
extension ComplaintRealtyBuyResponse {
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
