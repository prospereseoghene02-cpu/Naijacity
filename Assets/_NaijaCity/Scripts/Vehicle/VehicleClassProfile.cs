
using UnityEngine;

[RequireComponent(typeof(VehicleController))]
public class VehicleTestInput : MonoBehaviour
{
    [Header("Vehicle")]
    private VehicleController vehicle;

    [Header("Input Settings")]
    [SerializeField] private float inputSmoothing = 5f;
    [SerializeField] private float brakeSpeedThreshold = 2f;

    private float currentThrottle;
    private float currentSteering;

    private void Awake()
    {
        vehicle = GetComponent<VehicleController>();
    }

    private void Update()
    {
        HandleKeyboardInput();
    }

    private void HandleKeyboardInput()
    {
        float vertical = Input.GetAxisRaw("Vertical");
        float horizontal = Input.GetAxisRaw("Horizontal");

        float speed = vehicle.GetSpeedKmh();

        bool reverseKey = Input.GetKey(KeyCode.S) ||
                          Input.GetKey(KeyCode.DownArrow);

        bool handbrake = Input.GetKey(KeyCode.Space);

        float throttle = 0f;
        float brake = 0f;

        if (vertical > 0f)
        {
            throttle = vertical;
        }
        else if (reverseKey)
        {
            if (speed > brakeSpeedThreshold)
            {
                brake = 1f;
            }
            else
            {
                throttle = -1f;
            }
        }

        currentThrottle = Mathf.MoveTowards(
            currentThrottle,
            throttle,
            inputSmoothing * Time.deltaTime
        );

        currentSteering = Mathf.MoveTowards(
            currentSteering,
            horizontal,
            inputSmoothing * Time.deltaTime
        );

        vehicle.SetInputs(
            currentThrottle,
            currentSteering,
            brake,
            handbrake
        );
    }

    private void OnDisable()
    {
        if (vehicle != null)
        {
            vehicle.SetInputs(0f, 0f, 0f, false);
        }
    }
}
