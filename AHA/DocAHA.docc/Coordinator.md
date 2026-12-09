# Coordinator

Trace navigation from a route value to a destination in the home navigation stack.

## Protocol

`CoordinatorProtocol` defines `push`, `pop`, `popToRoot`, and `build`. It accepts `AppRouter` values and requires the result type of `build` to be hashable.

## Path

`CoordinatorPath` owns the observable array bound to the home navigation stack. Pushing appends a route. Popping removes the last route when present. Popping to root clears the array. Its `build` method returns the input route unchanged. The home feature maps each value to a screen.

## Routes

`AppRouter` represents home, room creation, room search, the catalog, a catalog detail carrying `GameInfo`, the session, and replay. It also declares `impostorGame`, `whoamiGame`, and `mimicGame`. Their direct destinations currently show an empty view. During multiplayer play the room phase and schedule select the actual game inside <doc:Games>, so advancing a round does not push a new coordinator route.

## Topics

### Protocol

- ``CoordinatorProtocol``

### Path

- ``CoordinatorPath``

### Routes

- ``AppRouter``
