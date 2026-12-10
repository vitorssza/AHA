# Infrastructure

Follow a room advertisement from Bonjour discovery to a game event on a connected device.

## Discovery and admission

``NetworkConfiguration`` selects TCP with peer-to-peer networking enabled, TLS unset, and TCP keepalive disabled. Both ends install the same application framer. The host advertises `_partygame._tcp` in `local.` with its display name and optional `icon` and `color` TXT entries. ``GuestNetworkService`` browses that service type, maps endpoints and TXT metadata to ``DiscoveredRoom`` values, and publishes a case-insensitively sorted list. A discovery ID combines the service name and endpoint hash. It identifies a search result, while a player UUID identifies a participant across connections.

Selecting a result replaces the guest’s previous connection. When the connection becomes ready, browsing stops and the guest feature sends a join request. ``HostNetworkService`` accepts connections on its listener and tracks each peer by connection UUID. Admission to the roster happens later in <doc:Features#Hosting-a-Room>. Service callbacks deliver connection, message, and error updates to the features on the main actor.

## Message delivery

1. ``NetworkEnvelope`` carries a message UUID, sender UUID, timestamp, kind, and payload bytes. `make` encodes structured payloads as JSON. Games supply their own encoded action bytes.
2. ``PeerConnection`` encodes the envelope as JSON and sends it as a complete Network framework message. ``PartyGameFramer`` prefixes the bytes with their length as a four-byte, big-endian unsigned integer. On receipt it reads that length and delivers one complete message from the TCP stream.
3. The receiving peer decodes the envelope, passes it to its service, and schedules the next receive. A decoding or transport error is reported as a failed peer state. Explicit cancellation detaches callbacks before closing the connection.

The host can send to one peer or broadcast concurrently, optionally excluding a peer. A targeted send throws `peerNotFound` for an unknown connection. Guest sends throw `notConnectedToHost` if no host connection exists. Broadcast attempts each send independently and discards individual send errors.

## Message ownership

`joinRequest` carries a player to the host. `roomSnapshot` carries the complete room back to guests after membership, schedule, or phase changes. `playerLeft` requests immediate removal and `sessionEnded` closes the guest session. Both directions use `gameEvent` for the active game's actions. The envelope also declares `scheduleUpdated`, `sessionStarted`, and `nextGame`. The current feature flow communicates those changes through room snapshots.

## Topics

### Discovery and connections

- ``NetworkConfiguration``
- ``HostNetworkService``
- ``GuestNetworkService``
- ``DiscoveredRoom``
- ``NetworkServiceError``

### Message transport

- ``PeerConnection``
- ``PartyGameFramer``
- ``NetworkEnvelope``
