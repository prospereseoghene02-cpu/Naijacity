using UnityEngine;
using UnityEngine.EventSystems;

public class NaijaCityTouchJoystick : MonoBehaviour,
    IPointerDownHandler,
    IDragHandler,
    IPointerUpHandler
{
    [SerializeField] private RectTransform joystickBackground;
    [SerializeField] private RectTransform joystickKnob;
    [SerializeField] private NaijaCityPlayerController playerController;
    [SerializeField] private NaijaCityVehicleInteraction vehicleInteraction;
    [SerializeField, Range(0.1f, 1f)] private float movementRange = 0.38f;

    private float radius;

    public void Initialize(
        RectTransform background,
        RectTransform knob,
        NaijaCityPlayerController player,
        NaijaCityVehicleInteraction interaction)
    {
        joystickBackground = background;
        joystickKnob = knob;
        playerController = player;
        vehicleInteraction = interaction;

        radius = joystickBackground != null
            ? joystickBackground.rect.width * movementRange
            : 0f;
    }

    public void OnPointerDown(PointerEventData eventData)
    {
        OnDrag(eventData);
    }

    public void OnDrag(PointerEventData eventData)
    {
        if (joystickBackground == null || joystickKnob == null)
            return;

        if (!RectTransformUtility.ScreenPointToLocalPointInRectangle(
            joystickBackground,
            eventData.position,
            eventData.pressEventCamera,
            out Vector2 localPoint))
            return;

        if (radius <= 0f)
            radius = joystickBackground.rect.width * movementRange;

        Vector2 normalized = Vector2.ClampMagnitude(localPoint / Mathf.Max(1f, radius), 1f);
        joystickKnob.anchoredPosition = normalized * radius;

        if (playerController != null)
            playerController.SetMoveInput(normalized);

        if (vehicleInteraction != null)
            vehicleInteraction.SetMobileDriveInput(normalized);
    }

    public void OnPointerUp(PointerEventData eventData)
    {
        ResetJoystick();
    }

    private void ResetJoystick()
    {
        if (joystickKnob != null)
            joystickKnob.anchoredPosition = Vector2.zero;

        if (playerController != null)
            playerController.SetMoveInput(Vector2.zero);

        if (vehicleInteraction != null)
            vehicleInteraction.SetMobileDriveInput(Vector2.zero);
    }

    private void OnDisable()
    {
        ResetJoystick();
    }
}
