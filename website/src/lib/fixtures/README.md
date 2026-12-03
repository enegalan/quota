# Engine reference data

`engine-reference.json` was recorded from the real Swift engine
(`Sources/Core/AllocationEngine.swift`) by compiling `Sources/Core` together with a
small `main.swift` and printing each plan as JSON. Dates use a UTC Gregorian calendar.

Regenerate it whenever the allocation rules change, then run `npm test`.
