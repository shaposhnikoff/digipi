# DigiPi Lite build and first boot

```mermaid
flowchart TD
  A[Pull request or main workflow] --> B[ShellCheck and offline profile tests]
  B --> C{Trusted main run?}
  C -->|No| D[Checks only]
  C -->|Yes| E[make image]
  L[Local Linux build] --> E
  E --> F[Fetch pinned pi-gen and verify both template hashes]
  P[make prepare] --> F
  F --> G[Render profiles and add the Lite substage]
  G --> H{Image requested?}
  H -->|No| I[Prepared tree]
  H -->|Yes| J[pi-gen stages 0 to 2 in Docker]
  J --> K[Install packages and disable Dire Wolf]
  K --> M[Generate and decode synthetic APRS audio]
  M --> N[Export XZ and verify integrity and SHA-256]
  N --> O[Local dist and CI artifact on success]
  O --> Q[User flashes and completes first boot]
  Q --> R[Select audio device and start receive mode]
  Q --> S[Configure Pat locally and start Winlink UI]
```

A failed check stops that build before artifact upload. The modem test
uses a WAV file in the temporary ARM filesystem and requires no radio.
