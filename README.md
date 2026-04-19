# 🚀 VIPER Module Generator (UIKit + SwiftUI)

A production-ready CLI generator for creating VIPER modules with support for both **UIKit** and **SwiftUI**.

This tool helps you bootstrap scalable, testable, and maintainable iOS modules with clean architecture out of the box.

---

# ✨ Features

* 🔥 Supports **UIKit** and **SwiftUI**
* 🧩 Clean VIPER architecture
* 🔁 ModuleInput / ModuleOutput communication
* 🧠 Context-based initialization
* ⚡️ async/await ready
* 🧪 Test-friendly structure
* 🧱 Scalable and modular

---

# ⚙️ Requirements

* macOS
* Swift 5+
* Xcode 14+

---

# 🚀 Usage

## Recommended (works on corporate Macs)

```bash
swift viper-gen.swift ModuleName --ui [uikit|swiftui]
```

---

## Examples

### UIKit (default)

```bash
swift viper-gen.swift UserProfile
```

---

### SwiftUI

```bash
swift viper-gen.swift UserProfile --ui swiftui
```

---

# 📁 Generated Structure

```text
UserProfile/
├── UserProfileContext.swift
├── UserProfileProtocols.swift
├── UserProfilePresenter.swift
├── UserProfileInteractor.swift
├── UserProfileRouter.swift
├── UserProfileAssembly.swift
├── UserProfileModels.swift
```

### UIKit

```text
├── UserProfileViewController.swift
```

---

### SwiftUI

```text
├── UserProfileView.swift
├── UserProfileViewModel.swift
```

---

# 🧠 Architecture Overview

```text
Coordinator
   ↓
Assembly.build(context)
   ↓
Module (view + input)
   ↓
Presenter
   ↓
Interactor
   ↓
Output → Coordinator
```

---

# 🧩 Core Concepts

## Context

Used to pass input data into a module:

```swift
struct UserProfileContext {
    let userId: String
    weak var output: UserProfileModuleOutput?
}
```

---

## ModuleInput

Allows controlling the module from outside:

```swift
module.input.refresh()
```

---

## ModuleOutput

Used to communicate events back to the parent:

```swift
protocol UserProfileModuleOutput: AnyObject {
    func userProfileDidFinish()
}
```

---

## Assembly

Responsible for building and wiring dependencies:

```swift
let module = UserProfileAssembly.build(context: context)
navigationController?.pushViewController(module.view, animated: true)
```

---

# 🧩 SwiftUI Integration

When using `--ui swiftui`:

* Generates `SwiftUI View`
* Generates `ViewModel`
* Wraps everything in `UIHostingController`

```swift
let hosting = UIHostingController(rootView: view)
```

---

# 🧪 Example Usage

```swift
final class ParentViewController: UIViewController, UserProfileModuleOutput {

    func openProfile() {
        let context = UserProfileContext(output: self)

        let module = UserProfileAssembly.build(context: context)
        navigationController?.pushViewController(module.view, animated: true)
    }

    func userProfileDidFinish() {
        print("Flow finished")
    }
}
```

---

# ⚠️ Running on Corporate Macs

Do NOT run:

```bash
./viper-gen.swift
```

Use:

```bash
swift viper-gen.swift ModuleName
```

This avoids permission issues on managed (MDM) devices.

---

# 💡 Tips

### Create a shortcut (alias)

```bash
alias viper-gen="swift ~/tools/viper-gen.swift"
```

Then run:

```bash
viper-gen UserProfile --ui swiftui
```

---

# 🛣 Roadmap

* [ ] Coordinator generator
* [ ] DI container integration
* [ ] Feature-based modules
* [ ] Unit test templates
* [ ] SwiftUI NavigationStack support

---

# 🤝 Contributing

Contributions, ideas, and improvements are welcome.

---

# 📄 License

MIT
