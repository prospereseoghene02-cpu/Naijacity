using UnityEngine;

[DisallowMultipleComponent]
[RequireComponent(typeof(VehicleController))]
public class VehicleSeat : MonoBehaviour
{
    [Header("Driver Anchors")]
    [SerializeField] private Transform driverSeatAnchor;
    [SerializeField] private Transform exitPoint;
    [SerializeField] private Transform interiorCameraAnchor;

    [Header("Steering Wheel")]
    [SerializeField] private Transform steeringWheel;
    [SerializeField] private Vector3 steeringWheelLocalAxis = Vector3.forward;
    [SerializeField, Min(1f)] private float steeringWheelMaxDegrees = 450f;

    [Header("Driver Hand Targets")]
    [SerializeField] private Transform leftHandTarget;
    [SerializeField] private Transform rightHandTarget;

    private VehicleController vehicleController;
    private Quaternion steeringWheelRestRotation;
    private NaijaCityVehicleInteraction currentOccupant;

    public VehicleController Vehicle => vehicleController;
    public Transform DriverSeatAnchor => driverSeatAnchor;
    public Transform ExitPoint => exitPoint;
    public Transform InteriorCameraAnchor => interiorCameraAnchor;
    public Transform LeftHandTarget => leftHandTarget;
    public Transform RightHandTarget => rightHandTarget;
    public bool IsOccupied => currentOccupant != null;
    public bool CanEnter => isActiveAndEnabled &&
                            vehicleController != null &&
                            vehicleController.enabled &&
                            !IsOccupied &&
                            driverSeatAnchor != null;

    private void Awake()
    {
        vehicleController = GetComponent<VehicleController>();

        if (steeringWheel != null)
            steeringWheelRestRotation = steeringWheel.localRotation;
    }

    public bool TryOccupy(NaijaCityVehicleInteraction occupant)
    {
        if (occupant == null || !CanEnter)
            return false;

        currentOccupant = occupant;
        return true;
    }

    public void Release(NaijaCityVehicleInteraction occupant)
    {
        if (currentOccupant != occupant)
            return;

        currentOccupant = null;
        SetSteeringVisual(0f);
        if (vehicleController != null)
            vehicleController.SetInputs(0f, 0f, 0f, false);
    }

    public void SetSteeringVisual(float normalizedSteering)
    {
        if (steeringWheel == null)
            return;

        Vector3 axis = steeringWheelLocalAxis.sqrMagnitude > 0.001f
            ? steeringWheelLocalAxis.normalized
            : Vector3.forward;

        float angle = -Mathf.Clamp(normalizedSteering, -1f, 1f) *
                      steeringWheelMaxDegrees;

        steeringWheel.localRotation =
            steeringWheelRestRotation * Quaternion.AngleAxis(angle, axis);
    }
}
