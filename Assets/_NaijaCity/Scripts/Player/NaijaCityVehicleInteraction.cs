using UnityEngine;

[DisallowMultipleComponent]
public class NaijaCityVehicleInteraction : MonoBehaviour
{
    [Header("Player References")]
    [SerializeField] private NaijaCityPlayerController playerController;
    [SerializeField] private CharacterController characterController;
    [SerializeField] private NaijaCityDriverIK driverIK;
    [SerializeField] private Transform placeholderVisualRoot;

    [Header("Camera References")]
    [SerializeField] private Camera playerCamera;
    [SerializeField] private NaijaCityThirdPersonCamera thirdPersonCamera;

    [Header("Interaction")]
    [SerializeField, Min(0.5f)] private float vehicleSearchRadius = 3.2f;
    [SerializeField] private KeyCode interactKey = KeyCode.E;
    [SerializeField] private KeyCode cameraToggleKey = KeyCode.V;
    [SerializeField] private bool readKeyboardInput = true;

    [Header("Driving Input")]
    [SerializeField, Min(0f)] private float reverseBrakeThresholdKmh = 2f;

    private VehicleSeat currentSeat;
    private VehicleTestInput disabledTestInput;
    private bool testInputWasEnabled;
    private bool interiorCameraActive;

    private Transform originalPlayerParent;
    private float originalCapsuleHeight;
    private float originalCapsuleRadius;
    private Vector3 originalCapsuleCenter;
    private Vector3 originalVisualLocalPosition;
    private Vector3 originalVisualLocalScale;

    private Vector2 mobileDriveInput;
    private float mobileBrake;
    private float mobileHandbrake;
    private float interiorLookYaw;
    private float interiorLookPitch;

    public bool IsDriving => currentSeat != null;
    public bool IsInteriorCameraActive => interiorCameraActive;
    public VehicleSeat CurrentSeat => currentSeat;

    private void Awake()
    {
        if (playerController == null)
            playerController = GetComponent<NaijaCityPlayerController>();

        if (characterController == null)
            characterController = GetComponent<CharacterController>();

        if (driverIK == null)
            driverIK = GetComponent<NaijaCityDriverIK>();

        if (playerCamera == null && Camera.main != null)
            playerCamera = Camera.main;

        if (thirdPersonCamera == null && playerCamera != null)
            thirdPersonCamera = playerCamera.GetComponent<NaijaCityThirdPersonCamera>();

        if (placeholderVisualRoot != null)
        {
            originalVisualLocalPosition = placeholderVisualRoot.localPosition;
            originalVisualLocalScale = placeholderVisualRoot.localScale;
        }

        if (characterController != null)
        {
            originalCapsuleHeight = characterController.height;
            originalCapsuleRadius = characterController.radius;
            originalCapsuleCenter = characterController.center;
        }
    }

    private void Update()
    {
        if (!IsDriving)
        {
            if (readKeyboardInput && Input.GetKeyDown(interactKey))
                RequestInteraction();

            return;
        }

        if (readKeyboardInput && Input.GetKeyDown(interactKey))
        {
            ExitVehicle();
            return;
        }

        if (readKeyboardInput && Input.GetKeyDown(cameraToggleKey))
            ToggleCameraView();

        UpdateDrivingInput();
    }

    // Connect this method to the mobile Enter/Exit vehicle button.
    public void RequestInteraction()
    {
        if (IsDriving)
        {
            ExitVehicle();
            return;
        }

        VehicleSeat nearestSeat = FindNearestAvailableSeat();

        if (nearestSeat != null)
            EnterVehicle(nearestSeat);
    }

    // Connect a mobile steering/throttle control to this method.
    // X is steering (-1 left, +1 right); Y is throttle (-1 reverse, +1 forward).
    public void SetMobileDriveInput(Vector2 input)
    {
        mobileDriveInput = Vector2.ClampMagnitude(input, 1f);
    }

    public void SetMobileBrake(float amount)
    {
        mobileBrake = Mathf.Clamp01(amount);
    }

    public void SetMobileHandbrake(float amount)
    {
        mobileHandbrake = Mathf.Clamp01(amount);
    }

    public void AddInteriorLookDelta(Vector2 delta)
    {
        if (!interiorCameraActive || playerCamera == null)
            return;

        interiorLookYaw = Mathf.Clamp(
            interiorLookYaw + delta.x * 0.12f,
            -85f,
            85f
        );

        interiorLookPitch = Mathf.Clamp(
            interiorLookPitch - delta.y * 0.12f,
            -45f,
            45f
        );

        playerCamera.transform.localRotation =
            Quaternion.Euler(interiorLookPitch, interiorLookYaw, 0f);
    }

    public void ToggleCameraView()
    {
        if (!IsDriving || playerCamera == null || currentSeat.InteriorCameraAnchor == null)
            return;

        if (interiorCameraActive)
            UseThirdPersonVehicleCamera();
        else
            UseInteriorCamera();
    }

    private VehicleSeat FindNearestAvailableSeat()
    {
        Collider[] nearbyColliders = Physics.OverlapSphere(
            transform.position,
            vehicleSearchRadius,
            ~0,
            QueryTriggerInteraction.Collide
        );

        VehicleSeat bestSeat = null;
        float bestDistance = float.MaxValue;

        for (int i = 0; i < nearbyColliders.Length; i++)
        {
            VehicleSeat seat = nearbyColliders[i].GetComponentInParent<VehicleSeat>();

            if (seat == null || !seat.CanEnter)
                continue;

            float distance = Vector3.Distance(
                transform.position,
                seat.DriverSeatAnchor.position
            );

            if (distance < bestDistance)
            {
                bestDistance = distance;
                bestSeat = seat;
            }
        }

        return bestSeat;
    }

    private void EnterVehicle(VehicleSeat seat)
    {
        if (seat == null || !seat.TryOccupy(this))
            return;

        currentSeat = seat;
        originalPlayerParent = transform.parent;

        if (characterController != null)
        {
            characterController.enabled = false;
            characterController.height = 1.12f;
            characterController.center = new Vector3(0f, 0.56f, 0f);
            characterController.radius = Mathf.Min(originalCapsuleRadius, 0.32f);
        }

        if (playerController != null)
        {
            playerController.ClearMobileInput();
            playerController.enabled = false;
        }

        disabledTestInput = seat.Vehicle.GetComponent<VehicleTestInput>();
        testInputWasEnabled = disabledTestInput != null && disabledTestInput.enabled;

        if (disabledTestInput != null)
            disabledTestInput.enabled = false;

        transform.SetParent(seat.DriverSeatAnchor, false);
        transform.localPosition = Vector3.zero;
        transform.localRotation = Quaternion.identity;

        if (placeholderVisualRoot != null)
        {
            placeholderVisualRoot.localPosition = new Vector3(0f, 0.56f, 0f);
            placeholderVisualRoot.localScale = new Vector3(
                originalVisualLocalScale.x,
                originalVisualLocalScale.y * 0.55f,
                originalVisualLocalScale.z
            );
        }

        if (driverIK != null)
            driverIK.SetDrivingSeat(seat);

        if (thirdPersonCamera != null)
        {
            thirdPersonCamera.enabled = true;
            thirdPersonCamera.SetTarget(seat.transform);
        }

        UseThirdPersonVehicleCamera();
        ClearDriveInput();
    }

    private void ExitVehicle()
    {
        if (currentSeat == null)
            return;

        VehicleSeat exitingSeat = currentSeat;
        Transform exitPoint = exitingSeat.ExitPoint;

        Vector3 exitPosition = exitPoint != null
            ? exitPoint.position
            : exitingSeat.transform.position - exitingSeat.transform.right * 1.8f;

        Quaternion exitRotation = exitPoint != null
            ? exitPoint.rotation
            : Quaternion.LookRotation(exitingSeat.transform.forward, Vector3.up);

        if (playerCamera != null)
            playerCamera.transform.SetParent(null, true);

        interiorCameraActive = false;

        if (thirdPersonCamera != null)
        {
            thirdPersonCamera.enabled = true;
            thirdPersonCamera.SetTarget(transform);
        }

        transform.SetParent(originalPlayerParent, true);
        transform.SetPositionAndRotation(exitPosition, exitRotation);

        if (placeholderVisualRoot != null)
        {
            placeholderVisualRoot.localPosition = originalVisualLocalPosition;
            placeholderVisualRoot.localScale = originalVisualLocalScale;
        }

        if (characterController != null)
        {
            characterController.height = originalCapsuleHeight;
            characterController.radius = originalCapsuleRadius;
            characterController.center = originalCapsuleCenter;
            characterController.enabled = true;
        }

        if (playerController != null)
            playerController.enabled = true;

        if (driverIK != null)
            driverIK.SetDrivingSeat(null);

        exitingSeat.Release(this);

        if (disabledTestInput != null && testInputWasEnabled)
            disabledTestInput.enabled = true;

        currentSeat = null;
        disabledTestInput = null;
        ClearDriveInput();
    }

    private void UseInteriorCamera()
    {
        if (playerCamera == null || currentSeat == null ||
            currentSeat.InteriorCameraAnchor == null)
            return;

        if (thirdPersonCamera != null)
            thirdPersonCamera.enabled = false;

        Transform cameraTransform = playerCamera.transform;
        interiorLookYaw = 0f;
        interiorLookPitch = 0f;
        cameraTransform.SetParent(currentSeat.InteriorCameraAnchor, false);
        cameraTransform.localPosition = Vector3.zero;
        cameraTransform.localRotation = Quaternion.identity;

        interiorCameraActive = true;
    }

    private void UseThirdPersonVehicleCamera()
    {
        if (playerCamera != null)
            playerCamera.transform.SetParent(null, true);

        if (thirdPersonCamera != null && currentSeat != null)
        {
            thirdPersonCamera.enabled = true;
            thirdPersonCamera.SetTarget(currentSeat.transform);
        }

        interiorCameraActive = false;
    }

    private void UpdateDrivingInput()
    {
        if (currentSeat == null || currentSeat.Vehicle == null)
            return;

        float throttle = mobileDriveInput.y;
        float steering = mobileDriveInput.x;
        float brake = mobileBrake;
        float handbrake = mobileHandbrake;

        if (readKeyboardInput)
        {
            float keyboardSteering = Input.GetAxisRaw("Horizontal");
            float keyboardVertical = Input.GetAxisRaw("Vertical");

            if (Mathf.Abs(keyboardSteering) > 0.001f)
                steering = keyboardSteering;

            bool reverseKey = Input.GetKey(KeyCode.S) ||
                              Input.GetKey(KeyCode.DownArrow);

            if (keyboardVertical > 0.001f)
            {
                throttle = keyboardVertical;
                brake = 0f;
            }
            else if (reverseKey)
            {
                float signedSpeed = currentSeat.Vehicle.GetSignedSpeedKmh();

                if (signedSpeed > reverseBrakeThresholdKmh)
                {
                    throttle = 0f;
                    brake = 1f;
                }
                else
                {
                    throttle = -1f;
                    brake = 0f;
                }
            }

            if (Input.GetKey(KeyCode.Space))
                handbrake = 1f;
            else if (mobileHandbrake <= 0f)
                handbrake = 0f;
        }

        currentSeat.Vehicle.SetInputs(
            throttle,
            steering,
            brake,
            handbrake
        );

        currentSeat.SetSteeringVisual(steering);
    }

    private void ClearDriveInput()
    {
        mobileDriveInput = Vector2.zero;
        mobileBrake = 0f;
        mobileHandbrake = 0f;

        if (currentSeat != null && currentSeat.Vehicle != null)
            currentSeat.Vehicle.SetInputs(0f, 0f, 0f, false);
    }

    private void OnDisable()
    {
        if (IsDriving)
            ExitVehicle();
    }

    private void OnDrawGizmosSelected()
    {
        Gizmos.color = Color.cyan;
        Gizmos.DrawWireSphere(transform.position, vehicleSearchRadius);
    }
}
