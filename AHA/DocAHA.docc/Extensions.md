# Interface Extensions

Apply the typography, texture, and background shared by the app’s screens.

## App / DesignSystem / Components / Extensions

`SourGummy.swift` adds two `Font.sourGummy` overloads. The text-style overload maps semantic styles to sizes and default weights, then uses `relativeTo:` so the custom font scales with Dynamic Type. Large title, title, and title 2 default to bold. A separate `.display` style uses 38 points relative to large title and defaults to semibold. Both accept an explicit weight mapped to a font face.

`Noise.swift` adds `View.noise(opacity:)`. A private generator creates a 256-by-256 monochrome Core Image texture once. The modifier tiles it over the content using screen blending, with a default opacity of 0.15 and hit testing disabled. If texture creation fails, the overlay is empty.

`GameBackground.swift` adds `View.gameBackground()`, which places `GameBackground` behind the content. The dark upper region meets the white lower region at 53% of the height on the left and 45% on the right by default. A black line follows the boundary with a six-point offset. The background adds noise at 0.12 opacity and extends into the safe areas.

## Feature / Room / Components / Extensions

This separate source folder also contains `Noise.swift` and `SourGummy.swift`. Its noise modifier uses the same texture technique. Its font helper accepts semantic text styles, uses 34 points for large title, and defaults title 3 and headline to bold. The app design system uses 31 points for large title and regular weight for title 3 and headline. The `.display` overload belongs to the app design system.
