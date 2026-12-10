# Games and Session Flow

Run the game selected by the current slot in the host’s schedule.

`GameSessionView` shows a waiting state in the lobby. During play it resolves the schedule index and theme, then selects the Impostor, Mimica, or Quem Sou Eu container by game ID. Each slot has its own UUID, so even consecutive slots for the same game get a fresh game view model. A finished session or invalid playing index opens `PlayAgainView`, where the host can return everyone to the lobby and either role can exit.

Each container gives its view model the players, local player ID, host flag, round count, theme, and event sender. It registers the incoming game handler, forwards roster changes, and registers a callback to request state after reconnection. The room tracks **which scheduled game** is active. The game snapshot tracks **which round** is active and what each player sees.

The host starts rounds and sends state through `gameEvent` envelopes. A guest missing its initial state can request it up to ten times at half-second intervals, stopping once state arrives or the task is cancelled. A host receiving a request broadcasts the current snapshot. At the end of the final round the host view model’s completion callback advances the room schedule.

> Note: Each game distributes the full round snapshot. Hidden words and roles are presentation rules on each device. For example, the mimic sees the word while guessers see the theme, although both receive the same state.

## Impostor

Give everyone except the impostor the same word, then let the group vote on the hidden role.

### Model

`ImpostorModel` supplies the tutorial steps. ``ImpostorGameState`` records round counters, the secret word and theme hint, the impostor and starting player IDs, the set of players ready to vote, whether voting is open, and a voter-to-target dictionary. ``ImpostorNetworkAction`` carries state requests, full snapshots, readiness requests, and submitted votes.

### ViewModel

`ImpostorViewModel` draws a word from the chosen theme, tracking used words across rounds. It independently selects the impostor and starting player, so one player may hold both roles. The local card shows the concrete theme to the impostor and the secret word to everyone else.

A host applies local readiness and vote actions directly. Guests send actions to the host, which broadcasts the updated snapshot. Readiness is a set, so repeated requests from one player count once. When the ready count reaches the roster count, voting opens. Votes are keyed by voter ID. Roster changes discard readiness entries and votes involving removed players and recheck the opening threshold.

Once the number of submitted votes reaches the roster count, the result counts votes per target. The group catches the impostor only if that player has the unique highest tally. A tie or a different winner lets the impostor escape. The host advances to another round or completes the scheduled game.

### View

`ImpostorView` presents the tutorial, role card, discussion prompt, and voting readiness. `ImpostorVotingView` handles target selection and confirmation. The private `ImpostorResultView` reveals the word, reports the outcome, and offers the host the next round.

## Mimica (Charades)

Rotate the performer while the other players guess a word from gestures.

### Model

``MimicaGameState`` carries the round number, total rounds, actual theme, secret word, and mimic’s player ID. ``MimicaNetworkAction`` encodes a full snapshot, a state request, or a finish request containing the sender ID. `MimicaModel` supplies the tutorial steps.

### ViewModel

`MimicaViewModel` tracks previously used words and performers. The host draws a word and its concrete theme, then picks a random player who has yet to perform in the cycle. Once everyone has performed, it clears the set and excludes the last performer from the next draw when another player is available. If the current performer disappears from a nonempty roster, the host restarts the same numbered round with a new draw.

The performer signals when the round is over. A host performer advances directly. A guest performer sends `finishRound`, which the host acts on only when the submitted sender ID equals the current performer’s ID. The host then draws the next round or invokes the session completion callback on the final round. Guessing takes place within the group. The shared state records the performer and prompt, with no score or submitted guesses.

### View

`MimicaView` introduces the rules, presents the local role, and lets the performer finish the round. `MimicoPerson` displays the word the performer must act out. `MimicaGuesserView` identifies the performer and shows the theme to the other players.

## Quem Sou Eu? (Who Am I?)

Assign a word to each player so the group can give clues while each player guesses their own identity.

### Model

``QuemSouEuModel`` maps player UUIDs to words and stores the selected theme, round counters, shuffled turn order, and active index. Its `activePlayerID` returns a value only for an index within that order. ``QuemSouEuNetworkAction`` carries a snapshot or a request for state. The separately named `QuemSouModel` provides the tutorial content.

### ViewModel

At the start of a round the host draws one word per player, adding it to the exclusion set before drawing the next. The set persists across rounds. The host shuffles player IDs, sets the active index to zero, resets its local reveal flag, and broadcasts the assignments. Each device builds its cards from the local roster, looks up words by UUID, and hides its own word by default. The highlighted card identifies the local player.

`nextTurn()` lets the host increment the index and wrap back to zero. The game screen exposes round advancement to the host, while the group handles questions and guesses in person. A roster update refreshes the players used to display cards. Existing assignments and turn order persist until the next deal. The receiver accepts both the action-wrapped snapshot and an older payload containing the model directly.

### View

`QuemSouEuView` presents the rules and player cards, and asks the host to confirm advancing the round or finishing the game.

## Topics

### Session screens

- ``GameSessionView``
- ``PlayAgainView``

### Impostor symbols

- ``ImpostorGameState``
- ``ImpostorNetworkAction``
- ``ImpostorModel``
- ``ImpostorView``
- ``ImpostorVotingView``
- ``ImpostorViewModel``

### Mimica (Charades) symbols

- ``MimicaGameState``
- ``MimicaNetworkAction``
- ``MimicaModel``
- ``MimicaView``
- ``MimicoPerson``
- ``MimicaGuesserView``
- ``MimicaViewModel``

### Quem Sou Eu? (Who Am I?) symbols

- ``QuemSouEuModel``
- ``QuemSouEuNetworkAction``
- ``QuemSouModel``
- ``QuemSouEuView``
- ``QuemSouEuViewModel``
