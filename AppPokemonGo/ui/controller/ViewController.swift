//
//  ViewController.swift
//  AppPokemonGo
//
//  Created by Bruce Dickson on 03/03/26.
//

import UIKit
import MapKit
import SwiftUI
import Kingfisher

class ViewController: UIViewController, MKMapViewDelegate, CLLocationManagerDelegate {
    
    let alert = UIAlertController(title: "Location Permission", message: "You need allow location permissions for hunter pokemons!", preferredStyle: .actionSheet)
    let locationManager = CLLocationManager()
    var contador = 0
    let coreDataPokemon = CoreDataPokemon()
    let repository = PokemonRepository()
    var pokemons:[Pokemon] = []
    var player = OggPlayer()
    let alertMessage = UIAlertController(title: "", message: "", preferredStyle: .alert)
    var progressAlert = UIAlertController(title: "Preparando tudo...", message: "Aguarde enquanto trazemos os Pokemons ao plano terreno. \n\nNão se preocupe, isso só acontece uma vez. Mantenha sua conexão com a internet.", preferredStyle: .alert)
    
    @IBOutlet weak var map: MKMapView!
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if contador == 5 {
            locationManager.stopUpdatingLocation()
            fetchMorePokemonIfNecessary()
        }
        contador += 1
        configureMapView()
    }
    
    func mapView(_ mapView: MKMapView, viewFor annotation: any MKAnnotation) -> MKAnnotationView? {
        
        let view = MKAnnotationView(annotation: annotation, reuseIdentifier: nil)
        
        if annotation is MKUserLocation {
            view.image = .player
        } else {
            
            let pokemon = (annotation as! PokemonAnnotation).pokemon
            
            if let url = URL(string: pokemon.imagePath!){
                let resources = KF.ImageResource(downloadURL: url)
                KingfisherManager.shared.retrieveImage(with: resources){ result in
                    switch result {
                    case .success(let value):
                        // garante que a mudança só deve ocorrer na thread principal
                        Task { @MainActor in
                            view.image = value.image
                        }
                    case .failure: return
                    }
                }
            }
        }
        
        view.frame.size.width = 40
        view.frame.size.height = 40
        
        return view
    }
    
    func mapView(_ mapView: MKMapView, didSelect annotation: any MKAnnotation) {
        
        if annotation is MKUserLocation {
            return
        }
        
        // centraliza no pokemon, se o userLocation estiver visivel no mapView.visibleRect entao o pokemon pode ser pego
        configureMapView(coordinate: annotation.coordinate)
        
        // aplica um delay para que a verificacao nao seja feita enquanto o pokemon nao estiver centralizado
        Timer.scheduledTimer(withTimeInterval: 1, repeats: false) { Timer in
            let pokemon = (annotation as! PokemonAnnotation).pokemon
            if self.canSavePokemon(annotation: annotation) {
                
                pokemon.isCaptured = true
                
                Task { @MainActor in
                    await self.player.playOggFromWeb(filePath: pokemon.soundPath!)
                    self.coreDataPokemon.savePokemon(pokemon: pokemon)
                    self.map.removeAnnotation(annotation)
                }
                
                self.alertMessage.title = "Parabéns!"
                self.alertMessage.message = "Você capturou o pokemon: \(pokemon.name!)"
                
            } else {
                self.alertMessage.title = "Você não pode capturar!"
                self.alertMessage.message = "Você precisa se aproximar mais para capturar o: \(pokemon.name!)"
            }
            self.present(self.alertMessage, animated: true)
        }
        
    }
    
    func canSavePokemon(annotation:MKAnnotation) -> Bool {
        
        if let coordinate = self.locationManager.location?.coordinate {
            // verifica se o UserLocation se encontra na área vísivel do mapView
            if self.map.visibleMapRect.contains(MKMapPoint(coordinate)){
                return true
            }
        }
        
        return false
    }
    
    private func configureMapView(coordinate:CLLocationCoordinate2D) {
        let region = MKCoordinateRegion(center: coordinate, latitudinalMeters: 200, longitudinalMeters: 200)
        map.setRegion(region, animated: true)
    }
    
    private func configureMapView() {
        let region = MKCoordinateRegion(center: locationManager.location!.coordinate, latitudinalMeters: 200, longitudinalMeters: 200)
        map.setRegion(region, animated: true)
    }
    
    func initPokemonCreationService(){
        Timer.scheduledTimer(withTimeInterval: 8, repeats: true) { Timer in
            self.createPokemon()
        }
    }
    
    func generateRandomPokemon() -> Pokemon {
        let index = arc4random_uniform(UInt32(pokemons.count))
        return pokemons[Int(index)]
    }
    
    func createPokemon() {
        
        let latitude =  (Double(arc4random_uniform(400)) - 200) / 100000.0
        let longitude = (Double(arc4random_uniform(400)) - 200) / 100000.0
        
        let pokemon = generateRandomPokemon()
        let annotation = PokemonAnnotation(coordinate: locationManager.location!.coordinate, pokemon: pokemon)
        
        annotation.coordinate.latitude += latitude
        annotation.coordinate.longitude += longitude
        
        map.addAnnotation(annotation)
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == CLAuthorizationStatus.notDetermined {return}
        if manager.authorizationStatus == CLAuthorizationStatus.authorizedWhenInUse {
            locationManager.startUpdatingLocation()
        } else {
            present(alert, animated: true)
        }
    }
    
    
    @IBAction func centerInMap(_ sender: Any) {
        configureMapView()
    }
    
    @IBAction func openPokedex(_ sender: Any) {
        
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        map.delegate = self
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
        
        alert.addAction(UIAlertAction(title: "Open Settings", style: .default, handler: { action in
            if let url = URL(string: UIApplication.openSettingsURLString) {
                if UIApplication.shared.canOpenURL(url) {
                    UIApplication.shared.open(url)
                }
            }
        }))
        alert.addAction(UIAlertAction(title: "Close", style: .destructive))
        alertMessage.addAction(UIAlertAction(title: "Ok", style: .default))
        
    }
    
    override func viewDidAppear(_ animated: Bool) {
        present(progressAlert, animated: true)
        fetch()
    }
    
    func fetch(){
        Task {
            await coreDataPokemon.createAllPokemons()
            pokemons = coreDataPokemon.getAllPokemons()
            progressAlert.dismiss(animated: true)
            
            initPokemonCreationService()
        }
    }
    
    func fetchMorePokemonIfNecessary() {
        Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { timer in
            Task {
                
                let result = await self.coreDataPokemon.createMorePokemon()
                let total = await self.repository.getCountPokemon()

                await MainActor.run {
                    self.pokemons = self.coreDataPokemon.getAllPokemons()
                }
                
                if result == total {
                    timer.invalidate()
                }
                
            }
        }
    }
    
}

