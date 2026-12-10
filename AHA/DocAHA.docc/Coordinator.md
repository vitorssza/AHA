# Coordinator

Trace navigation from a route value to a destination in the home navigation stack.

## Path

`CoordinatorPath` owns the observable array bound to the home navigation stack. Pushing appends a route. Popping removes the last route when present. Popping to root clears the array. The home feature maps each value to a screen.

## Routes

`AppRouter` represents home, room creation, room search, the catalog, a catalog detail carrying `GameInfo`, the session, and replay. It also declares `impostorGame`, `whoamiGame`, and `mimicGame`. Their direct destinations currently show an empty view. During multiplayer play the room phase and schedule select the actual game inside <doc:Games>, so advancing a round does not push a new coordinator route.

## Topics

### Path

- ``CoordinatorPath``

### Routes

- ``AppRouter``
