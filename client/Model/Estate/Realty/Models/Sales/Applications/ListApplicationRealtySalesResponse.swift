//
//  ListApplicationRealtySalesResponse.swift
//  client
//
//  Created by Ualikhan Sabden on 25.12.2023.
//

import Foundation

struct ListApplicationRealtySalesResponse: Codable {
    let status: String
    let data: [String] // Replace with the actual type of the "data" field
    let server: RealtyServerStatus
    let request: ListApplicationRealtySalesRequest
}

struct ListApplicationRealtySalesRequest: Codable {
    let query: ListApplicationRealtySalesQuery
}

struct ListApplicationRealtySalesQuery: Codable {
    let id: String
}

//{{base_url}}/realty/my post
extension ListApplicationRealtySalesResponse {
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
