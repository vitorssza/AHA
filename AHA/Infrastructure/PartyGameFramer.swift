//
//  PartyGameFramer.swift
//  AHA
//
//  Created by Vitor Silva Souza on 30/11/26.
//

import Foundation
import Network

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
    
    public func handleOutput(
        framer: NWProtocolFramer.Instance,
        message: NWProtocolFramer.Message,
        messageLength: Int,
        isComplete: Bool
    ) {
        var headerLength = UInt32(messageLength).bigEndian
        
        withUnsafeBytes(of: &headerLength) { buffer in
            framer.writeOutput(data: buffer)
        }
        
        do {
            try framer.writeOutputNoCopy(length: messageLength)
        } catch {
            framer.markFailed(error: error as? NWError)
        }
    }
    
    public func handleInput(framer: NWProtocolFramer.Instance) -> Int {
        let headerSize = MemoryLayout<UInt32>.size
        
        while true {
            var headerValue: UInt32 = 0
            
            let parsedHeader = framer.parseInput(
                minimumIncompleteLength: headerSize,
                maximumLength: headerSize
            ) { buffer, _ -> Int in
                guard let buffer, buffer.count >= headerSize else {
                    return 0
                }
                headerValue = buffer.loadUnaligned(as: UInt32.self).bigEndian
                return headerSize
            }
            guard parsedHeader else {
                return headerSize
            }
            
            let payloadLength = Int(headerValue)
            let message = NWProtocolFramer.Message(definition: Self.definition)
            
            if !framer.deliverInputNoCopy(length: payloadLength, message: message, isComplete: true) {
                return 0
            }
        }
    }
}
