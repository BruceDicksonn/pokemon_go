//
//  PokemonResponse.swift
//  AppPokemonGo
//
//  Created by Bruce Dickson on 08/03/26.
//
import UIKit

struct PaginationResponse: Codable {
    let count:Int
    let next:String?
    let previous:String?
    let results:[ResultPaginationResponse]
}

struct ResultPaginationResponse: Codable {
    let name:String
    let url:String
}

struct AbilityResponse: Codable {
    let ability:[String:String]?
    let is_hidden:Bool?
    let slot:Int?
}

struct CriesResponse: Codable {
    let latest:String?
    let legacy:String?
}

struct FormResponse:Codable {
    let name:String?
    let url:String?
}

struct SpriteResponse: Codable {
    let back_default:String?
    let back_female:String?
    let back_shiny:String?
    let back_shiny_female:String?
    let front_default:String?
    let front_female:String?
    let front_shiny:String?
    let front_shiny_female:String?
}

struct PokemonResponse: Codable {
    let abilities:[AbilityResponse]
    let cries:CriesResponse
    let forms:[FormResponse]
    let height:Double?
    let id: Int?
    let name:String
    let order:Int?
    let weight:Double?
    let sprites:SpriteResponse

}
