using UnityEngine;
using UnityEngine.EventSystems;

public class NaijaCityTouchLookPad : MonoBehaviour,
    IPointerDownHandler,
    IDragHandler
{
    [SerializeField] private NaijaCityThirdPersonCamera thirdPersonCamera;
    [SerializeField] private NaijaCityVehicleInteraction vehicleInteraction;

    public void Initialize(
        NaijaCityThirdPersonCamera cameraController,
        NaijaCityVehicleInteraction interaction)
    {
        thirdPersonCamera = cameraController;
        vehicleInteraction = interaction;
    }

    public void OnPointerDown(PointerEventData eventData)
    {
        // Start the look gesture without applying an initial camera jump.
    }

    public void OnDrag(PointerEventData eventData)
    {
        Vector2 delta = eventData.delta;

        if (vehicleInteraction != null &&
            vehicleInteraction.IsDriving &&
            vehicleInteraction.IsInteriorCameraActive)
        {
            vehicleInteraction.AddInteriorLookDelta(delta);
            return;
        }

        if (thirdPersonCamera != null && thirdPersonCamera.enabled)
            thirdPersonCamera.AddLookDelta(delta);
    }
}
