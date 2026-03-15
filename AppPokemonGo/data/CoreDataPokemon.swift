//
//  CoreDataPokemon.swift
//  AppPokemonGo
//
//  Created by Bruce Dickson on 06/03/26.
//

import Foundation
import CoreData
import UIKit

class CoreDataPokemon {
    let repository = PokemonRepository()
    private let context = (UIApplication.shared.delegate as! AppDelegate)
        .persistentContainer.viewContext
    
    func getAllPokemons() -> [Pokemon] {
        do {
            let response = try context.fetch( Pokemon.fetchRequest() ) as! [Pokemon]
            return response
        } catch { print(error) }
        return []
    }
    
    func getAllPokemons(isCaptured:Bool) -> [Pokemon] {
        do {
            let request = Pokemon.fetchRequest()
            request.predicate = NSPredicate(format: "isCaptured == %@", isCaptured as NSNumber)
            let response = try context.fetch(request) as [Pokemon]
            return response
        } catch {
            print(error)
        }
        return []
    }
    
    func countPokemonsInDatabase() -> Int {
        let count = getAllPokemons().count
        return count
    }
    
    func fetchPokemons() async {
        if let paginationResponse = await repository.fetchAllPokemons() {
            for item in paginationResponse.results {
                if let response = await repository.fetchPokemon(path: item.url) {
                    if let imageRes = response.sprites.front_default {
                        createPokemon(name: response.name, imagePath: imageRes, soundPath: response.cries.latest ?? "", isCaptured: false)
                    }

                }
            }
        }
    }
    
    func createAllPokemons() async {
        
        if countPokemonsInDatabase() > 0 {
            return
        }
        
        await fetchPokemons()
    }
    
    func createMorePokemon() async -> Int {
        let offset = countPokemonsInDatabase()
        if let paginationResponse = await repository.fetchMorePokemon(offset: offset) {
            for item in paginationResponse.results {
                if let response = await repository.fetchPokemon(path: item.url) {
                    createPokemon(
                        name: response.name,
                        imagePath: response.sprites.front_default ?? response.sprites.front_shiny ?? "",
                        soundPath: response.cries.latest ?? "",
                        isCaptured: false)
                }
            }
        }
        return countPokemonsInDatabase()
    }
    
    func canCreateMorePokemon() async -> Bool {
        let countInDatabase = countPokemonsInDatabase()
        let limit = await repository.getCountPokemon()
        return limit > countInDatabase
    }
    
    func createPokemon(name:String, imagePath:String, soundPath:String, isCaptured:Bool) {
        let pokemon = Pokemon(context: context)
        
        pokemon.name = name
        pokemon.imagePath = imagePath
        pokemon.soundPath = soundPath
        pokemon.isCaptured = isCaptured
        
        savePokemon(pokemon: pokemon)
    }
    
    func savePokemon(pokemon: Pokemon) {
        do {
            try context.save()
        } catch {
            print(error)
        }
    }
    
}
