//
//  AppDelegate.swift
//  ImagesList
//
//  Created by Vsevolod Lashin on 06.05.2026.
//

import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let assembly = ImagesAssembly()
        window.rootViewController = assembly.assembly()
        window.makeKeyAndVisible()
        self.window = window

        return true
    }

}

