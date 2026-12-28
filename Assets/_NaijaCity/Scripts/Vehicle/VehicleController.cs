using System;
using UnityEngine;

[RequireComponent(typeof(Rigidbody))]
public class VehicleController : MonoBehaviour
{
    [Serializable]
    public class WheelUnit
    {
        [Header("Wheel Setup")]
        public Transform suspensionPoint;
        public Transform wheelVisual;
        public bool isFront;
        public bool isLeft;

        [NonSerialized] public bool grounded;
        [NonSerialized] public RaycastHit hit;
        [NonSerialized] public float compression;
    }

    [Header("Vehicle Profile")]
    public VehicleClassProfile profile;

    [Header("Four Wheel Setup")]
    [SerializeField] private WheelUnit[] wheels = new WheelUnit[4];
    [SerializeField] private LayerMask groundLayers = ~0;

    [Header("Input Smoothing")]
    [SerializeField, Min(0.01f)] private float throttleSmoothing = 5f;
    [SerializeField, Min(0.01f)] private float brakeSmoothing = 8f;
    [SerializeField, Min(0.01f)] private float handbrakeSmoothing = 10f;

    [Header("Steering")]
    [SerializeField, Range(0.1f, 1f)] private float highSpeedSteeringFactor = 0.48f;
    [SerializeField, Min(1f)] private float steeringReductionSpeedKmh = 100f;

    [Header("Grip Tuning")]
    [SerializeField, Range(0.1f, 2f)] private float lateralGripMultiplier = 1f;
    [SerializeField, Range(0.1f, 2f)] private float handbrakeGripMultiplier = 1f;

    private Rigidbody body;
    private readonly RaycastHit[] raycastBuffer = new RaycastHit[12];
    private Quaternion[] wheelBaseLocalRotations;
    private float[] wheelSpinAngles;

    private float targetThrottle;
    private float targetSteering;
    private float targetBrake;
    private float targetHandbrake;

    private float currentThrottle;
    private float currentSteering;
    private float currentBrake;
    private float currentHandbrake;

    private bool warnedAboutMotorcycle;

    public float CurrentThrottle => currentThrottle;
    public float CurrentSteering => currentSteering;
    public float CurrentBrake => currentBrake;
    public float CurrentHandbrake => currentHandbrake;

    private void Awake()
    {
        body = GetComponent<Rigidbody>();

        if (profile == null)
        {
            Debug.LogError("VehicleController requires a VehicleClassProfile.", this);
            enabled = false;
            return;
        }

        if (profile.classType == VehicleClassType.Motorcycle)
        {
            Debug.LogError(
                "Motorcycles need the separate two-wheel controller. VehicleController is for four-wheel vehicles.",
                this
            );
            warnedAboutMotorcycle = true;
            enabled = false;
            return;
        }

        body.mass = Mathf.Max(1f, profile.mass);
        body.centerOfMass = profile.centerOfMassOffset;
        body.interpolation = RigidbodyInterpolation.Interpolate;

        if (wheels == null || wheels.Length != 4)
        {
            Debug.LogError("VehicleController requires exactly four WheelUnit entries.", this);
            enabled = false;
            return;
        }

        wheelBaseLocalRotations = new Quaternion[wheels.Length];
        wheelSpinAngles = new float[wheels.Length];

        for (int i = 0; i < wheels.Length; i++)
        {
            if (wheels[i] == null || wheels[i].suspensionPoint == null)
            {
                Debug.LogError("Every wheel needs a Suspension Point transform.", this);
                enabled = false;
                return;
            }

            if (wheels[i].wheelVisual != null)
                wheelBaseLocalRotations[i] = wheels[i].wheelVisual.localRotation;
        }
    }

    public void SetInputs(float throttle, float steering, float brake, bool handbrake)
    {
        SetInputs(throttle, steering, brake, handbrake ? 1f : 0f);
    }

    public void SetInputs(float throttle, float steering, float brake, float handbrake)
    {
        targetThrottle = Mathf.Clamp(throttle, -1f, 1f);
        targetSteering = Mathf.Clamp(steering, -1f, 1f);
        targetBrake = Mathf.Clamp01(brake);
        targetHandbrake = Mathf.Clamp01(handbrake);
    }

    public float GetSpeedKmh()
    {
        if (body == null)
            return 0f;

        return body.linearVelocity.magnitude * 3.6f;
    }

    public float GetSignedSpeedKmh()
    {
        if (body == null)
            return 0f;

        return Vector3.Dot(body.linearVelocity, transform.forward) * 3.6f;
    }

    public bool IsGrounded()
    {
        if (wheels == null)
            return false;

        for (int i = 0; i < wheels.Length; i++)
        {
            if (wheels[i] != null && wheels[i].grounded)
                return true;
        }

        return false;
    }

    public Rigidbody GetRigidbody()
    {
        return body;
    }

    private void FixedUpdate()
    {
        if (body == null || profile == null || wheels == null || wheels.Length != 4)
            return;

        float dt = Time.fixedDeltaTime;

        currentThrottle = Mathf.MoveTowards(
            currentThrottle,
            targetThrottle,
            throttleSmoothing * dt
        );

        currentSteering = Mathf.MoveTowards(
            currentSteering,
            targetSteering,
            Mathf.Max(0.01f, profile.steerSpeed) * dt
        );

        currentBrake = Mathf.MoveTowards(
            currentBrake,
            targetBrake,
            brakeSmoothing * dt
        );

        currentHandbrake = Mathf.MoveTowards(
            currentHandbrake,
            targetHandbrake,
            handbrakeSmoothing * dt
        );

        UpdateSuspension();
        ApplyAntiRoll();
        ApplyDrive();
        ApplyBraking();
        ApplyLateralGrip();
        ApplyYawAssist();
        UpdateWheelSpin();
    }

    private void UpdateSuspension()
    {
        Vector3 downDirection = -transform.up;
        float rayLength = profile.restLength + profile.wheelRadius;

        for (int i = 0; i < wheels.Length; i++)
        {
            WheelUnit wheel = wheels[i];
            wheel.grounded = false;
            wheel.compression = 0f;

            if (!TryGetGroundHit(
                wheel.suspensionPoint.position,
                downDirection,
                rayLength,
                out RaycastHit hit
            ))
                continue;

            wheel.grounded = true;
            wheel.hit = hit;

            float suspensionLength = Mathf.Clamp(
                hit.distance - profile.wheelRadius,
                0f,
                profile.restLength
            );

            wheel.compression = Mathf.Clamp(
                profile.restLength - suspensionLength,
                0f,
                profile.restLength
            );

            Vector3 pointVelocity = body.GetPointVelocity(wheel.suspensionPoint.position);
            float velocityAlongNormal = Vector3.Dot(pointVelocity, hit.normal);

            float springForce =
                (wheel.compression * profile.springStiffness) -
                (velocityAlongNormal * profile.damping);

            springForce = Mathf.Clamp(
                springForce,
                0f,
                profile.maxSuspensionForce
            );

            body.AddForceAtPosition(
                hit.normal * springForce,
                wheel.suspensionPoint.position,
                ForceMode.Force
            );
        }
    }

    private bool TryGetGroundHit(
        Vector3 origin,
        Vector3 direction,
        float distance,
        out RaycastHit bestHit
    )
    {
        bestHit = default;

        int hitCount = Physics.RaycastNonAlloc(
            origin,
            direction,
            raycastBuffer,
            distance,
            groundLayers,
            QueryTriggerInteraction.Ignore
        );

        float nearestDistance = float.MaxValue;
        bool found = false;

        for (int i = 0; i < hitCount; i++)
        {
            Collider candidate = raycastBuffer[i].collider;

            if (candidate == null)
                continue;

            Transform candidateTransform = candidate.transform;

            if (candidateTransform == transform || candidateTransform.IsChildOf(transform))
                continue;

            if (raycastBuffer[i].distance < nearestDistance)
            {
                nearestDistance = raycastBuffer[i].distance;
                bestHit = raycastBuffer[i];
                found = true;
            }
        }

        return found;
    }

    private void ApplyAntiRoll()
    {
        if (profile.antiRollStiffness <= 0f)
            return;

        for (int i = 0; i < wheels.Length; i++)
        {
            WheelUnit left = wheels[i];

            if (!left.isLeft || !left.grounded)
                continue;

            for (int j = 0; j < wheels.Length; j++)
            {
                WheelUnit right = wheels[j];

                if (right.isLeft || !right.grounded || right.isFront != left.isFront)
                    continue;

                float antiRollForce =
                    (left.compression - right.compression) *
                    profile.antiRollStiffness;

                body.AddForceAtPosition(
                    -transform.up * antiRollForce,
                    left.hit.point,
                    ForceMode.Force
                );

                body.AddForceAtPosition(
                    transform.up * antiRollForce,
                    right.hit.point,
                    ForceMode.Force
                );

                break;
            }
        }
    }

    private void ApplyDrive()
    {
        if (Mathf.Abs(currentThrottle) < 0.001f)
            return;

        int drivenWheelCount = 0;

        for (int i = 0; i < wheels.Length; i++)
        {
            if (IsDrivenWheel(wheels[i]))
                drivenWheelCount++;
        }

        if (drivenWheelCount == 0)
            return;

        float signedSpeed = GetSignedSpeedKmh();
        float maximumForwardSpeed = profile.maxSpeedKmh;
        float maximumReverseSpeed = profile.maxSpeedKmh * 0.35f;

        if (currentThrottle > 0f && signedSpeed >= maximumForwardSpeed)
            return;

        if (currentThrottle < 0f && signedSpeed <= -maximumReverseSpeed)
            return;

        float engineForce = currentThrottle >= 0f
            ? profile.motorForce
            : profile.reverseForce;

        float steerAngle = GetEffectiveSteerAngle();

        for (int i = 0; i < wheels.Length; i++)
        {
            WheelUnit wheel = wheels[i];

            if (!wheel.grounded || !IsDrivenWheel(wheel))
                continue;

            Vector3 driveDirection = transform.forward;

            if (wheel.isFront)
            {
                driveDirection = Quaternion.AngleAxis(
                    steerAngle,
                    transform.up
                ) * transform.forward;
            }

            Vector3 force = driveDirection.normalized *
                (engineForce * currentThrottle / drivenWheelCount);

            body.AddForceAtPosition(
                force,
                wheel.hit.point,
                ForceMode.Force
            );
        }
    }

    private bool IsDrivenWheel(WheelUnit wheel)
    {
        if (wheel == null)
            return false;

        switch (profile.drivetrain)
        {
            case DrivetrainType.FWD:
                return wheel.isFront;

            case DrivetrainType.RWD:
                return !wheel.isFront;

            case DrivetrainType.AWD:
                return true;

            default:
                return false;
        }
    }

    private void ApplyBraking()
    {
        for (int i = 0; i < wheels.Length; i++)
        {
            WheelUnit wheel = wheels[i];

            if (!wheel.grounded)
                continue;

            float brakeAmount = currentBrake;

            if (!wheel.isFront)
                brakeAmount = Mathf.Max(brakeAmount, currentHandbrake);

            if (brakeAmount <= 0.001f)
                continue;

            Vector3 pointVelocity = body.GetPointVelocity(wheel.hit.point);
            Vector3 planarVelocity = Vector3.ProjectOnPlane(
                pointVelocity,
                wheel.hit.normal
            );

            if (planarVelocity.sqrMagnitude < 0.04f)
                continue;

            float handbrakeFactor = !wheel.isFront ? 0.8f : 0f;
            float brakeForce = profile.brakeForce *
                (currentBrake + currentHandbrake * handbrakeFactor);

            body.AddForceAtPosition(
                -planarVelocity.normalized * brakeForce / wheels.Length,
                wheel.hit.point,
                ForceMode.Force
            );
        }
    }

    private void ApplyLateralGrip()
    {
        float steerAngle = GetEffectiveSteerAngle();

        for (int i = 0; i < wheels.Length; i++)
        {
            WheelUnit wheel = wheels[i];

            if (!wheel.grounded)
                continue;

            Vector3 wheelForward = transform.forward;

            if (wheel.isFront)
            {
                wheelForward = Quaternion.AngleAxis(
                    steerAngle,
                    transform.up
                ) * transform.forward;
            }

            wheelForward = Vector3.ProjectOnPlane(
                wheelForward,
                wheel.hit.normal
            ).normalized;

            Vector3 wheelRight = Vector3.Cross(
                wheel.hit.normal,
                wheelForward
            ).normalized;

            Vector3 pointVelocity = body.GetPointVelocity(wheel.hit.point);
            float lateralSpeed = Vector3.Dot(pointVelocity, wheelRight);

            float grip = wheel.isFront
                ? profile.frontLateralGrip
                : profile.rearLateralGrip;

            if (!wheel.isFront && currentHandbrake > 0f)
            {
                grip = Mathf.Lerp(
                    grip,
                    profile.handbrakeGrip,
                    currentHandbrake
                ) * handbrakeGripMultiplier;
            }

            grip *= lateralGripMultiplier;

            float lateralForce = -lateralSpeed * body.mass * 0.25f * grip;
            float maximumGripForce = profile.maxSuspensionForce * 0.5f;

            lateralForce = Mathf.Clamp(
                lateralForce,
                -maximumGripForce,
                maximumGripForce
            );

            body.AddForceAtPosition(
                wheelRight * lateralForce,
                wheel.hit.point,
                ForceMode.Force
            );
        }
    }

    private void ApplyYawAssist()
    {
        if (profile.yawAssistDamping <= 0f)
            return;

        float yawRate = Vector3.Dot(body.angularVelocity, transform.up);

        body.AddTorque(
            -transform.up * yawRate * profile.yawAssistDamping,
            ForceMode.Acceleration
        );
    }

    private float GetEffectiveSteerAngle()
    {
        float speedRatio = Mathf.Clamp01(
            GetSpeedKmh() / Mathf.Max(1f, steeringReductionSpeedKmh)
        );

        float steeringScale = Mathf.Lerp(
            1f,
            highSpeedSteeringFactor,
            speedRatio
        );

        return currentSteering * profile.maxSteerAngle * steeringScale;
    }

    private void UpdateWheelSpin()
    {
        float radius = Mathf.Max(0.05f, profile.wheelRadius);
        float signedSpeed = Vector3.Dot(body.linearVelocity, transform.forward);

        float degreesPerSecond = (signedSpeed / radius) * Mathf.Rad2Deg;

        for (int i = 0; i < wheelSpinAngles.Length; i++)
        {
            wheelSpinAngles[i] = Mathf.Repeat(
                wheelSpinAngles[i] + degreesPerSecond * Time.fixedDeltaTime,
                360f
            );
        }
    }

    private void LateUpdate()
    {
        if (wheels == null || wheelBaseLocalRotations == null)
            return;

        float steerAngle = GetEffectiveSteerAngle();

        for (int i = 0; i < wheels.Length; i++)
        {
            WheelUnit wheel = wheels[i];

            if (wheel == null || wheel.wheelVisual == null || wheel.suspensionPoint == null)
                continue;

            if (wheel.grounded)
            {
                wheel.wheelVisual.position =
                    wheel.hit.point + wheel.hit.normal * profile.wheelRadius;
            }
            else
            {
                wheel.wheelVisual.position =
                    wheel.suspensionPoint.position -
                    transform.up * profile.restLength;
            }

            float visualSteer = wheel.isFront ? steerAngle : 0f;

            wheel.wheelVisual.localRotation =
                wheelBaseLocalRotations[i] *
                Quaternion.Euler(wheelSpinAngles[i], visualSteer, 0f);
        }
    }

    private void OnDisable()
    {
        targetThrottle = 0f;
        targetSteering = 0f;
        targetBrake = 0f;
        targetHandbrake = 0f;
        currentThrottle = 0f;
        currentSteering = 0f;
        currentBrake = 0f;
        currentHandbrake = 0f;
    }
}
