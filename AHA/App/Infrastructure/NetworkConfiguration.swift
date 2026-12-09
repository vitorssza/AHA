//
//  NetworkConfiguration.swift
//  AHA
//
//  Created by Vitor Silva Souza on 30/11/26.
//

import Foundation
import Network

/// The shared Bonjour service identifiers and TCP settings used by listeners, browsers, and
/// connections.
public enum NetworkConfiguration: Sendable {
    public static let bonjourServiceType = "_partygame._tcp"
    public static let bonjourDomain = "local."
    
    /// Builds peer-to-peer TCP parameters with the game’s length-prefixed framer installed.
    public static func makeParameters() -> NWParameters {
        let tcpOptions = NWProtocolTCP.Options()
        tcpOptions.enableKeepalive = false
        
        let params = NWParameters(tls: nil, tcp: tcpOptions)
        params.includePeerToPeer = true
        params.defaultProtocolStack.applicationProtocols.insert(NWProtocolFramer.Options(definition: PartyGameFramer.definition) , at: 0)
        
        return params
    }
}
