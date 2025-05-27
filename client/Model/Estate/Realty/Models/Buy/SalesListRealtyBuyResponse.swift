//
//  SalesListRealtyBuyResponse.swift
//  client
//
//  Created by Ualikhan Sabden on 25.12.2023.
//

import Foundation

public struct SalesListRealtyBuyResponse: Codable {
    let status: String?
    let data: SalesListRealtyBuyData?
    let server: RealtyServerStatus?
    let request: SalesListRealtyBuyRequest?
}

public struct SalesListRealtyBuyData: Codable {
    let items: [SalesListRealtyBuyItem]
    let ids: [Int]?
    let filtersShort: [SalesListRealtyBuyFilter]
    let filters: [SalesListRealtyBuyFilter]
    let totalCount: Int
    let pageCount: Int
    let pageCurrent: Int
    let pageSize: Int
}

public struct SalesListRealtyBuyItem: Codable {
    let id: Int
    let countryId: Int
    let price: Int
    let priceLabel: String
    let verified: Bool
    let images: [String]
    let address: String
    let lat: String
    let lng: String
    let properties: [String]
    
    private enum CodingKeys: String, CodingKey {
        case countryId = "country_id"
        case priceLabel = "price_label"
        case price, id, verified, images, address, lat, lng, properties
    }
}

public struct SalesListRealtyBuyFilter: Codable {
    let key: String
    let type: String
    let name: String
    let value: SalesListRealtyBuyFilterValue?
    let items: [SalesListFilterRealtyBuyItem]?
    let disabled: Bool
}

public struct SalesListRealtyBuyFilterValue: Codable {
    let from: Int?
    let to: Int?
}

public struct SalesListFilterRealtyBuyItem: Codable {
    let id: Int
    let name: String
}

public struct SalesListRealtyBuyRequest: Codable {
    let body: SalesListRealtyBuyRequestBody
}

public struct SalesListRealtyBuyRequestBody: Codable {
    let page: Int
    let pageSize: Int
    let type: String?
    let price: SalesListRealtyBuyFilterValue?
    let area: SalesListRealtyBuyFilterValue?
}

// {{base_url}}/realty post body SalesListRealtyBuyRequest
extension SalesListRealtyBuyResponse {
    static func jsonExample() -> String {
        """
            {
                "status": "ok",
                "data": {
                    "items": [
                        {
                            "id": 1,
                            "country_id": 1,
                            "price": 73000000,
                            "price_label": "73 000 000 ₽",
                            "verified": false,
                            "images": [],
                            "address": "Московская область улица Кирова, 32",
                            "lat": "55.918362",
                            "lng": "36.874298",
                            "properties": [
                                "Квартира",
                                "1 room",
                                "50 м²",
                                "1 from 6 floor"
                            ]
                        },
                        {
                            "id": 2,
                            "country_id": 1,
                            "price": 25600000,
                            "price_label": "25 600 000 ₽",
                            "verified": false,
                            "images": [],
                            "address": "Московская область Кирова, 20",
                            "lat": "55.918362",
                            "lng": "36.874298",
                            "properties": [
                                "Дом, дача",
                                "4 room",
                                "90 м²",
                                "Floors 1"
                            ]
                        }
                    ],
                    "ids": null,
                    "filters_short": [
                        {
                            "key": "type",
                            "type": "radio",
                            "name": "Type",
                            "value": null,
                            "items": [
                                {
                                    "id": 12,
                                    "name": "Квартира"
                                },
                                {
                                    "id": 11,
                                    "name": "Часть дома"
                                },
                                {
                                    "id": 10,
                                    "name": "Дом, дача"
                                },
                                {
                                    "id": 13,
                                    "name": "Cottage"
                                },
                                {
                                    "id": 14,
                                    "name": "Commercial"
                                }
                            ]
                        },
                        {
                            "key": "price",
                            "type": "range",
                            "name": "Price",
                            "value": {
                                "from": null,
                                "to": null
                            }
                        },
                        {
                            "key": "area",
                            "type": "range",
                            "name": "Area",
                            "value": {
                                "from": null,
                                "to": null
                            }
                        }
                    ],
                    "filters": [
                        {
                            "key": "city_id",
                            "type": "dictionary",
                            "name": "Город",
                            "value": null,
                            "id": null,
                            "disabled": false
                        },
                        {
                            "key": "type",
                            "type": "radio",
                            "name": "Type",
                            "value": null,
                            "items": [
                                {
                                    "id": 12,
                                    "name": "Квартира"
                                },
                                {
                                    "id": 11,
                                    "name": "Часть дома"
                                },
                                {
                                    "id": 10,
                                    "name": "Дом, дача"
                                },
                                {
                                    "id": 13,
                                    "name": "Cottage"
                                },
                                {
                                    "id": 14,
                                    "name": "Commercial"
                                }
                            ],
                            "disabled": false
                        },
                        {
                            "key": "room_count",
                            "type": "range",
                            "name": "Room Count",
                            "value": null,
                            "disabled": false
                        },
                        {
                            "key": "price",
                            "type": "range",
                            "name": "Price",
                            "value": {
                                "from": null,
                                "to": null
                            },
                            "disabled": false
                        },
                        {
                            "key": "area",
                            "type": "range",
                            "name": "Area",
                            "value": {
                                "from": null,
                                "to": null
                            },
                            "disabled": false
                        },
                        {
                            "key": "floor",
                            "type": "range_plus",
                            "name": "Floor",
                            "value": null,
                            "disabled": false
                        },
                        {
                            "key": "finished",
                            "type": "radio",
                            "name": "Finished",
                            "value": null,
                            "disabled": false
                        },
                        {
                            "key": "year",
                            "type": "radio",
                            "name": "Year",
                            "value": null,
                            "items": [
                                {
                                    "id": 10,
                                    "name": "Prev"
                                },
                                {
                                    "id": 11,
                                    "name": "2023"
                                },
                                {
                                    "id": 12,
                                    "name": "2024"
                                },
                                {
                                    "id": 13,
                                    "name": "2025"
                                },
                                {
                                    "id": 14,
                                    "name": "2026"
                                },
                                {
                                    "id": 15,
                                    "name": "2027"
                                },
                                {
                                    "id": 16,
                                    "name": "2028"
                                },
                                {
                                    "id": 17,
                                    "name": "2029"
                                }
                            ],
                            "disabled": false
                        },
                        {
                            "key": "quarter",
                            "type": "radio",
                            "name": "Quarter",
                            "value": null,
                            "items": [
                                {
                                    "id": 1,
                                    "name": "1"
                                },
                                {
                                    "id": 2,
                                    "name": "2"
                                },
                                {
                                    "id": 3,
                                    "name": "3"
                                },
                                {
                                    "id": 4,
                                    "name": "4"
                                }
                            ],
                            "disabled": false
                        },
                        {
                            "key": "repair",
                            "type": "radio",
                            "name": "Repair",
                            "value": null,
                            "items": [
                                {
                                    "id": 11,
                                    "name": "With Repair"
                                },
                                {
                                    "id": 10,
                                    "name": "Without Repair"
                                }
                            ],
                            "disabled": false
                        },
                        {
                            "key": "year",
                            "type": "range",
                            "name": "Year",
                            "value": null,
                            "disabled": false
                        }
                    ],
                    "total_count": 2,
                    "page_count": 1,
                    "page_current": 1,
                    "page_size": 20
                },
                "server": {
                    "active": true
                },
                "request": {
                    "body": {
                        "page": 1,
                        "page_size": 20,
                        "type": null,
                        "price": {
                            "from": null,
                            "to": null
                        },
                        "area": {
                            "from": null,
                            "to": null
                        }
                    }
                }
            }
    """
    }
}
