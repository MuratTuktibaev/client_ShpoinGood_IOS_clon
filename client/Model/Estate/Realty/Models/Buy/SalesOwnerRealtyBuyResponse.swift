//
//  SalesOwnerRealtyBuyResponse.swift
//  client
//
//  Created by Ualikhan Sabden on 25.12.2023.
//

import Foundation

struct SalesOwnerRealtyBuyResponse: Codable {
    let status: String
    let data: [SalesOwnerRealtyBuyItem]
    let server: RealtyServerStatus
    let request: SalesOwnerRealtyBuyRequest
}

struct SalesOwnerRealtyBuyItem: Codable {
    // Define the properties for the SalesOwnerRealtyItem as needed
}

struct SalesOwnerRealtyBuyRequest: Codable {
    let query: SalesOwnerRealtyBuyQuery
}

struct SalesOwnerRealtyBuyQuery: Codable {
    let id: String
}


//{{base_url}}/realty/1/owner post body SalesOwnerRealtyBuyRequest

extension SalesOwnerRealtyBuyResponse {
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
