//
//  SalePageRealtySalesResponse.swift
//  client
//
//  Created by Ualikhan Sabden on 25.12.2023.
//

import Foundation

struct SalePageRealtySalesResponse: Codable {
    let status: String
    let data: [String] // Replace with the actual type of the "data" field
    let server: RealtyServerStatus
    let request: SalePageRealtySalesRequest
}

struct SalePageRealtySalesRequest: Codable {
    let query: SalePageRealtySalesQuery
}

struct SalePageRealtySalesQuery: Codable {
    let id: String
}

//{{base_url}}/realty/my/1 get
extension SalePageRealtySalesResponse {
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
