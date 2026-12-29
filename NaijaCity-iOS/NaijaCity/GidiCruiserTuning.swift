import Foundation

/// Original gameplay tuning for the Gidi Cruiser.
///
/// Values are tuned for the SceneKit prototype's metre-based world. They are
/// game parameters, not measurements copied from a production vehicle.
enum GidiCruiserTuning {
    static let massKilograms: CGFloat = 2_620

    static let forwardPeakForce: CGFloat = 12_800
    static let reversePeakForce: CGFloat = 5_200
    static let serviceBrakeForce: CGFloat = 1_050
    static let frontAxleDriveShare: CGFloat = 0.42
    static let rearAxleDriveShare: CGFloat = 0.58

    static let maximumForwardSpeedKmh: Double = 205
    static let maximumReverseSpeedKmh: Double = 32

    static let maximumSteeringAngleRadians: CGFloat = 0.48
    static let minimumHighSpeedSteeringFactor: CGFloat = 0.34
    static let steeringFadeStartKmh: Double = 55
    static let steeringFadeEndKmh: Double = 185

    static let wheelRadiusMetres: CGFloat = 0.46
    static let wheelWidthMetres: CGFloat = 0.34
    static let suspensionRestLengthMetres: CGFloat = 0.50
    static let suspensionStiffness: CGFloat = 39
    static let suspensionDamping: CGFloat = 5.1
    static let tyreFrictionSlip: CGFloat = 2.38

    static func forwardForce(speedKmh: Double, driveMultiplier: CGFloat) -> CGFloat {
        guard speedKmh < maximumForwardSpeedKmh else { return 0 }
        let normalizedSpeed = min(1, max(0, speedKmh / maximumForwardSpeedKmh))
        let torqueFalloff = CGFloat(1 - pow(normalizedSpeed, 1.35) * 0.78)
        return forwardPeakForce * torqueFalloff * driveMultiplier
    }

    static func reverseForce(speedKmh: Double) -> CGFloat {
        guard speedKmh < maximumReverseSpeedKmh else { return 0 }
        let normalizedSpeed = min(1, max(0, speedKmh / maximumReverseSpeedKmh))
        let torqueFalloff = CGFloat(1 - normalizedSpeed * 0.68)
        return reversePeakForce * torqueFalloff
    }

    static func steeringAngle(
        direction: CGFloat,
        speedKmh: Double,
        driveScale: CGFloat
    ) -> CGFloat {
        guard direction != 0 else { return 0 }
        let range = max(1, steeringFadeEndKmh - steeringFadeStartKmh)
        let fadeProgress = min(1, max(
            0,
            (speedKmh - steeringFadeStartKmh) / range
        ))
        let speedFactor = 1 - CGFloat(fadeProgress) * (1 - minimumHighSpeedSteeringFactor)
        return direction * maximumSteeringAngleRadians * driveScale * speedFactor
    }

    static func brakingForce(speedKmh: Double) -> CGFloat {
        // Increase braking authority gently at higher speeds without a sudden lock.
        let speedFactor = min(1.22, 0.92 + max(0, speedKmh) / 190)
        return serviceBrakeForce * CGFloat(speedFactor)
    }
}
