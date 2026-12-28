using UnityEngine;

public class VehicleCameraRig : MonoBehaviour
{
    [Header("Target")]
    [SerializeField] private VehicleController targetVehicle;
    [SerializeField] private Camera targetCamera;

    [Header("Framing")]
    [SerializeField] private Vector3 offset = new Vector3(0f, 2.1f, -5.2f);
    [SerializeField] private float lookAheadDistance = 3.5f;
    [SerializeField] private float heightOffset = 1.25f;

    [Header("Smoothing")]
    [SerializeField] private float positionSmoothTime = 0.12f;
    [SerializeField] private float rotationSmoothSpeed = 8f;

    [Header("Speed FOV & Shake")]
    [SerializeField] private float baseFov = 60f;
    [SerializeField] private float maxSpeedFov = 78f;
    [SerializeField] private float fovReferenceSpeedKmh = 200f;
    [SerializeField] private float fovSmoothSpeed = 6f;
    [SerializeField] private float shakeDecay = 2.5f;
    [SerializeField] private float maxShakeOffset = 0.25f;

    private Vector3 _positionVelocity;
    private float _trauma;
    private Rigidbody _targetBody;

    private void Awake()
    {
        if (targetCamera == null)
        {
            targetCamera = GetComponent<Camera>();
            if (targetCamera == null)
                targetCamera = Camera.main;
        }

        BindTarget(targetVehicle);
    }

    public void BindTarget(VehicleController vehicle)
    {
        targetVehicle = vehicle;
        _targetBody = vehicle != null ? vehicle.GetRigidbody() : null;
        ApplyClassPreset();
    }

    public void AddTrauma(float amount)
    {
        _trauma = Mathf.Clamp01(_trauma + amount);
    }

    private void ApplyClassPreset()
    {
        if (targetVehicle == null || targetVehicle.profile == null)
            return;

        switch (targetVehicle.profile.classType)
        {
            case VehicleClassType.Motorcycle:
                offset = new Vector3(0f, 1.55f, -3.4f);
                heightOffset = 1.05f;
                baseFov = 66f;
                maxSpeedFov = 84f;
                break;

            case VehicleClassType.Bus:
                offset = new Vector3(0f, 3.6f, -9.5f);
                heightOffset = 2.2f;
                baseFov = 58f;
                maxSpeedFov = 70f;
                break;

            case VehicleClassType.Supercar:
            case VehicleClassType.SportsCar:
                offset = new Vector3(0f, 1.75f, -4.8f);
                heightOffset = 1.05f;
                baseFov = 62f;
                maxSpeedFov = 82f;
                break;

            default:
                offset = new Vector3(0f, 2.1f, -5.2f);
                heightOffset = 1.25f;
                baseFov = 60f;
                maxSpeedFov = 78f;
                break;
        }
    }

    private void LateUpdate()
    {
        if (targetVehicle == null)
            return;

        Transform targetTransform = targetVehicle.transform;
        Vector3 desiredPosition = targetTransform.TransformPoint(offset);

        transform.position = Vector3.SmoothDamp(
            transform.position,
            desiredPosition,
            ref _positionVelocity,
            positionSmoothTime
        );

        Vector3 lookTarget =
            targetTransform.position +
            Vector3.up * heightOffset +
            targetTransform.forward * lookAheadDistance;

        Quaternion desiredRotation = Quaternion.LookRotation(
            lookTarget - transform.position,
            Vector3.up
        );

        transform.rotation = Quaternion.Slerp(
            transform.rotation,
            desiredRotation,
            rotationSmoothSpeed * Time.deltaTime
        );

        UpdateFov();
        ApplyShake();
    }

    private void UpdateFov()
    {
        if (targetCamera == null)
            return;

        float speedRatio = Mathf.Clamp01(
            targetVehicle.GetSpeedKmh() / Mathf.Max(1f, fovReferenceSpeedKmh)
        );
        float targetFov = Mathf.Lerp(baseFov, maxSpeedFov, speedRatio);

        targetCamera.fieldOfView = Mathf.Lerp(
            targetCamera.fieldOfView,
            targetFov,
            fovSmoothSpeed * Time.deltaTime
        );
    }

    private void ApplyShake()
    {
        if (_trauma <= 0.001f)
            return;

        float shakeAmount = _trauma * _trauma;
        float time = Time.time * 28f;

        Vector3 shakeOffset = new Vector3(
            (Mathf.PerlinNoise(time, 0f) * 2f - 1f),
            (Mathf.PerlinNoise(0f, time) * 2f - 1f),
            0f
        ) * (maxShakeOffset * shakeAmount);

        transform.position += shakeOffset;
        _trauma = Mathf.Max(0f, _trauma - shakeDecay * Time.deltaTime);
    }

    private void OnCollisionEnter(Collision collision)
    {
        if (_targetBody == null)
            return;

        float impactStrength = Mathf.Clamp01(collision.relativeVelocity.magnitude / 18f);
        if (impactStrength > 0.15f)
            AddTrauma(impactStrength * 0.7f);
    }
}
