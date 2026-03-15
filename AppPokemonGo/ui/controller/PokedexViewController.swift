//
//  PokedexViewController.swift
//  AppPokemonGo
//
//  Created by Bruce Dickson on 07/03/26.
//

import UIKit
import Kingfisher

enum pokemonSections: String, CaseIterable {
    case CAPTURED = "Capturados"
    case NON_CAPTURED = "Não Capturados"
    
}

class PokedexViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    let coreDataPokemon = CoreDataPokemon()
    var capturedPokemons:[Pokemon] = []
    var nonCapturedPokemons:[Pokemon] = []
    let player = OggPlayer()
    

    override func viewDidLoad() {
        super.viewDidLoad()

        capturedPokemons = coreDataPokemon.getAllPokemons(isCaptured: true)
        nonCapturedPokemons = coreDataPokemon.getAllPokemons(isCaptured: false)
        print(capturedPokemons.count + nonCapturedPokemons.count)
        // Do any additional setup after loading the view.
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return pokemonSections.allCases.count
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        if section == pokemonSections.allCases.firstIndex(of: pokemonSections.CAPTURED) {
            return pokemonSections.CAPTURED.rawValue
        } else {
            return pokemonSections.NON_CAPTURED.rawValue
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        var currentItem:Pokemon
        if indexPath.section == pokemonSections.allCases.firstIndex(of: pokemonSections.CAPTURED) {
            currentItem = capturedPokemons[indexPath.row]
        } else {
            currentItem = nonCapturedPokemons[indexPath.row]
        }
        Task { @MainActor in
            await self.player.playOggFromWeb(filePath: currentItem.soundPath!)
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == pokemonSections.allCases.firstIndex(of: pokemonSections.CAPTURED) {
            return capturedPokemons.count
        } else {
            return nonCapturedPokemons.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        var currentItem:Pokemon
        if indexPath.section == pokemonSections.allCases.firstIndex(of: pokemonSections.CAPTURED) {
            currentItem = capturedPokemons[indexPath.row]
        } else {
            currentItem = nonCapturedPokemons[indexPath.row]
        }
        
        let cell = UITableViewCell(style: .default, reuseIdentifier: "pokeCell")
        cell.textLabel?.text = currentItem.name
        if let imageUrl = URL(string: currentItem.imagePath!) {
            cell.imageView?.kf.setImage(with: imageUrl, placeholder: UIImage(resource: .pokeball))
        }
        
        return cell
    }

    @IBAction func closePokedex(_ sender: Any) {
        dismiss(animated: true)
    }
    
}
