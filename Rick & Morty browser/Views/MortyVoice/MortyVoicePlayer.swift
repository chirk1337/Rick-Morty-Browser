//
//  MortyVoicePlayer.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 02.10.2025.
//

import AVFoundation

final class MortyVoicePlayer {
    private var player: AVAudioPlayer?
    
    //MARK: - init
    init(resource: String = "morty_hint", ext: String = "caf") {
        prepare(resource: resource, ext: ext)
    }
    
    //MARK: - Methods
    func prepare(resource: String, ext: String) {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true, options: .notifyOthersOnDeactivation)
        
        guard let url = Bundle.main.url(forResource: resource, withExtension: ext) else {
            print("Morty voice not founded: \(resource).\(ext)")
            return
        }
        do {
            let p = try AVAudioPlayer(contentsOf: url)
            p.numberOfLoops = 0
            p.volume = 1.0
            p.prepareToPlay()
            self.player = p
        } catch {
            print("Morty voice load error: \(error)")
        }
    }
    
    func playOnce(restartIfPlaying: Bool = true) {
        guard let p = player else { return }
        if p.isPlaying {
            if restartIfPlaying {
                p.currentTime = 0
            } else {
                return
            }
        }
        p.play()
    }
    func stop() {
        player?.stop()
        player?.currentTime = 0
    }
}
