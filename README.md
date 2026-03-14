# BatteryMonitor

A macOS utility application built with Swift and SwiftUI to monitor battery charge levels. 
The app communicates with the Mac's System Management Controller (SMC) using IOKit to read real-time battery telemetry.

## Features
- **Battery Monitoring**: Reads real-time battery charge state and telemetry.
- **Low Charge Alerts**: Provides continuous notifications when the battery level drops below a specified limit.
- **SMC Integration**: Communicates directly with the macOS System Management Controller via `IOKit`.

## Requirements
- macOS 14.0 or newer.
- Swift 5.9+

## Building the Project

This project uses the Swift Package Manager. You can open `Package.swift` in Xcode or use the command line:

```bash
swift build
```

To run the application:

```bash
swift run BatteryMonitor
```

## Structure
- `BatteryMonitorApp.swift` / `main.swift`: The main entry point of the app.
- `Battery.swift`: Contains the core logic for battery monitoring and SMC interaction.

## Dependencies
This application links against the following Apple frameworks:
- `IOKit` (for SMC access and hardware monitoring)
- `Foundation`
- `AppKit`
- `SwiftUI`
