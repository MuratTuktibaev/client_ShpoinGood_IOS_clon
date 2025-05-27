//
//  CancelApplicationRealtySalesResponse.swift
//  client
//
//  Created by Ualikhan Sabden on 25.12.2023.
//

import Foundation

struct CancelApplicationRealtySalesResponse: Codable {
    let status: String
    let data: [String]
    let server: RealtyServerStatus
    let request: CancelApplicationRealtySalesRequest
}

struct CancelApplicationRealtySalesRequest: Codable {
    let query: CancelApplicationRealtySalesQuery
}

struct CancelApplicationRealtySalesQuery: Codable {
    let id: String
    let orderId: String
}

//{{base_url}}/realty/my/1/orders/1/cancel post
extension CancelApplicationRealtySalesResponse {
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
                        "id": "1",
                        "orderId": "1"
                    }
                }
            }
            """
    }
}
