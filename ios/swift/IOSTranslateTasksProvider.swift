import UIKit
import SwiftUI

extension UIView {
    func pinEdges(to view: UIView) {
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            leadingAnchor.constraint(equalTo: view.leadingAnchor),
            trailingAnchor.constraint(equalTo: view.trailingAnchor),
            topAnchor.constraint(equalTo: view.topAnchor),
            bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
}

/// Event callback. Its Objective-C type, `void (^)(NSDictionary *)`, matches
/// React Native's `RCTDirectEventBlock`, so this file needs no React import and
/// can be built as its own Swift target (Swift Package Manager).
public typealias IOSTranslateTasksEventBlock = ([String: Any]) -> Void

// The explicit Objective-C name keeps the class name independent of the Swift
// module (the pod with CocoaPods, a separate Swift target with SwiftPM).
@objc(IOSTranslateTasksProvider)
public class IOSTranslateTasksProvider: UIView {
    private var props = Props()
    private var hostingController: UIHostingController<AnyView>?

    @objc public var texts: [String] = [] {
        didSet {
            props.texts = texts
        }
    }

    @objc public var sourceLanguage: String? {
        didSet {
            props.sourceLanguage = sourceLanguage
        }
    }

    @objc public var targetLanguage: String? {
        didSet {
            props.targetLanguage = targetLanguage
        }
    }

    @objc public var onSuccess: IOSTranslateTasksEventBlock? {
        didSet {
            props.onSuccess = { [weak self] translatedTexts in
                self?.onSuccess?(["translatedTexts": translatedTexts])
            }
        }
    }

    @objc public var onError: IOSTranslateTasksEventBlock? {
        didSet {
            props.onError = { [weak self] error in
                self?.onError?(["error": error])
            }
        }
    }

    @objc public var shouldTranslate: Bool = false {
        didSet {
            if #available(iOS 18.0, *) {
                props.shouldTranslate = shouldTranslate
                hostingController?.view.isHidden = !shouldTranslate
            } else {
                onError?(["error": "iOS 18 or higher is required for translation functionality"])
            }
        }
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        setupView()
    }

    private func setupView() {
        if self.hostingController != nil {
            return
        }

        if #available(iOS 18.0, *) {
          let translateTasks = IOSTranslateTasks(props: props)
          self.hostingController = UIHostingController(rootView: AnyView(translateTasks))

          if let hostingController = self.hostingController {
              hostingController.view.isHidden = !shouldTranslate
              addSubview(hostingController.view)
              hostingController.view.pinEdges(to: self)
              addToClosestParentViewController(hostingController)
          }
        }
    }

    /// Same as React Native's `reactAddControllerToClosestParent:`, without
    /// depending on React: attach the controller to the first view controller
    /// found above this view in the responder chain.
    private func addToClosestParentViewController(_ controller: UIViewController) {
        guard controller.parent == nil else {
            return
        }
        var responder: UIResponder? = superview
        while let current = responder {
            if let parent = current as? UIViewController {
                parent.addChild(controller)
                controller.didMove(toParent: parent)
                return
            }
            responder = current.next
        }
    }
}
