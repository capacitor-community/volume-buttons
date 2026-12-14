//
//  VolumeButtonsPlugin.swift
//
//  Created by Alex Ryltsov on 12/26/23.
//

import Foundation
import Capacitor
import UIKit

@objc(VolumeButtonsPlugin)
public class VolumeButtonsPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "VolumeButtonsPlugin"
    public let jsName = "VolumeButtons"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "isWatching", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "watchVolume", returnType: CAPPluginReturnCallback),
        CAPPluginMethod(name: "clearWatch", returnType: CAPPluginReturnPromise)
    ]

    private var activeWatch: CAPPluginCall?
    private let volumeHandler = VolumeButtonsHandler()

    override public func load() {
        volumeHandler.hostWindow = { [weak self] in
            self?.bridge?.webView?.window ?? self?.bridge?.viewController?.viewIfLoaded?.window
        }
    }

    @objc func isWatching(_ call: CAPPluginCall) {
        DispatchQueue.main.async {
            call.resolve(["value": self.volumeHandler.isStarted])
        }
    }

    @objc func watchVolume(_ call: CAPPluginCall) {
        DispatchQueue.main.async {
            guard !self.volumeHandler.isStarted else {
                call.resolve(["watchError": "Volume buttons has already been watched"])
                return
            }

            call.keepAlive = true
            self.activeWatch = call
            self.volumeHandler.handlerBlock = { [weak self] direction in
                self?.activeWatch?.resolve(["direction": direction])
            }

            self.volumeHandler.startHandler(call.getBool("disableSystemVolumeHandler", false))
        }
    }

    @objc func clearWatch(_ call: CAPPluginCall) {
        DispatchQueue.main.async {
            guard self.volumeHandler.isStarted else {
                call.reject("Volume buttons has not been watched")
                return
            }

            self.volumeHandler.stopHandler()
            self.volumeHandler.handlerBlock = nil
            if let watch = self.activeWatch {
                self.activeWatch = nil
                watch.keepAlive = false
                watch.resolve()
                self.bridge?.releaseCall(watch)
            }
            call.resolve()
        }
    }
}
