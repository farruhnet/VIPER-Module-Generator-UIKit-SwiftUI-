#!/usr/bin/swift

import Foundation

let args = CommandLine.arguments

guard args.count > 1 else {
    print("❌ Usage: viper-gen ModuleName --ui [uikit|swiftui]")
    exit(1)
}

let module = args[1]

let uiIndex = args.firstIndex(of: "--ui")
let uiType = uiIndex != nil && args.count > uiIndex! + 1
    ? args[uiIndex! + 1].lowercased()
    : "uikit"

let isSwiftUI = uiType == "swiftui"

func lowerFirst(_ string: String) -> String {
    guard let first = string.first else { return string }
    return first.lowercased() + string.dropFirst()
}

let root = FileManager.default.currentDirectoryPath
let modulePath = "\(root)/\(module)"

try? FileManager.default.createDirectory(atPath: modulePath, withIntermediateDirectories: true)

func write(_ name: String, _ content: String) {
    let path = modulePath + "/\(name)"
    FileManager.default.createFile(atPath: path, contents: content.data(using: .utf8))
}

let eventName = "\(lowerFirst(module))DidFinish"

// Context
let context = "struct \(module)Context { weak var output: \(module)ModuleOutput? }"

// Protocols
let protocols = """
import UIKit

protocol \(module)ViewProtocol: AnyObject { func setupUI() }
protocol \(module)PresenterProtocol: AnyObject { func viewDidLoad() }
protocol \(module)InteractorProtocol: AnyObject { func load() async }
protocol \(module)InteractorOutput: AnyObject {
    func didLoad()
    func didFail(_ error: Error)
}
protocol \(module)RouterProtocol: AnyObject {}

protocol \(module)ModuleInput: AnyObject { func refresh() }
protocol \(module)ModuleOutput: AnyObject {
    func \(eventName)()
}
"""

// Presenter
let presenter = """
final class \(module)Presenter {

    weak var view: \(module)ViewProtocol?
    var interactor: \(module)InteractorProtocol!
    var router: \(module)RouterProtocol!

    private let context: \(module)Context

    init(context: \(module)Context) {
        self.context = context
    }

    private var output: \(module)ModuleOutput? {
        context.output
    }
}

extension \(module)Presenter: \(module)PresenterProtocol {
    func viewDidLoad() {
        view?.setupUI()
        Task { await interactor.load() }
    }
}

extension \(module)Presenter: \(module)InteractorOutput {
    func didLoad() { output?.\(eventName)() }
    func didFail(_ error: Error) {}
}

extension \(module)Presenter: \(module)ModuleInput {
    func refresh() {
        Task { await interactor.load() }
    }
}
"""

// Interactor
let interactor = """
final class \(module)Interactor: \(module)InteractorProtocol {

    weak var presenter: \(module)InteractorOutput?

    func load() async {
        presenter?.didLoad()
    }
}
"""

// Router
let router = """
import UIKit

final class \(module)Router: \(module)RouterProtocol {
    weak var viewController: UIViewController?
}
"""

// UIKit View
let uikitView = """
import UIKit

final class \(module)ViewController: UIViewController {

    var presenter: \(module)PresenterProtocol!

    override func viewDidLoad() {
        super.viewDidLoad()
        presenter.viewDidLoad()
    }
}

extension \(module)ViewController: \(module)ViewProtocol {
    func setupUI() {}
}
"""

// SwiftUI View
let swiftUIView = """
import SwiftUI

struct \(module)View: View {

    @StateObject var viewModel: \(module)ViewModel

    var body: some View {
        VStack {
            Text(viewModel.title)
        }
        .onAppear {
            viewModel.onAppear()
        }
    }
}
"""

// SwiftUI ViewModel
let swiftUIViewModel = """
import Foundation

final class \(module)ViewModel: ObservableObject {

    @Published var title: String = "Hello"

    private let presenter: \(module)PresenterProtocol

    init(presenter: \(module)PresenterProtocol) {
        self.presenter = presenter
    }

    func onAppear() {
        presenter.viewDidLoad()
    }
}
"""

// Assembly
let assembly: String

if isSwiftUI {
    assembly = """
    import UIKit
    import SwiftUI

    struct \(module)Module {
        let view: UIViewController
        let input: \(module)ModuleInput
    }

    final class \(module)Assembly {

        static func build(context: \(module)Context) -> \(module)Module {

            let presenter = \(module)Presenter(context: context)
            let interactor = \(module)Interactor()
            let router = \(module)Router()

            let viewModel = \(module)ViewModel(presenter: presenter)
            let swiftUIView = \(module)View(viewModel: viewModel)

            let viewController = UIHostingController(rootView: swiftUIView)

            presenter.interactor = interactor
            presenter.router = router

            interactor.presenter = presenter
            router.viewController = viewController

            return \(module)Module(
                view: viewController,
                input: presenter
            )
        }
    }
    """
} else {
    assembly = """
    import UIKit

    struct \(module)Module {
        let view: UIViewController
        let input: \(module)ModuleInput
    }

    final class \(module)Assembly {

        static func build(context: \(module)Context) -> \(module)Module {

            let view = \(module)ViewController()
            let presenter = \(module)Presenter(context: context)
            let interactor = \(module)Interactor()
            let router = \(module)Router()

            view.presenter = presenter

            presenter.view = view
            presenter.interactor = interactor
            presenter.router = router

            interactor.presenter = presenter
            router.viewController = view

            return \(module)Module(
                view: view,
                input: presenter
            )
        }
    }
    """
}

let models = "enum \(module)Models {}"

// Write files
write("\(module)Context.swift", context)
write("\(module)Protocols.swift", protocols)
write("\(module)Presenter.swift", presenter)
write("\(module)Interactor.swift", interactor)
write("\(module)Router.swift", router)
write("\(module)Assembly.swift", assembly)
write("\(module)Models.swift", models)

if isSwiftUI {
    write("\(module)View.swift", swiftUIView)
    write("\(module)ViewModel.swift", swiftUIViewModel)
} else {
    write("\(module)ViewController.swift", uikitView)
}

print("🚀 \(module) generated (\(isSwiftUI ? "SwiftUI" : "UIKit"))")
