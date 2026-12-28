using UnityEngine;
using UnityEngine.Events;
using UnityEngine.EventSystems;
using UnityEngine.UI;

[DisallowMultipleComponent]
public class NaijaCityMobileHUD : MonoBehaviour
{
    [Header("References")]
    [SerializeField] private NaijaCityPlayerController playerController;
    [SerializeField] private NaijaCityVehicleInteraction vehicleInteraction;
    [SerializeField] private NaijaCityThirdPersonCamera thirdPersonCamera;
    [SerializeField] private NaijaCityFirstMission firstMission;

    [Header("Layout")]
    [SerializeField] private Vector2 referenceResolution = new Vector2(1920f, 1080f);
    [SerializeField] private bool createEventSystemIfMissing = true;

    private Canvas canvas;
    private Text missionTitleLabel;
    private Text objectiveLabel;
    private Text cashLabel;

    private void Awake()
    {
        if (playerController == null)
            playerController = GetComponent<NaijaCityPlayerController>();

        if (vehicleInteraction == null)
            vehicleInteraction = GetComponent<NaijaCityVehicleInteraction>();

        if (thirdPersonCamera == null && Camera.main != null)
            thirdPersonCamera = Camera.main.GetComponent<NaijaCityThirdPersonCamera>();
    }

    private void Start()
    {
        BuildHud();
    }

    private void Update()
    {
        if (firstMission == null)
            return;

        if (missionTitleLabel != null)
            missionTitleLabel.text = firstMission.MissionName.ToUpperInvariant();

        if (objectiveLabel != null)
            objectiveLabel.text = "OBJECTIVE  " + firstMission.Objective;

        if (cashLabel != null)
            cashLabel.text = "₦" + firstMission.CurrentCash.ToString("N0");
    }

    public void BuildHud()
    {
        if (canvas != null)
            return;

        EnsureEventSystem();

        GameObject canvasObject = new GameObject(
            "Naija City Mobile HUD",
            typeof(RectTransform),
            typeof(Canvas),
            typeof(CanvasScaler),
            typeof(GraphicRaycaster)
        );

        canvas = canvasObject.GetComponent<Canvas>();
        canvas.renderMode = RenderMode.ScreenSpaceOverlay;
        canvas.sortingOrder = 100;

        CanvasScaler scaler = canvasObject.GetComponent<CanvasScaler>();
        scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
        scaler.referenceResolution = referenceResolution;
        scaler.matchWidthOrHeight = 0.5f;

        CreateStatusDisplays();
        CreateLookPad();
        CreateJoystick();

        CreateButton(
            "ENTER / EXIT",
            new Vector2(1f, 0f),
            new Vector2(-118f, 112f),
            new Vector2(164f, 82f),
            () => vehicleInteraction?.RequestInteraction()
        );

        CreateButton(
            "JUMP",
            new Vector2(1f, 0f),
            new Vector2(-118f, 218f),
            new Vector2(116f, 76f),
            () => playerController?.RequestJump()
        );

        CreateHoldButton(
            "SPRINT",
            new Vector2(1f, 0f),
            new Vector2(-270f, 112f),
            new Vector2(116f, 76f),
            () => playerController?.SetSprint(true),
            () => playerController?.SetSprint(false)
        );

        CreateButton(
            "CAMERA",
            new Vector2(1f, 0f),
            new Vector2(-118f, 318f),
            new Vector2(116f, 68f),
            () => vehicleInteraction?.ToggleCameraView()
        );

        CreateHoldButton(
            "BRAKE",
            new Vector2(1f, 0f),
            new Vector2(-270f, 218f),
            new Vector2(116f, 76f),
            () => vehicleInteraction?.SetMobileBrake(1f),
            () => vehicleInteraction?.SetMobileBrake(0f)
        );

        CreateHoldButton(
            "HANDBRAKE",
            new Vector2(1f, 0f),
            new Vector2(-270f, 318f),
            new Vector2(130f, 68f),
            () => vehicleInteraction?.SetMobileHandbrake(1f),
            () => vehicleInteraction?.SetMobileHandbrake(0f)
        );
    }

    private void EnsureEventSystem()
    {
        if (!createEventSystemIfMissing || FindObjectOfType<EventSystem>() != null)
            return;

        GameObject eventSystem = new GameObject(
            "Naija City EventSystem",
            typeof(EventSystem),
            typeof(StandaloneInputModule)
        );

        DontDestroyOnLoad(eventSystem);
    }

    private void CreateStatusDisplays()
    {
        missionTitleLabel = CreateStatusText(
            "Naija City • Lagos Island",
            new Vector2(0f, 1f),
            new Vector2(54f, -42f),
            new Vector2(700f, 42f),
            25,
            TextAnchor.MiddleLeft
        );

        objectiveLabel = CreateStatusText(
            "OBJECTIVE  Enter the Gidi Cruiser.",
            new Vector2(0f, 1f),
            new Vector2(54f, -88f),
            new Vector2(860f, 42f),
            21,
            TextAnchor.MiddleLeft
        );

        cashLabel = CreateStatusText(
            "₦150,000",
            new Vector2(1f, 1f),
            new Vector2(-52f, -42f),
            new Vector2(280f, 48f),
            26,
            TextAnchor.MiddleRight
        );
    }

    private Text CreateStatusText(
        string initialText,
        Vector2 anchor,
        Vector2 position,
        Vector2 size,
        int fontSize,
        TextAnchor alignment)
    {
        GameObject labelObject = CreateUiObject(
            "HUD " + initialText,
            canvas.transform
        );

        RectTransform rect = labelObject.GetComponent<RectTransform>();
        rect.anchorMin = anchor;
        rect.anchorMax = anchor;
        rect.pivot = new Vector2(anchor.x, anchor.y);
        rect.sizeDelta = size;
        rect.anchoredPosition = position;

        Text text = labelObject.AddComponent<Text>();
        text.font = Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");
        text.text = initialText;
        text.fontSize = fontSize;
        text.fontStyle = FontStyle.Bold;
        text.alignment = alignment;
        text.color = Color.white;
        text.raycastTarget = false;

        return text;
    }

    private void CreateLookPad()
    {
        GameObject lookPad = CreateUiObject(
            "Right Side Camera Look Area",
            canvas.transform
        );

        RectTransform rect = lookPad.GetComponent<RectTransform>();
        rect.anchorMin = new Vector2(0.43f, 0.20f);
        rect.anchorMax = new Vector2(1f, 1f);
        rect.offsetMin = Vector2.zero;
        rect.offsetMax = Vector2.zero;

        Image image = lookPad.AddComponent<Image>();
        image.color = new Color(0f, 0f, 0f, 0.001f);
        image.raycastTarget = true;

        NaijaCityTouchLookPad lookController =
            lookPad.AddComponent<NaijaCityTouchLookPad>();

        lookController.Initialize(thirdPersonCamera, vehicleInteraction);
    }

    private void CreateJoystick()
    {
        GameObject background = CreateUiObject(
            "Movement and Driving Joystick",
            canvas.transform
        );

        RectTransform backgroundRect = background.GetComponent<RectTransform>();
        backgroundRect.anchorMin = Vector2.zero;
        backgroundRect.anchorMax = Vector2.zero;
        backgroundRect.pivot = Vector2.zero;
        backgroundRect.sizeDelta = new Vector2(220f, 220f);
        backgroundRect.anchoredPosition = new Vector2(62f, 62f);

        Image backgroundImage = background.AddComponent<Image>();
        backgroundImage.color = new Color(0.04f, 0.07f, 0.10f, 0.62f);

        GameObject knob = CreateUiObject("Joystick Knob", background.transform);
        RectTransform knobRect = knob.GetComponent<RectTransform>();
        knobRect.anchorMin = new Vector2(0.5f, 0.5f);
        knobRect.anchorMax = new Vector2(0.5f, 0.5f);
        knobRect.pivot = new Vector2(0.5f, 0.5f);
        knobRect.sizeDelta = new Vector2(88f, 88f);
        knobRect.anchoredPosition = Vector2.zero;

        Image knobImage = knob.AddComponent<Image>();
        knobImage.color = new Color(0.18f, 0.62f, 0.95f, 0.90f);

        NaijaCityTouchJoystick joystick =
            background.AddComponent<NaijaCityTouchJoystick>();

        joystick.Initialize(
            backgroundRect,
            knobRect,
            playerController,
            vehicleInteraction
        );
    }

    private void CreateButton(
        string label,
        Vector2 anchor,
        Vector2 anchoredPosition,
        Vector2 size,
        UnityAction action)
    {
        GameObject buttonObject = CreateButtonObject(
            label,
            anchor,
            anchoredPosition,
            size
        );

        Button button = buttonObject.GetComponent<Button>();
        button.onClick.AddListener(action);
    }

    private void CreateHoldButton(
        string label,
        Vector2 anchor,
        Vector2 anchoredPosition,
        Vector2 size,
        UnityAction onPress,
        UnityAction onRelease)
    {
        GameObject buttonObject = CreateButtonObject(
            label,
            anchor,
            anchoredPosition,
            size
        );

        EventTrigger trigger = buttonObject.AddComponent<EventTrigger>();

        AddTrigger(
            trigger,
            EventTriggerType.PointerDown,
            () => onPress.Invoke()
        );

        AddTrigger(
            trigger,
            EventTriggerType.PointerUp,
            () => onRelease.Invoke()
        );

        AddTrigger(
            trigger,
            EventTriggerType.PointerExit,
            () => onRelease.Invoke()
        );
    }

    private GameObject CreateButtonObject(
        string label,
        Vector2 anchor,
        Vector2 anchoredPosition,
        Vector2 size)
    {
        GameObject buttonObject = CreateUiObject(label, canvas.transform);

        RectTransform rect = buttonObject.GetComponent<RectTransform>();
        rect.anchorMin = anchor;
        rect.anchorMax = anchor;
        rect.pivot = new Vector2(1f, 0f);
        rect.sizeDelta = size;
        rect.anchoredPosition = anchoredPosition;

        Image image = buttonObject.AddComponent<Image>();
        image.color = new Color(0.035f, 0.09f, 0.15f, 0.86f);

        Button button = buttonObject.AddComponent<Button>();
        button.targetGraphic = image;
        button.transition = Selectable.Transition.ColorTint;

        GameObject labelObject = CreateUiObject("Label", buttonObject.transform);
        RectTransform labelRect = labelObject.GetComponent<RectTransform>();
        labelRect.anchorMin = Vector2.zero;
        labelRect.anchorMax = Vector2.one;
        labelRect.offsetMin = new Vector2(5f, 3f);
        labelRect.offsetMax = new Vector2(-5f, -3f);

        Text text = labelObject.AddComponent<Text>();
        text.font = Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");
        text.text = label;
        text.fontSize = 20;
        text.fontStyle = FontStyle.Bold;
        text.alignment = TextAnchor.MiddleCenter;
        text.color = Color.white;
        text.raycastTarget = false;

        return buttonObject;
    }

    private GameObject CreateUiObject(string objectName, Transform parent)
    {
        GameObject element = new GameObject(objectName, typeof(RectTransform));
        element.transform.SetParent(parent, false);
        return element;
    }

    private void AddTrigger(
        EventTrigger trigger,
        EventTriggerType eventType,
        UnityAction callback)
    {
        EventTrigger.Entry entry = new EventTrigger.Entry();
        entry.eventID = eventType;
        entry.callback.AddListener(_ => callback.Invoke());
        trigger.triggers.Add(entry);
    }

    private void OnDestroy()
    {
        if (playerController != null)
            playerController.SetSprint(false);

        if (vehicleInteraction != null)
        {
            vehicleInteraction.SetMobileBrake(0f);
            vehicleInteraction.SetMobileHandbrake(0f);
            vehicleInteraction.SetMobileDriveInput(Vector2.zero);
        }
    }
}
