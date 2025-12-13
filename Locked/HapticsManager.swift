//
//  HapticsManager.swift
//  Locked
//
//  Created by Manoj Gadamsetty on 04/01/26.
//

import UIKit

final class HapticsManager {
    func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    func warning() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }

    func impactLight() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
}
