//
//  MimicaView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import SwiftUI

struct MimicaView: View {
    @State private var viewModel: MimicaViewModel
    
    init(viewModel: MimicaViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }
    
    var body: some View {
        VStack(spacing: 24) {
            Text("JOGO DA\nMIMICA")
                .font(.sourGummy(.largeTitle))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            
            Text("RODADA 1")
                .font(.callout)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.bottom, 34)
            
            MimicoPerson(word: viewModel.currentWord)
                .id(viewModel.currentWord)
            
            Text("Use gestos.\nNão vale falar!")
                .fontWeight(.semibold)
                .font(.headline)
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
            
            Spacer()
            
            if viewModel.isHost {
                CustomButton(
                    title: "Terminar",
                    backgroundColor: Color(.button),
                    foregroundColor: .white,
                    fontStyle: .title3,
                    isFullWidth: false,
                    action: { viewModel.finishRound() }
                )
            }
        }
        .frame(maxWidth: 320)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Image("backgroundMimica")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        }
    }
}

#Preview("Host") {
    let host = Player(name: "Vitor", avatarSymbol: ProfileIcon.dog.rawValue, isHost: true)
    let guest = Player(name: "Juan", avatarSymbol: ProfileIcon.bunny.rawValue, isHost: false)
    let schedule = GameSchedule(idGame: .mimic, rounds: 3, theme: "Geral")
    let context = GameContext(
        localPlayer: host,
        allPlayers: [host, guest],
        isHost: true,
        sendEvent: { _ in },
        onNextGame: {}
    )

    MimicaView(viewModel: MimicaViewModel(context: context, schedule: schedule))
}

#Preview("Guest") {
    let host = Player(name: "Vitor", avatarSymbol: ProfileIcon.dog.rawValue, isHost: true)
    let guest = Player(name: "Juan", avatarSymbol: ProfileIcon.bunny.rawValue, isHost: false)
    let schedule = GameSchedule(idGame: .mimic, rounds: 3, theme: "Geral")
    let context = GameContext(
        localPlayer: guest,
        allPlayers: [host, guest],
        isHost: false,
        sendEvent: { _ in },
        onNextGame: {}
    )
    let initialState = MimicaRoundState(
        round: 1,
        words: [
            host.id: "Andar de bicicleta",
            guest.id: "Pular corda"
        ]
    )

    MimicaView(
        viewModel: MimicaViewModel(
            context: context,
            schedule: schedule,
            initialState: initialState
        )
    )
}
