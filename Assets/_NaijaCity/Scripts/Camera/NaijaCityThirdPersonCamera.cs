using UnityEngine;

[RequireComponent(typeof(Camera))]
public class NaijaCityThirdPersonCamera : MonoBehaviour
{
    [Header("Target")]
    [SerializeField] private Transform target;
    [SerializeField] private Vector3 targetOffset = new Vector3(0f, 1.45f, 0f);

    [Header("Orbit")]
    [SerializeField, Min(0.1f)] private float distance = 4.8f;
    [SerializeField] private float startingPitch = 12f;
    [SerializeField] private float minimumPitch = -25f;
    [SerializeField] private float maximumPitch = 65f;
    [SerializeField, Min(0.01f)] private float touchSensitivity = 0.12f;
    [SerializeField] private bool readMouseInput = true;

    [Header("Follow")]
    [SerializeField, Min(0.01f)] private float positionSmoothTime = 0.08f;
    [SerializeField, Min(0.01f)] private float rotationSmoothSpeed = 14f;

    [Header("Collision")]
    [SerializeField, Min(0.01f)] private float collisionRadius = 0.22f;
    [SerializeField, Min(0f)] private float collisionPadding = 0.12f;
    [SerializeField] private LayerMask collisionLayers = ~0;

    private Camera controlledCamera;
    private Vector2 pendingLookDelta;
    private float yaw;
    private float pitch;
    private Vector3 positionVelocity;

    public Transform Target => target;

    private void Awake()
    {
        controlledCamera = GetComponent<Camera>();

        if (target != null)
            yaw = target.eulerAngles.y;

        pitch = startingPitch;
    }

    public void SetTarget(Transform newTarget)
    {
        target = newTarget;

        if (target != null)
            yaw = target.eulerAngles.y;
    }

    // Pass per-frame drag deltas from a mobile look area.
    public void AddLookDelta(Vector2 delta)
    {
        pendingLookDelta += delta;
    }

    private void Update()
    {
        if (readMouseInput && Input.GetMouseButton(1))
        {
            pendingLookDelta += new Vector2(
                Input.GetAxisRaw("Mouse X") * 10f,
                Input.GetAxisRaw("Mouse Y") * 10f
            );
        }
    }

    private void LateUpdate()
    {
        if (target == null || controlledCamera == null)
            return;

        yaw += pendingLookDelta.x * touchSensitivity;
        pitch -= pendingLookDelta.y * touchSensitivity;
        pitch = Mathf.Clamp(pitch, minimumPitch, maximumPitch);
        pendingLookDelta = Vector2.zero;

        Quaternion orbitRotation = Quaternion.Euler(pitch, yaw, 0f);
        Vector3 focusPoint = target.position + targetOffset;
        Vector3 desiredDirection = orbitRotation * Vector3.back;
        Vector3 desiredPosition = focusPoint + desiredDirection * distance;

        Vector3 castDirection = desiredPosition - focusPoint;
        float castDistance = castDirection.magnitude;

        if (castDistance > 0.001f &&
            Physics.SphereCast(
                focusPoint,
                collisionRadius,
                castDirection.normalized,
                out RaycastHit hit,
                castDistance,
                collisionLayers,
                QueryTriggerInteraction.Ignore
            ))
        {
            if (hit.transform != target && !hit.transform.IsChildOf(target))
            {
                desiredPosition = hit.point +
                    hit.normal * collisionPadding;
            }
        }

        transform.position = Vector3.SmoothDamp(
            transform.position,
            desiredPosition,
            ref positionVelocity,
            positionSmoothTime
        );

        Quaternion desiredRotation = Quaternion.LookRotation(
            focusPoint - transform.position,
            Vector3.up
        );

        transform.rotation = Quaternion.Slerp(
            transform.rotation,
            desiredRotation,
            rotationSmoothSpeed * Time.deltaTime
        );
    }
}
