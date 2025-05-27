//
//  ConfirmApplicationRealtySalesResponse.swift
//  client
//
//  Created by Ualikhan Sabden on 25.12.2023.
//

import Foundation

struct ConfirmApplicationRealtySalesResponse: Codable {
    let status: String
    let data: [String] // Replace with the actual type of the "data" field
    let server: RealtyServerStatus
    let request: ConfirmApplicationRealtySalesRequest
}

struct ConfirmApplicationRealtySalesRequest: Codable {
    let query: ConfirmApplicationRealtySalesQuery
}

struct ConfirmApplicationRealtySalesQuery: Codable {
    let id: String
    let orderId: String
}

//{{base_url}}/realty/my/1/orders/1/confirm post
extension ConfirmApplicationRealtySalesResponse {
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
