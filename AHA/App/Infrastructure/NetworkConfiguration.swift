//
//  NetworkConfiguration.swift
//  AHA
//
//  Created by Vitor Silva Souza on 30/11/26.
//

import Foundation
import Network

public enum NetworkConfiguration: Sendable {
    public static let bonjourServiceType = "_partygame._tcp"
    public static let bonjourDomain = "local."
    
    public static func makeParameters() -> NWParameters {
        let tcpOptions = NWProtocolTCP.Options()
        tcpOptions.enableKeepalive = true
        tcpOptions.keepaliveIdle = 2
        tcpOptions.keepaliveInterval = 2
        tcpOptions.keepaliveCount = 3
        
        let params = NWParameters(tls: nil, tcp: tcpOptions)
        params.includePeerToPeer = true
        params.defaultProtocolStack.applicationProtocols.insert(NWProtocolFramer.Options(definition: PartyGameFramer.definition) , at: 0)
        
        return params
    }
}
