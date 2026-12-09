# Room and Catalog Features

Follow the player from the home screen into a hosted or joined room.

Home supplies the selected name and avatar to either flow. The host owns the room and broadcasts its state. The guest updates its local copy from those snapshots. Both features hand the active game a roster, a local identity, and callbacks for game events. Only the host advances the shared schedule.

## Home

Choose a player profile, create or find a room, and browse game instructions.

### Models

`GameData.allGames` supplies the three catalog entries. Each `GameInfo` groups the card’s title, description, image, and color with the detail page’s introduction, ordered steps, and tip. Each `GameStep` supplies a title, description, and icon. Selecting an entry carries that same `GameInfo` in `AppRouter.catalogGame`, so the detail page receives the content selected in the catalog.

### ViewModel

`HomeViewModel.swift` currently contains only a file header. The name and selected profile icon belong to the home screen. The host and guest features receive those values when the player chooses a room action.

### Views

- `HomeView` is the entry screen for choosing a profile, hosting, joining, and opening the catalog.
- `AvatarSheetView` lets the player select and confirm a profile icon.
- `CatalogView` lists the available game descriptions and opens the selected entry.

`CatalogGameView` lives directly under `Features/Home`. It presents one game's introduction, instructions, and tip.

## Hosting a Room

Manage room membership, schedule up to three games, and publish session changes to guests.

### ViewModels

`HostViewModel` creates a lobby with the host as its first player, picks a room color, and uses `Host` for a blank name. Starting the room advertises the host’s name, avatar, and color through ``HostNetworkService``. The view model maps each connection ID to a player ID so it can apply socket events to the roster.

A join request with a known player ID restores that player, retaining the assigned color and keeping the old name if the submitted name is blank. The host also checks for an existing peer mapping before admitting someone new. A new guest gets an unused color when available and the first available `Jogador N` name if needed. The limit is eight players including the host. The host disconnects a new peer when the room is full.

An explicit departure removes the player immediately. A dropped connection in the lobby does the same. During play the host first marks the player disconnected and broadcasts the room. A returning player can reclaim their place during a 30-second grace period. When the timer expires, the host removes the player and broadcasts the revised roster.

Editing an existing schedule index replaces its entry. A new slot appends to the schedule up to the three-slot limit. Starting requires at least two players and one entry. The host sets `.playing(gameIndex: 0)`, advances by schedule index, then sets `.finished` after the last game. Replay returns to the lobby, keeps the roster and schedule, and clears pending disconnect timers and markers. Closing the room sends `sessionEnded` and stops the listener.

### Views

- `HostRoomSettingView` presents the roster and schedule, offers room and session controls, and opens the active session.
- `ScheduleSheetView` lets the host select a game, round count, and theme for a slot, or delete an existing entry.

## Joining a Room

Discover a host, join its roster, and follow the session from room snapshots.

### ViewModel

`GuestViewModel` starts or refreshes discovery through ``GuestNetworkService``. Joining prepares a player with a trimmed name, selected icon, and a UUID stable for the lifetime of that view model. The connection becoming ready triggers the join request. Receiving a decodable `roomSnapshot` establishes the local room. A non-lobby phase makes the session active.

Outgoing game actions travel to the host inside `gameEvent` envelopes. Incoming game payloads go to the registered handler. If the container has yet to register, the guest buffers the bytes and delivers them in arrival order when the handler becomes available. On a ready connection the guest also invokes the reconnect callback, allowing the game to request fresh round state.

> Note: The retry path calls `reconnectIfNeeded()` after a failed connection or when the app returns to the foreground. It requires a saved `lastTargetRoom`. The current `joinRoom` implementation connects to the selection without assigning that property, so this path cannot automatically reconnect after a normal join.

Leaving attempts to send `playerLeft`, disconnects, and clears the room, pending identity, target, and buffered game events. Receiving `sessionEnded` also disconnects and clears the room.

### View

- `GuestSearchRoomView` lists advertised rooms and lets the guest choose one to join.
- `GuestLobbyView` shows the roster while the guest waits, offers a leave action, and presents the session when the host starts.

## Topics

### Home symbols

- ``GameData``
- ``GameInfo``
- ``GameStep``
- ``HomeView``
- ``AvatarSheetView``
- ``CatalogView``
- ``CatalogGameView``

### Hosting a Room symbols

- ``HostViewModel``
- ``HostRoomSettingView``
- ``ScheduleSheetView``

### Joining a Room symbols

- ``GuestViewModel``
- ``GuestSearchRoomView``
- ``GuestLobbyView``
