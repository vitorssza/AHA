//
//  SplashScreenView.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 09/12/26.
//

import SwiftUI
import AVFoundation

struct SplashScreenView: View {
    var onFinished: () -> Void
    @State private var player: AVPlayer?
    
    var body: some View {
        ZStack {
            Color("colorBackground").ignoresSafeArea()
            
            if let player {
                PlayerLayerView(player: player)
                    .ignoresSafeArea()
            }
        }
        .onAppear {
            guard let url = Bundle.main.url(forResource: "SplashScreen", withExtension: "mp4") else {
                onFinished()
                return
            }
            let avPlayer = AVPlayer(url: url)
            avPlayer.isMuted = true
            self.player = avPlayer
            avPlayer.play()
        }
        .onReceive(
            NotificationCenter.default.publisher(for: .AVPlayerItemDidPlayToEndTime)
        ) { notification in
            if notification.object as? AVPlayerItem === player?.currentItem {
                onFinished()
            }
        }
    }
}

private struct PlayerLayerView: UIViewRepresentable {
    let player: AVPlayer
    
    func makeUIView(context: Context) -> PlayerUIView {
        PlayerUIView(player: player)
    }
    
    func updateUIView(_ uiView: PlayerUIView, context: Context) {}
}

private final class PlayerUIView: UIView {
    private let playerLayer = AVPlayerLayer()
    
    init(player: AVPlayer) {
        super.init(frame: .zero)
        playerLayer.player = player
        playerLayer.videoGravity = .resizeAspectFill // ou .resizeAspect se não quiser cortar bordas
        layer.addSublayer(playerLayer)
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        playerLayer.frame = bounds
    }
}
