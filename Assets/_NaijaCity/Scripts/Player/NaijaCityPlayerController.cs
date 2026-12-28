using UnityEngine;

[RequireComponent(typeof(CharacterController))]
public class NaijaCityPlayerController : MonoBehaviour
{
    [Header("Movement")]
    [SerializeField, Min(0f)] private float walkSpeed = 4.2f;
    [SerializeField, Min(0f)] private float sprintSpeed = 6.5f;
    [SerializeField, Min(0f)] private float jumpHeight = 1.15f;
    [SerializeField] private float gravity = -22f;
    [SerializeField, Min(0f)] private float rotationSharpness = 12f;

    [Header("References")]
    [SerializeField] private Transform cameraTransform;
    [SerializeField] private bool readKeyboardInput = true;

    private CharacterController characterController;
    private Vector2 externalMoveInput;
    private bool externalSprint;
    private bool jumpRequested;
    private float verticalVelocity;

    public Vector2 MoveInput => externalMoveInput;
    public bool IsMoving { get; private set; }
    public bool IsSprinting { get; private set; }

    private void Awake()
    {
        characterController = GetComponent<CharacterController>();

        if (cameraTransform == null && Camera.main != null)
            cameraTransform = Camera.main.transform;
    }

    public void SetCamera(Transform cameraReference)
    {
        cameraTransform = cameraReference;
    }

    // Call this continuously from a mobile virtual joystick.
    public void SetMoveInput(Vector2 input)
    {
        externalMoveInput = Vector2.ClampMagnitude(input, 1f);
    }

    // Call this from a mobile sprint button's press and release events.
    public void SetSprint(bool sprinting)
    {
        externalSprint = sprinting;
    }

    // Call this from a mobile jump button.
    public void RequestJump()
    {
        jumpRequested = true;
    }

    public void ClearMobileInput()
    {
        externalMoveInput = Vector2.zero;
        externalSprint = false;
        jumpRequested = false;
    }

    private void Update()
    {
        Vector2 moveInput = externalMoveInput;
        bool sprinting = externalSprint;

        if (readKeyboardInput)
        {
            Vector2 keyboardInput = new Vector2(
                Input.GetAxisRaw("Horizontal"),
                Input.GetAxisRaw("Vertical")
            );

            if (keyboardInput.sqrMagnitude > 0.001f)
                moveInput = Vector2.ClampMagnitude(keyboardInput, 1f);

            sprinting |= Input.GetKey(KeyCode.LeftShift) ||
                         Input.GetKey(KeyCode.RightShift);

            if (Input.GetButtonDown("Jump"))
                jumpRequested = true;
        }

        Vector3 moveDirection = BuildCameraRelativeDirection(moveInput);

        IsMoving = moveDirection.sqrMagnitude > 0.001f;
        IsSprinting = IsMoving && sprinting;

        if (IsMoving)
        {
            Quaternion targetRotation = Quaternion.LookRotation(
                moveDirection,
                Vector3.up
            );

            transform.rotation = Quaternion.Slerp(
                transform.rotation,
                targetRotation,
                rotationSharpness * Time.deltaTime
            );
        }

        if (characterController.isGrounded && verticalVelocity < 0f)
            verticalVelocity = -2f;

        if (jumpRequested && characterController.isGrounded)
        {
            verticalVelocity = Mathf.Sqrt(
                jumpHeight * -2f * gravity
            );
        }

        jumpRequested = false;
        verticalVelocity += gravity * Time.deltaTime;

        float speed = IsSprinting ? sprintSpeed : walkSpeed;

        Vector3 velocity =
            moveDirection * speed +
            Vector3.up * verticalVelocity;

        characterController.Move(velocity * Time.deltaTime);
    }

    private Vector3 BuildCameraRelativeDirection(Vector2 input)
    {
        Vector3 forward = cameraTransform != null
            ? cameraTransform.forward
            : transform.forward;

        Vector3 right = cameraTransform != null
            ? cameraTransform.right
            : transform.right;

        forward.y = 0f;
        right.y = 0f;

        forward.Normalize();
        right.Normalize();

        Vector3 direction =
            forward * input.y +
            right * input.x;

        return Vector3.ClampMagnitude(direction, 1f);
    }

    private void OnDisable()
    {
        ClearMobileInput();
        verticalVelocity = 0f;
    }
}
