/*
 * @capacitor-community/volume-buttons plugin
 *
 * This software contains code derived from or inspired by the following sources:
 *
 * 1. Original code from the VolumeButtonHandler, licensed under the Apache License, Version 2.0.
 *    - Original code URL: https://github.com/CipherBitCorp/VolumeButtonHandler
 *    - Original code authors: CipherBit Corp.
 *    - Original code license: Apache License, Version 2.0
 *
 * 2. Modifications made by Alex Ryltsov to the original code:
 *    - change some access modifiers for variables
 *    - removed sessionContext variable and its usage
 *    - changed MPVolumeView and initialization and the way it is inserted/added to the parent view
 *    - minor updates to AVAudioSession outputVolume KVO changes observation/handling
 *    - changed setSystemVolume to use the existing MPVolumeView instance instaed of re-creating it
 *    - replaced upBlock and downBlock with the single handlerBlock
 *    - changed to report volume direction change only
 *    - added workaround to restart the audio session when the app returns from the background to foreground
 *    - other minor fixes and improvements
 *
 * The original code and any modifications are subject to the terms and conditions of the Apache License,
 * Version 2.0. A copy of the Apache License, Version 2.0 can be found at http://www.apache.org/licenses/LICENSE-2.0.
 *
 * You may obtain a copy of the Apache License, Version 2.0 along with this software.
 * If not, see http://www.apache.org/licenses/LICENSE-2.0.
 */

import Foundation
import MediaPlayer
import AVFoundation
import AVFAudio
import UIKit

public typealias VolumeButtonBlock = (_ direction: String) -> Void

public class VolumeButtonsHandler: NSObject {

    private var initialVolume: CGFloat = 0.0
    private var session: AVAudioSession?
    private var volumeView: MPVolumeView?
    private var watchGeneration = 0
    var hostWindow: () -> UIWindow? = {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }?
            .keyWindow
    }

    private var activatedAt: TimeInterval?
    private var scheduledReset: DispatchWorkItem?
    private var pendingReset: (target: Float, startedAt: TimeInterval)?

    private var disableSystemVolumeHandler = false
    private var exactJumpsOnly: Bool = false

    private var observation: NSKeyValueObservation?
    private let tag = "VolumeButtonHandler"

    static let maxVolume: CGFloat = 0.95
    static let minVolume: CGFloat = 0.05

    public var handlerBlock: VolumeButtonBlock?
    public var currentVolume: Float = 0.0
    public var isStarted = false

    private func attachVolumeView(to window: UIWindow) {
        let view = volumeView ?? MPVolumeView(frame: CGRect(x: 0, y: -100, width: 0, height: 0))
        volumeView = view
        view.isHidden = !disableSystemVolumeHandler
        if view.superview !== window {
            window.insertSubview(view, at: 0)
        }
    }

    deinit {
        stopHandler()
    }

    public func startHandler(_ disableSystemVolumeHandler: Bool) {
        guard !isStarted else { return }
        self.disableSystemVolumeHandler = disableSystemVolumeHandler
        if let window = hostWindow(), window.windowScene?.activationState == .foregroundActive {
            activatedAt = ProcessInfo.processInfo.systemUptime
            attachVolumeView(to: window)
        }
        setupSession()
    }

    public func stopHandler() {
        guard isStarted else { return }
        isStarted = false
        watchGeneration += 1
        suspendWatch()
        observation = nil
        if let volumeView = volumeView {
            DispatchQueue.main.async {
                volumeView.removeFromSuperview()
            }
            self.volumeView = nil
        }
        let notifications = NotificationCenter.default
        notifications.removeObserver(self, name: AVAudioSession.interruptionNotification, object: nil)
        notifications.removeObserver(self, name: UIScene.willDeactivateNotification, object: nil)
        notifications.removeObserver(self, name: UIScene.didActivateNotification, object: nil)
        notifications.removeObserver(self, name: UIWindow.didBecomeKeyNotification, object: nil)
    }

    @objc func setupSession() {
        guard !isStarted else { return }
        isStarted = true
        self.session = AVAudioSession.sharedInstance()
        setInitialVolume()
        do {
            try session?.setCategory(.playback, options: .mixWithOthers)
            try session?.setActive(true)
        } catch {
            print("Error setupSession: \(error)")
        }

        let generation = watchGeneration
        observation = session?.observe(\.outputVolume, options: [.new, .old]) { [weak self] _, change in
            guard let newVolume = change.newValue, let oldVolume = change.oldValue else { return }
            let observedAt = ProcessInfo.processInfo.systemUptime
            DispatchQueue.main.async {
                guard let self = self, self.watchGeneration == generation else { return }
                self.handleVolumeChange(from: oldVolume, to: newVolume, observedAt: observedAt)
            }
        }

        let notifications = NotificationCenter.default
        notifications.addObserver(
            self, selector: #selector(audioSessionInterrupted(notification:)),
            name: AVAudioSession.interruptionNotification, object: nil
        )
        notifications.addObserver(
            self, selector: #selector(sceneDidChangeActive(notification:)),
            name: UIScene.willDeactivateNotification, object: nil
        )
        notifications.addObserver(
            self, selector: #selector(sceneDidChangeActive(notification:)),
            name: UIScene.didActivateNotification, object: nil
        )
        notifications.addObserver(
            self, selector: #selector(windowDidBecomeKey(notification:)),
            name: UIWindow.didBecomeKeyNotification, object: nil
        )
    }

    private func handleVolumeChange(from oldVolume: Float, to newVolume: Float, observedAt: TimeInterval) {
        guard let activatedAt = activatedAt, observedAt >= activatedAt, oldVolume != newVolume else { return }

        if let reset = pendingReset {
            // The slider changes the observed volume too. Ignore only the immediate change toward its target.
            pendingReset = nil
            if observedAt >= reset.startedAt, observedAt - reset.startedAt < 0.25,
               abs(newVolume - reset.target) < abs(oldVolume - reset.target) {
                return
            }
        }

        let difference = abs(newVolume - oldVolume)

        debugPrint("\(tag) Old Vol:%f New Vol:%f Difference = %f", oldVolume, newVolume, difference)

        if exactJumpsOnly && difference < 0.062 && (newVolume == 1.0 || newVolume == 0.0) {
            debugPrint("\(tag) Using a non-standard Jump of %f (%f-%f) which is less than the .0625 because a press of the volume button resulted in hitting min or max volume", difference, oldVolume, newVolume)
        } else if exactJumpsOnly && (difference > 0.063 || difference < 0.062) {
            debugPrint("\(tag) Ignoring non-standard Jump of %f (%f-%f), which is not the .0625 a press of the actually volume button would have resulted in.", difference, oldVolume, newVolume)
            setInitialVolume()
            return
        }

        var direction: String
        if newVolume == 1.0 || newVolume > oldVolume {
            direction = "up"
        } else {
            direction = "down"
        }
        currentVolume = newVolume

        if !disableSystemVolumeHandler {
            // NOTE: Don't reset volume if default handling is enabled
            handlerBlock?(direction)
            return
        }

        // NOTE: Reset volume
        setSystemVolume(initialVolume)
        handlerBlock?(direction)
    }

    func useExactJumpsOnly(enabled: Bool) {
        exactJumpsOnly = enabled
    }

    @objc func audioSessionInterrupted(notification: NSNotification) {
        guard let interruptionDict = notification.userInfo,
              let interruptionType = interruptionDict[AVAudioSessionInterruptionTypeKey] as? UInt else {
            return
        }
        switch AVAudioSession.InterruptionType(rawValue: interruptionType) {
        case .began:
            debugPrint("Audio Session Interruption case started")
        case .ended:
            print("Audio Session interruption case ended")
            do {
                try self.session?.setActive(true)
            } catch {
                print("Error: \(error)")
            }
        default:
            print("Audio Session Interruption Notification case default")
        }
    }

    public func setInitialVolume() {
        guard let session = session else { return }
        initialVolume = CGFloat(session.outputVolume)

        if disableSystemVolumeHandler, initialVolume > VolumeButtonsHandler.maxVolume {
            initialVolume = VolumeButtonsHandler.maxVolume
            setSystemVolume(initialVolume)
        } else if disableSystemVolumeHandler, initialVolume < VolumeButtonsHandler.minVolume {
            initialVolume = VolumeButtonsHandler.minVolume
            setSystemVolume(initialVolume)
        }
        currentVolume = Float(initialVolume)
    }

    @objc func sceneDidChangeActive(notification: Notification) {
        guard isStarted, let scene = notification.object as? UIWindowScene else { return }

        let window = hostWindow()
        if notification.name == UIScene.willDeactivateNotification {
            if window?.windowScene === scene || volumeView?.window?.windowScene === scene {
                suspendWatch()
            }
        } else if let window = window, window.windowScene === scene {
            resumeWatch(in: window)
        }
    }

    @objc private func windowDidBecomeKey(notification: Notification) {
        guard isStarted, let window = notification.object as? UIWindow, hostWindow() === window else { return }
        resumeWatch(in: window)
    }

    private func suspendWatch() {
        activatedAt = nil
        scheduledReset?.cancel()
        scheduledReset = nil
        pendingReset = nil
    }

    private func resumeWatch(in window: UIWindow) {
        guard window.windowScene?.activationState == .foregroundActive else { return }
        attachVolumeView(to: window)
        guard activatedAt == nil else { return }

        activatedAt = ProcessInfo.processInfo.systemUptime
        // Some audio interruptions end without a matching interruption notification.
        if let session = session, !session.isOtherAudioPlaying {
            do {
                try session.setActive(true)
            } catch {
                print("Error restarting volume button session: \(error)")
            }
        }
        setInitialVolume()
    }

    public static func volumeButtonHandler(handlerBlock: VolumeButtonBlock?) -> VolumeButtonsHandler {
        let instance = VolumeButtonsHandler()
        instance.handlerBlock = handlerBlock
        return instance
    }

    func setSystemVolume(_ volume: CGFloat) {
        guard let activatedAt = activatedAt else { return }
        scheduledReset?.cancel()

        let generation = watchGeneration
        let target = Float(volume)
        let reset = DispatchWorkItem { [weak self] in
            guard let self = self, self.watchGeneration == generation, self.activatedAt == activatedAt,
                  let volumeView = self.volumeView, volumeView.window != nil,
                  let volumeSlider = volumeView.subviews.first(where: { $0 is UISlider }) as? UISlider,
                  self.session?.outputVolume != target, volumeSlider.value != target else { return }
            self.pendingReset = (target: target, startedAt: ProcessInfo.processInfo.systemUptime)
            volumeSlider.value = target
        }
        scheduledReset = reset
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: reset)
    }

}
