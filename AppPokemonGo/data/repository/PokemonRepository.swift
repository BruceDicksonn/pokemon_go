//
//  PokemonRepository.swift
//  AppPokemonGo
//
//  Created by Bruce Dickson on 08/03/26.
//

import Foundation
import UIKit

class PokemonRepository {
    let url = "https://pokeapi.co/api/v2/pokemon"
    let encoder = JSONEncoder()
    let decoder = JSONDecoder()
    
    func getCountPokemon() async -> Int {
        do {
            let url = URL(string: url)
            if let url {
                let (data,response) = try await URLSession.shared.data(from: url)
                
                guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                    throw URLError(.badServerResponse)
                }
                
                return try decoder.decode(PaginationResponse.self, from: data).count
            }
        } catch {
            print(error)
        }
        return 0
    }
        
    func fetchMorePokemon(offset:Int) async -> PaginationResponse? {
        let count = await getCountPokemon()
        if offset >= count { return nil }
        do {
            let url = URL(string: "\(url)?limit=150&offset=\(offset)")
            if let url {
                let (data,response) = try await URLSession.shared.data(from: url)
                
                guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                    throw URLError(.badServerResponse)
                }
                
                return try decoder.decode(PaginationResponse.self, from: data)
            }
        } catch {
            print(error)
        }
        return nil
    }
    
    func fetchAllPokemons() async -> PaginationResponse? {
        do {
            let url = URL(string: "\(url)?limit=150")
            if let url {
                let (data,response) = try await URLSession.shared.data(from: url)
                
                guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                    throw URLError(.badServerResponse)
                }
                
                return try decoder.decode(PaginationResponse.self, from: data)
            }
        } catch {
            print(error)
        }
        return nil
    }
    
    func fetchPokemon(path:String) async -> PokemonResponse? {
        do {
            
            let url = URL(string: path)

            if let url {
                let (data,response) = try await URLSession.shared.data(from: url)
                
                guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                    throw URLError(.badServerResponse)
                }
                
                return try decoder.decode(PokemonResponse.self, from: data)
            }
        } catch {
            print(error)
        }
        return nil
    }
}
