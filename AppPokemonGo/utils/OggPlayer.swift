//
//  OggPlayer.swift
//  AppPokemonGo
//
//  Created by Bruce Dickson 14/03/26.
//

import Foundation
import AVFoundation
import OggDecoder

class OggPlayer {
    var audioPlayer: AVAudioPlayer?
    let decoder = OGGDecoder()
    
    func playOggFromWeb(filePath:String) async {
        if let path = await downloadOggFromWeb(path: filePath) {
            do {
                self.audioPlayer = try AVAudioPlayer(contentsOf: path)
                self.audioPlayer?.prepareToPlay()
                self.audioPlayer?.play()
            } catch {
                print(error.localizedDescription)
            }
        }
    }
    
    func downloadOggFromWeb(path:String) async -> URL? {
        if let url = URL(string: path) {
            
            do {
                let (data,_) = try await URLSession.shared.data(from: url)
                
                let tempFileUrl = FileManager.default.temporaryDirectory.appendingPathComponent("temp.ogg")
                try data.write(to: tempFileUrl)
                
                let wavPathFile = await self.decoder.decode(tempFileUrl)
                return wavPathFile
                
            } catch {
                print(error.localizedDescription)
            }
            
        }
        return nil
    }
}
