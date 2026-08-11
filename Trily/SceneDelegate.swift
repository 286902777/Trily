//
//  SceneDelegate.swift
//  Trily
//
//  Created by myfy on 2026/7/9.
//

import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    private var appFlowController: AppFlowController?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else {
            return
        }

        let window = UIWindow(windowScene: windowScene)
        let appFlowController = AppFlowController(window: window)
        self.window = window
        self.appFlowController = appFlowController
        appFlowController.start()
    }
}
