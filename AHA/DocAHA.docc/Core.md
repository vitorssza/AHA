# Core

Use the same identities and session state across room management, game logic, and network messages.

## Models

Read a room snapshot and interpret its players, scheduled games, and current phase.

### Rooms and schedules

``Room`` contains the room name, roster, ordered schedule, phase, and set of temporarily disconnected player IDs. A new room defaults to an empty roster and schedule in the lobby. ``SessionPhase`` distinguishes the lobby, play at a zero-based schedule index, and the finished session. `currentGame` returns a slot only when the phase is playing and the index exists.

``GameSchedule`` has two identities. Its UUID identifies one slot, so two entries can run the same game with different settings. Its `idGame` selects a ``GameID`` (`whoAmI`, `impostor`, or `mimic`). A slot defaults to its game’s raw title, one round, and the general theme. The room stores the theme as a string. The session resolves that string to ``WordTheme`` and falls back to `.general` for an unknown value.

### Players and presentation

``Player`` carries a stable UUID, display name, avatar asset string, host flag, and optional assigned color. `ProfileIcon` enumerates six selectable avatar assets and uses each asset name as its ID. ``RoomColor`` encodes one of eight palette names and maps it to a SwiftUI color asset and a Portuguese display name. `TutorialGames` identifies one tutorial slide by UUID and supplies the game name, step title, instructions, and image asset.

### Drawing a word

``WordCatalog`` stores Portuguese words in six concrete themes. `words(for: .general)` combines them all. `randomWord` prefers unused words, allows repeats once its pool is exhausted, and falls back to `Bolo` for an empty pool. `randomEntry` with `.general` first picks a concrete theme and then draws within it. It returns that theme alongside the word so a game can display the right clue. The caller owns the exclusion set across draws.

## Protocols

Describe a game's catalog entry and the inputs a game can receive from a session.

``GameModule`` requires a ``GameID``, display name, icon name, and summary. Its `Identifiable` and `Sendable` requirements let the registry identify and store different conforming types through the same interface.

``GameContext`` is a value containing the local player, full player list, host flag, an asynchronous throwing callback for sending event bytes, and a main-actor callback for advancing the schedule. In the current session flow, game containers pass the corresponding values and closures directly to each view model.

## Engine

Look up game metadata by its shared game identifier.

``GameRegistry`` is a main-actor singleton with an initially empty dictionary keyed by ``GameID``. `register(_:)` inserts a module or replaces the previous entry with the same ID. `module(for:)` returns an optional. The `avaiableGames` property (spelled this way in the API) walks `GameID.allCases` and includes only registered entries, in enum order.

The home catalog reads `GameData.allGames`. The session selects a game container by switching on the scheduled ID. Registering metadata alone does not add a catalog card or a playable destination.

## Topics

### Models symbols

- ``Room``
- ``SessionPhase``
- ``GameSchedule``
- ``GameID``
- ``Player``
- ``ProfileIcon``
- ``RoomColor``
- ``WordTheme``
- ``WordCatalog``
- ``TutorialGames``

### Protocols symbols

- ``GameModule``
- ``GameContext``

### Engine symbols

- ``GameRegistry``
