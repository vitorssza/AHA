//
//  PartyGameFramer.swift
//  AHA
//
//  Created by Vitor Silva Souza on 30/11/26.
//

import Foundation
import Network

/// Preserves message boundaries on the TCP stream by prefixing every encoded envelope with its
/// four-byte, big-endian length.
public nonisolated final class PartyGameFramer: NWProtocolFramerImplementation, Sendable {
    public static let label = "PartyGameFramer"
    public static let definition = NWProtocolFramer.Definition(implementation: PartyGameFramer.self)
    
    public required init(framer: NWProtocolFramer.Instance) {}
    
    public func start(framer: NWProtocolFramer.Instance) -> NWProtocolFramer.StartResult {
        return .ready
    }
    
    public func stop(framer: NWProtocolFramer.Instance) -> Bool {
        return true
    }
    
    public func wakeup(framer: NWProtocolFramer.Instance) {}
    public func cleanup(framer: NWProtocolFramer.Instance) {}
    
    /// Writes the length prefix followed by the outbound message bytes.
    public func handleOutput(
        framer: NWProtocolFramer.Instance,
        message: NWProtocolFramer.Message,
        messageLength: Int,
        isComplete: Bool
    ) {
        
        var header = UInt32(messageLength).bigEndian
        withUnsafeBytes(of: &header) {
            framer.writeOutput(data: $0)
        }
        do {
            try framer.writeOutputNoCopy(length: messageLength)
        } catch {
            framer.markFailed(error: error as? NWError)
        }
    }
    
    /// Parses a length prefix and delivers the indicated bytes as one complete message.
    public func handleInput(framer: NWProtocolFramer.Instance) -> Int {
        let headerSize = MemoryLayout<UInt32>.size
        
        while true {
            var headerValue: UInt32 = 0
            
            let parsed = framer.parseInput(
                minimumIncompleteLength: headerSize,
                maximumLength: headerSize
            ) { buffer, _ in
                guard let buffer, buffer.count >= headerSize else {
                    return 0
                }
                headerValue = buffer.loadUnaligned(as: UInt32.self).bigEndian
                return headerSize
            }
            guard parsed else {
                return headerSize
            }
            
            let message = NWProtocolFramer.Message(definition: Self.definition)
            
            if !framer.deliverInputNoCopy(length: Int(headerValue), message: message, isComplete: true) {
                return 0
            }
        }
    }
}
