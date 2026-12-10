//
//  RoomSegmentedControl.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//

import SwiftUI

/// The configuration and player-list sections of the host room screen.
enum RoomTab: String, CaseIterable{
    case configure = "Configurar"
    case player = "Jogadores"
}

/// A selector for switching between room settings and the player roster.
struct RoomSegmentedControl: View{
    @Binding var selectedTab: RoomTab
    var body: some View{
        HStack{
            ForEach(RoomTab.allCases, id: \.self) {tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                } label: {
                    Text(tab.rawValue)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundStyle(
                            selectedTab == tab
                            ? .white : .black
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background {
                            if selectedTab == tab {
                                Capsule()
                                    .fill(Color(white: 0.07))
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(.white)
        .clipShape(Capsule())
    }
}

#Preview {
    @Previewable
    @State var selectedTab: RoomTab = .configure
    
    RoomSegmentedControl(selectedTab: $selectedTab)
        .padding()
        .preferredColorScheme(.dark)
}
