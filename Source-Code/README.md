# Tractor Work Rate Calculator

Android-first React Native project built with Expo and TypeScript. The repository currently
contains the Expo starter and source structure only; calculator functionality has not been
implemented.

## Requirements

- Node.js LTS and npm
- For an Android emulator or local native build: Android Studio, Android SDK, and an Android
  virtual device (AVD)
- For a physical Android phone: Expo Go installed on the phone and the phone and development
  computer on the same network

## Setup and run

Run commands from this folder (`Source-Code`):

```powershell
npm.cmd ci
npm.cmd run typecheck
npm.cmd start
```

`npm.cmd ci` installs the exact dependencies recorded in `package-lock.json`.
`npm.cmd run typecheck` checks TypeScript without creating build output.
`npm.cmd start` starts the Expo development server; scan its QR code with Expo Go on a physical
phone, or press `a` to launch an available Android emulator.

To regenerate a starter in a **new, empty** folder, use
`npx.cmd create-expo-app@latest <folder-name> --template blank-typescript`. The project in this
repository has already been scaffolded, so do not run that command in the populated `Source-Code`
folder. In non-PowerShell terminals, use `npm` and `npx` instead of `npm.cmd` and `npx.cmd`.

Alternatively, `npm.cmd run android` starts Expo and asks it to open the Android emulator; this
requires an installed Android SDK and a running emulator.

To compile and install a local native Android development build:

```powershell
npx.cmd expo run:android
```

This command generates the native `android` project when needed and requires Android Studio's
SDK/JDK setup. Native output is generated locally; configure native behavior in `app.json` rather
than editing generated files by hand.

## Project structure

```text
Source-Code/
|-- App.tsx                 # Expo entry wrapper
|-- app.json                # Expo and Android application configuration
|-- assets/                 # App icon and splash assets
|-- src/
|   |-- application/          # App bootstrap
|   |-- components/          # Shared UI components
|   |-- constants/           # Shared constants
|   |-- features/
|   |   `-- calculator/      # Calculator feature modules
|   |-- hooks/               # Shared React hooks
|   |-- types/               # Shared TypeScript types
|   `-- utils/               # Pure utility functions
`-- index.ts                 # Registers the root component with Expo
```

The Android application ID is `com.socselite.tractorworkratecalculator`. Change it in `app.json`
before publishing if a different reverse-domain identifier is required.
