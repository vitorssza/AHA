# Architecture

The Architecture Behind AHA!

## Overview

AHA follows the Model–View–ViewModel (MVVM) pattern, uses a
Coordinator to manage navigation, and organizes its code by feature.

Each game groups its models, views, and view models in a dedicated
folder. Shared models, reusable UI components, and networking services
live in separate folders.

This modular organization uses folders within the app target.

## MVVM

MVVM separates each feature into three responsibilities:

- **Model:** Represents the data and rules used by the feature.
- **View:** Displays the interface using SwiftUI and forwards user
  interactions to the view model.
- **ViewModel:** Manages presentation state, processes user actions,
  and coordinates changes to models and interactions with services.

For example, the Impostor game groups its implementation into
`Model`, `View`, and `ViewModel` folders.

## Coordinator

The `Coordinator` folder contains the navigation infrastructure.

- `AppRouter` defines the available routes.
- `CoordinatorPath` stores the navigation path and provides methods
  to push a route, return to the previous screen, or return to the root.
- `CoordinatorProtocol` defines the coordinator's navigation operations.

This centralizes navigation state and route definitions.

## Core

The `Core` folder contains models and contracts shared across features.

### Models

Shared models describe players, rooms, scheduled games, and session
phases. Examples include ``Player``, ``Room``, ``GameSchedule``,
and ``SessionPhase``.

### Protocols

``GameModule`` defines the metadata exposed by a game, including its
identifier, display name, icon, and summary.

This folder also contains ``GameContext``, a shared structure that
provides player information and callbacks for sending events and
advancing to the next game.

### Engine

``GameRegistry`` stores registered game modules and provides access
to them through their identifiers.

## Features

The `Features` folder groups the main application flows:

- **Home:** The home screen, player profile setup, and game catalog.
- **Host:** Room creation, room settings, and session management
  for the host.
- **Guest:** Room discovery and the guest lobby.

Each feature keeps its views and view models together. Feature-specific
models are included where needed, while shared models live in `Core`.

## Games

The `Games` folder contains the implementations of Impostor,
Mimica, and Quem Sou Eu.

Each game has its own folder with three parts:

- `Model`: Game-specific data and rules.
- `View`: SwiftUI screens for the game.
- `ViewModel`: Presentation state and game interactions.

The folder also contains shared screens for presenting a game session
and playing again.

## Design System

The `DesignSystem` folder contains reusable interface components and
visual helpers.

Its `Components` folder includes buttons, cards, carousels, avatars,
and controls for configuring games. Supporting extensions provide
shared typography and background styling.

Features and games reuse these components to maintain a consistent
appearance across the app.
