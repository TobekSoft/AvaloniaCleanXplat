# Avalonia Clean Architecture Cross-Platform Template Specification

## Overview

An opinionated `dotnet new` template for Avalonia cross-platform applications following Clean Architecture principles. Designed as a starting point for apps targeting desktop (Windows, Linux, macOS), browser (WASM), and mobile (Android phone, Android tablet, iOS, iPadOS) with an optional ASP.NET Core API backend.

This template has grown from a desire to have a more complex OOTB template for Avalonia apps. The official Avalonia cross-platform template assumes Views, ViewModels, and Models are shared across all platforms. This template opines that that doesn't go far enough. Depending on your context and UI/UX needs, desktop and mobile may be different consumers with different data shapes, different interaction patterns, and different platform capabilities.

The browser target shares desktop views on the basis that a browser on a desktop is closer to a desktop experience than a mobile one. Developers who disagree are free to extract `MyApp.Views.Browser` and fork accordingly.

---

## Licence

MIT. See [LICENSE](LICENSE).

---

## Template Identity

- **Template name:** Avalonia Clean Architecture Cross-Platform
- **Short name:** `avalonia-clean-xplat`
- **Framework:** .NET 10+
- **Avalonia version:** 12.2.2+

---

## Optional Template Groups

The template supports two optional groups excluded via template parameters:

### `--NoApi` — excludes the API layer

Removes `MyApp.Infrastructure`, `MyApp.API`, `MyApp.Infrastructure.Tests`, and `MyApp.API.Tests` from the generated solution. Use when the backend is provided externally or the app connects to a third-party API.

### `--NoBrowser` — excludes the browser target

Removes `MyApp.Browser` from the generated solution. Use when a WASM target is not required.

Both flags can be combined:

```
dotnet new avalonia-clean-xplat -n MyApp --NoApi --NoBrowser
```

---

## Project Structure

```
Solution/
│
├── MyApp.Domain
├── MyApp.Application
├── MyApp.Infrastructure            ← optional (--NoApi)
├── MyApp.API                       ← optional (--NoApi)
│
├── MyApp.Desktop
├── MyApp.Views.Desktop
├── MyApp.Browser                   ← optional (--NoBrowser)
│
├── MyApp.Mobile
├── MyApp.Android.Phone
├── MyApp.Android.Tablet
├── MyApp.iOS
├── MyApp.iPadOS
│
├── MyApp.Domain.Tests
├── MyApp.Application.Tests
├── MyApp.Infrastructure.Tests      ← optional (--NoApi)
├── MyApp.API.Tests                 ← optional (--NoApi)
├── MyApp.Desktop.Tests
└── MyApp.Mobile.Tests
```

---

## Dependency Graph

```
MyApp.Domain
    ← MyApp.Application
        ← MyApp.Infrastructure
            ← MyApp.API
        ← MyApp.Views.Desktop
            ← MyApp.Desktop
            ← MyApp.Browser
        ← MyApp.Mobile
            ← MyApp.Android.Phone
            ← MyApp.Android.Tablet
            ← MyApp.iOS
            ← MyApp.iPadOS
```

No project references anything above itself in this graph. Infrastructure and API are server-side only — client projects never reference them.

---

## Project Responsibilities

---

### MyApp.Domain

Pure domain layer. No dependencies on anything. The one project shared across the entire solution including the API. Changes here affect everyone.

```
MyApp.Domain/
    Entities/               ← POCOs, pure domain objects
    Enums/                  ← domain enumerations
    Exceptions/             ← domain-specific exceptions
    Interfaces/
        Repositories/       ← IProductRepository etc
        Services/           ← IProductService etc
    ValueObjects/           ← immutable domain value types
```

**NuGet references:** none\
**Project references:** none

---

### MyApp.Application

Orchestration and shared HTTP contracts. Shared between the API and both client families. The correct home for request/response DTOs — not Domain. Domain does not know what HTTP is.

```
MyApp.Application/
    DTOs/
        Requests/           ← inbound HTTP contract shapes
        Responses/          ← outbound HTTP contract shapes
    Interfaces/             ← application-level service interfaces
    Mappings/               ← DTO to/from POCO mapping profiles
    Services/               ← orchestration
    Validators/             ← request validation logic
```

**NuGet references:** none\
**Project references:** MyApp.Domain

---

### MyApp.Infrastructure *(optional — excluded by --NoApi)*

Implements Domain interfaces. Pure data access, no orchestration logic. Orchestration belongs in Application services, not here.

```
MyApp.Infrastructure/
    Data/
        Configurations/     ← EF Core entity configurations
        Migrations/         ← EF Core migrations
    Repositories/           ← implements Domain repository interfaces
    Services/               ← implements Domain service interfaces
```

**NuGet references:** EF Core, its SQLite provider and its tools\
**Project references:** MyApp.Domain, MyApp.Application

---

### MyApp.API *(optional — excluded by --NoApi)*

Thin ASP.NET Core layer. Maps HTTP to Application layer use cases. Controllers should contain no business logic — that lives in Application.

```
MyApp.API/
    Controllers/
    Middleware/
    Extensions/             ← service registration, pipeline setup
    Properties/             ← launchSettings.json
    Program.cs
```

**NuGet references:** none (ASP.NET Core comes with the web SDK)\
**Project references:** MyApp.Application, MyApp.Infrastructure

---

### MyApp.Desktop

Avalonia desktop entry point and all desktop client concerns. Targets Windows, Linux, and macOS through build targets — no separate per-OS projects needed. Views, view models, DTOs and HTTP services live in MyApp.Views.Desktop, shared with the browser target. What stays here is what only a desktop app can do.

```
MyApp.Desktop/
    Assets/                 ← desktop-only icons, images, fonts
    Services/               ← OS-only services: files, tray, notifications
                               implement interfaces from MyApp.Views.Desktop
    Converters/             ← IValueConverter implementations
    Extensions/             ← service registration helpers
    Program.cs
    App.axaml               ← registers the view locator
    App.axaml.cs            ← creates the main window
```

**NuGet references:** Avalonia, Avalonia.Desktop, Fluent theme, Inter font, developer tools (Debug only)\
**Project references:** MyApp.Domain, MyApp.Application, MyApp.Views.Desktop

---

### MyApp.Views.Desktop

Shared desktop class library, consumed by MyApp.Desktop and MyApp.Browser, as MyApp.Mobile is by the mobile entry points. Holds the views and everything they are built on: view models, DTOs and services. It is a separate project so that both apps can reference it without circular dependencies.

Bindings are compiled: each view names its view model in `x:DataType`, so a mistyped binding fails the build.

Where the two apps need different behaviour, the view model uses an interface from `Services/` and each app supplies its own implementation.

```
MyApp.Views.Desktop/
    Assets/                 ← assets the views use, such as the window icon
    Controls/               ← reusable user controls
    Converters/             ← desktop-specific value converters
    DTOs/                   ← desktop-specific DTOs
                               full fat, broadly editable
    Pages/                  ← the main window and full page views
    Services/               ← HTTP client services, and interfaces for
                               what each app implements itself
    ViewModels/
        Base/
            ViewModelBase.cs    ← extends ObservableObject
                                   common desktop VM infrastructure
    ViewLocator.cs          ← finds the view for a view model by name
```

**NuGet references:** Avalonia, Fluent theme, Inter font, CommunityToolkit.Mvvm\
**Project references:** MyApp.Domain, MyApp.Application

---

### MyApp.Browser *(optional — excluded by --NoBrowser)*

Avalonia WASM entry point, running directly on the .NET WebAssembly runtime (no Blazor). Shares desktop views and view models on the basis that a browser on a desktop is a desktop experience. Developers targeting mobile browsers should extract MyApp.Views.Browser and wire accordingly.

Publishing trims the app: code that nothing refers to directly is removed. The view locator finds views by name, so `MyApp.Browser.csproj` keeps the whole MyApp.Views.Desktop assembly (`TrimmerRootAssembly`). The publish still gives warning IL2026 about `ViewLocator`, which is expected. MyApp.Desktop isn't trimmed by default; if you turn trimming on there, add the same line to its project file.

```
MyApp.Browser/
    wwwroot/                ← static web assets
    App.axaml               ← registers the view locator
    App.axaml.cs            ← creates the main view
    Program.cs              ← WASM entry point
```

**NuGet references:** Avalonia.Browser, Fluent theme, Inter font\
**Project references:** MyApp.Domain, MyApp.Application, MyApp.Views.Desktop

---

### MyApp.Mobile

Shared mobile class library. Consumed by all four mobile entry point projects. Contains all mobile concerns — services, SQLite cache, DTOs, ViewModels, and views for both phone and tablet form factors. The view split between phone and tablet lives at the folder level inside this project. The four entry points choose between the phone and tablet views in their respective App.axaml.cs, by passing a `FormFactor` to MobileAppSetup.

Targets `net10.0-android` and, on macOS, `net10.0-ios`. It also targets plain `net10.0`, so that MyApp.Mobile.Tests can run on any computer.

#### On DTOs

Mobile DTOs are record-based and trimmed. Most mobile data is for viewing only, with limited input or editing. Full classes with change tracking are reserved for collections that can be edited or added to on mobile — which should be the minority.

```
MyApp.Mobile/
    Assets/                 ← mobile-specific icons, images
    Cache/
        Entities/           ← SQLite cache table definitions
                               distinct from Domain entities
                               these are a local persistence concern
                               not a domain concern
        Repositories/       ← cache read/write implementations
    Services/               ← HTTP client service implementations
    DTOs/                   ← mobile-specific DTOs
                               record-based for view-only data
                               full classes for editable collections only
    ViewModels/
        Base/
            ViewModelBase.cs    ← extends ObservableObject
                                   place for mobile-specific concerns:
                                   connectivity awareness, cache state
    Views/
        Phone/              ← phone-specific views
        Tablet/             ← tablet-specific views
        Controls/           ← shared mobile controls
    Converters/             ← mobile-specific value converters
    Bootstrap/
        MobileAppSetup.cs   ← creates the phone or tablet main view
                               called by all four entry points
                               takes the form factor as parameter
```

**NuGet references:** Avalonia, Fluent theme, Inter font, CommunityToolkit.Mvvm, sqlite-net-pcl\
**Project references:** MyApp.Domain, MyApp.Application

---

### MyApp.Android.Phone

Android phone entry point. Thin bootstrapper only. All substantive mobile code lives in MyApp.Mobile. The only meaningful difference between the four mobile entry points is which form factor they pass.

```
MyApp.Android.Phone/
    Properties/             ← AndroidManifest.xml
    Resources/              ← splash screen, styles
    Icon.png
    App.axaml
    App.axaml.cs            ← calls MobileAppSetup.Configure()
                               with FormFactor.Phone
    AndroidApplication.cs   ← starts Avalonia
    MainActivity.cs
```

**NuGet references:** Avalonia.Android, AndroidX SplashScreen\
**Project references:** MyApp.Mobile

---

### MyApp.Android.Tablet

Android tablet entry point. Identical structure to Android.Phone. Differs only in passing `FormFactor.Tablet`, which selects Views/Tablet/.

```
MyApp.Android.Tablet/
    Properties/             ← AndroidManifest.xml
    Resources/              ← splash screen, styles
    Icon.png
    App.axaml
    App.axaml.cs            ← calls MobileAppSetup.Configure()
                               with FormFactor.Tablet
    AndroidApplication.cs   ← starts Avalonia
    MainActivity.cs
```

**NuGet references:** Avalonia.Android, AndroidX SplashScreen\
**Project references:** MyApp.Mobile

---

### MyApp.iOS

iOS phone entry point. Built on macOS only: elsewhere this project and MyApp.iPadOS build as empty libraries, so that the rest of the solution still builds (`EnableAppleTargets` in `Directory.Build.props`).

```
MyApp.iOS/
    Resources/              ← launch screen
    App.axaml
    App.axaml.cs            ← calls MobileAppSetup.Configure()
                               with FormFactor.Phone
    AppDelegate.cs          ← starts Avalonia
    Main.cs
    Entitlements.plist
    Info.plist
```

**NuGet references:** Avalonia.iOS, Fluent theme, Inter font\
**Project references:** MyApp.Mobile

---

### MyApp.iPadOS

iPadOS tablet entry point. Apple provides an explicit OS-level split between iOS and iPadOS, making this a genuine separate target rather than a runtime adaptation. Take advantage of it. Built on macOS only, like MyApp.iOS.

```
MyApp.iPadOS/
    Resources/              ← launch screen
    App.axaml
    App.axaml.cs            ← calls MobileAppSetup.Configure()
                               with FormFactor.Tablet
    AppDelegate.cs          ← starts Avalonia
    Main.cs
    Entitlements.plist
    Info.plist
```

**NuGet references:** Avalonia.iOS, Fluent theme, Inter font\
**Project references:** MyApp.Mobile

---

## Test Projects

Test projects mirror their production counterparts in folder structure. No test framework NuGet references are included. The choice of test framework, mocking library, and assertion library is left to the developer. `dotnet test` also needs the `Microsoft.NET.Test.Sdk` package.

Popular options are noted in each placeholder file but not prescribed.

```
MyApp.Domain.Tests/
    Entities/
    ValueObjects/

MyApp.Application.Tests/
    Services/
    Validators/
    Mappings/

MyApp.Infrastructure.Tests/     ← optional (--NoApi)
    Repositories/
    Services/

MyApp.API.Tests/                ← optional (--NoApi)
    Controllers/
    Middleware/

MyApp.Desktop.Tests/
    Services/
    ViewModels/

MyApp.Mobile.Tests/
    Services/
    Cache/
    ViewModels/
```

Each test project contains a single `PlaceholderTests.cs`:

```csharp
// Add your preferred test framework NuGet package to this project.
//
// Popular test frameworks:   xUnit, NUnit, MSTest
// Popular mocking libraries: NSubstitute, Moq, FakeItEasy
// Popular assertion libraries: Shouldly
//
// This project references [ProjectUnderTest] and is ready to go.

public class PlaceholderTests
{
    // Add your tests here
}
```

---

## Key Architectural Decisions

### Why are Desktop and Mobile separate client families?

Desktop and mobile are different consumers of the same API. They have different data shapes, different interaction patterns, different caching strategies, and different what-matters-right-now priorities. The Avalonia Xplat template treats them as the same thing. Here, they are not the same thing.

### Why are there four mobile entry points?

Android and iOS require separate entry point projects by necessity — different build toolchains, different bootstrappers. Android phone and tablet are separate projects because sometimes developing two apps is cleaner than one app doing runtime gymnastics to figure out what size screen it's dealing with. Apple provides an explicit iOS/iPadOS split.

### Why does Browser share Desktop views?

A browser on a desktop is a desktop experience. This is an opinionated default. Fork it if you disagree — that's what the MIT licence is for.

### Why are view models shared between Desktop and Browser?

The two apps show the same views, so they need the same view models. One copy also lets each view name its view model's type, which compiled bindings need. A view model that has to differ in the browser gets a class of its own.

### Why are mobile DTOs record-based?

Most mobile data is for viewing only. Records are immutable, lightweight, and carry no change tracking overhead. The mobile experience is a trimmed, focused conversation with the same underlying data — not a full editing suite that happens to run on a small screen.

### Why is Application a separate layer from Domain?

Domain should be pure — POCOs, interfaces, value objects, business rules with zero external dependencies. Request/response DTOs are HTTP contract concerns, not domain concerns. They live in Application. This distinction matters at template level even if it gets blurred in practice on smaller projects.

The layer's name has one side effect: inside the solution, `Application` means the `MyApp.Application` namespace, not Avalonia's class. The app classes therefore name `Avalonia.Application` in full, and new code that needs that class should too.

### Why are ViewModels not shared between Desktop and Mobile?

ViewModels diverge because the layers below them diverge. Desktop ViewModels bind to full DTOs with broad editability. Mobile ViewModels are more likely to bind to trimmed record-based DTOs with limited editing scope. What starts as 90% overlap quietly becomes 60% overlap as the mobile experience matures. Starting them separate avoids base class contortions later.

### Why are test frameworks not prescribed?

A template that bakes in a test framework is making a choice on behalf of every developer who uses it (even if you *should* choose xUnit). CommunityToolkit.Mvvm is prescribed because it is the de facto standard for Avalonia MVVM development and it's a less controversial opinion. Test frameworks are a different kind of decision and this template stays out of it.

---

## GitHub Repository Structure

```
/
├── .github/
│   ├── scripts/            ← the steps of the workflow
│   └── workflows/
│       └── apple.yml       ← tests the iOS and iPadOS apps in a simulator,
│                             started by hand from the Actions tab
├── .template.config/
│   └── template.json       ← template options and what they exclude
├── src/
│   ├── Directory.Build.props       ← settings shared by all projects
│   ├── Directory.Packages.props    ← all package versions
│   └── [all projects]
├── MyApp.slnx
├── README.md               ← usage instructions
├── TEMPLATE_SPEC.md        ← this file: architecture and rationale
└── LICENSE                 ← MIT
```

---

