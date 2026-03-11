//
//  PokemonAnnotation.swift
//  AppPokemonGo
//
//  Created by Bruce Dickson on 07/03/26.
//

import Foundation
import MapKit

class PokemonAnnotation: NSObject,MKAnnotation {
    var coordinate: CLLocationCoordinate2D
    var pokemon: Pokemon
    
    init(coordinate: CLLocationCoordinate2D, pokemon: Pokemon) {
        self.coordinate = coordinate
        self.pokemon = pokemon
    }
}
