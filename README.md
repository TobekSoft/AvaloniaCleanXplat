# Avalonia Clean Architecture Cross-Platform Template
## avalonia-clean-xplat

An opinionated `dotnet new` template for Avalonia cross-platform applications following Clean Architecture principles.

Targets desktop (Windows, Linux, macOS), browser (WASM), and mobile (Android phone, Android tablet, iOS, iPadOS) with an optional ASP.NET Core API backend.

---

## Architecture

```
MyApp.Domain
    ← MyApp.Application
        ← MyApp.Infrastructure        (--NoApi removes this)
            ← MyApp.API               (--NoApi removes this)
        ← MyApp.Views.Desktop
            ← MyApp.Desktop
            ← MyApp.Browser           (--NoBrowser removes this)
        ← MyApp.Mobile
            ← MyApp.Android.Phone
            ← MyApp.Android.Tablet
            ← MyApp.iOS
            ← MyApp.iPadOS
```

---

## Requirements

- .NET 10 SDK
- Browser: the `wasm-tools` workload
- Android: the `android` workload and the Android SDK
- iOS and iPadOS: a Mac with Xcode and the `ios` workload

The iOS and iPadOS apps are built on macOS only. On Windows and Linux they build as empty libraries, so the rest of the solution still builds. Pass `-p:EnableAppleTargets=true` to build them anyway (this needs the `ios` workload).

If the build can't find the Android SDK, pass its folder: `-p:AndroidSdkDirectory=/path/to/android-sdk`.

---

## Install

From the root of a clone of this repository:

```
dotnet new install .
```

Or from a NuGet package once published:

```
dotnet new install AvaloniaCleanXplat.Templates
```

---

## Usage

```
dotnet new avalonia-clean-xplat -n MyApp
```

### Options

| Flag                | Default  | Description                                                          |
| ------------------- | -------- | -------------------------------------------------------------------- |
| `--NoApi`           | `false`  | Exclude `MyApp.Infrastructure`, `MyApp.API`, and their test projects |
| `--NoBrowser`       | `false`  | Exclude `MyApp.Browser` (WASM target)                                |
| `--AvaloniaVersion` | `12.2.2` | Version of the core Avalonia packages in all projects                |


### Examples

Full solution:

```
dotnet new avalonia-clean-xplat -n MyApp
```

Client-only (no backend, no WASM):

```
dotnet new avalonia-clean-xplat -n MyApp --NoApi --NoBrowser
```

Specific Avalonia version:

```
dotnet new avalonia-clean-xplat -n MyApp --AvaloniaVersion 12.1.0
```

---

## What you get

After `dotnet new avalonia-clean-xplat -n TodoApp`:

```
TodoApp/
├── TodoApp.slnx
└── src/
    ├── Directory.Build.props
    ├── Directory.Packages.props
    ├── TodoApp.Domain/
    ├── TodoApp.Application/
    ├── TodoApp.Infrastructure/
    ├── TodoApp.API/
    ├── TodoApp.Desktop/
    ├── TodoApp.Views.Desktop/
    ├── TodoApp.Browser/
    ├── TodoApp.Mobile/
    ├── TodoApp.Android.Phone/
    ├── TodoApp.Android.Tablet/
    ├── TodoApp.iOS/
    ├── TodoApp.iPadOS/
    ├── TodoApp.Domain.Tests/
    ├── TodoApp.Application.Tests/
    ├── TodoApp.Infrastructure.Tests/
    ├── TodoApp.API.Tests/
    ├── TodoApp.Desktop.Tests/
    └── TodoApp.Mobile.Tests/
```

The solution file is pre-wired. Open `TodoApp.slnx` and build. Package versions are all in `src/Directory.Packages.props`.

---

## Test frameworks

Test projects reference only their production counterpart — no test framework NuGet packages are included. Add your preferred framework, from the `src/` folder. For xUnit:

```
dotnet add TodoApp.Domain.Tests package Microsoft.NET.Test.Sdk
dotnet add TodoApp.Domain.Tests package xunit
dotnet add TodoApp.Domain.Tests package xunit.runner.visualstudio
dotnet add TodoApp.Domain.Tests package Shouldly
```

Don't leave out `Microsoft.NET.Test.Sdk`: without it `dotnet test` fails.

---

## Packaging as a NuGet template

From the folder that holds your clone, not inside it:

```
dotnet new install Microsoft.TemplateEngine.Authoring.Templates@10.0.100
dotnet new templatepack -n AvaloniaCleanXplat.Templates -o AvaloniaCleanXplat.Templates
```

The version matters: the 11.0 authoring templates don't work with the .NET 10 SDK.

Delete `content/SampleTemplate`, copy the committed files of this repository (without `bin/` and `obj/`) into `content/avalonia-clean-xplat/`, and fill in the `.csproj` metadata. Then, in the `AvaloniaCleanXplat.Templates` folder:

```
dotnet pack
dotnet new install bin/Release/AvaloniaCleanXplat.Templates.1.0.0.nupkg
```

---

## Licence

MIT Licence. See [LICENSE](LICENSE).
