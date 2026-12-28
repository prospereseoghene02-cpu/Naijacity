using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

public static class BuildScript
{
    private const string BootstrapScenePath = "Assets/_NaijaCity/Scenes/Main.unity";

    public static void BuildIos()
    {
        string projectRoot = Directory.GetCurrentDirectory();
        string outputDir = Path.Combine(projectRoot, "ios_build");

        if (!Directory.Exists(outputDir))
            Directory.CreateDirectory(outputDir);

        string[] scenes = EditorBuildSettings.scenes
            .Where(scene => scene.enabled && File.Exists(scene.path))
            .Select(scene => scene.path)
            .ToArray();

        if (scenes.Length == 0)
        {
            Debug.LogWarning(
                "No enabled Unity scenes were found. Creating a temporary Naija City bootstrap scene for build verification."
            );

            EnsureBootstrapScene();

            scenes = new[] { BootstrapScenePath };

            EditorBuildSettings.scenes = new[]
            {
                new EditorBuildSettingsScene(BootstrapScenePath, true)
            };
        }

        BuildPlayerOptions options = new BuildPlayerOptions
        {
            scenes = scenes,
            locationPathName = outputDir,
            target = BuildTarget.iOS,
            options = BuildOptions.None
        };

        Debug.Log("Starting Naija City iOS export to: " + outputDir);

        BuildReport report = BuildPipeline.BuildPlayer(options);

        if (report.summary.result != BuildResult.Succeeded)
        {
            Debug.LogError("Unity iOS build failed: " + report.summary.result);
            EditorApplication.Exit(1);
            return;
        }

        Debug.Log(
            "Naija City iOS export completed. Size: " +
            report.summary.totalSize + " bytes."
        );
    }

    private static void EnsureBootstrapScene()
    {
        if (File.Exists(BootstrapScenePath))
            return;

        string sceneDirectory = Path.GetDirectoryName(BootstrapScenePath);
        Directory.CreateDirectory(sceneDirectory);
        AssetDatabase.Refresh();

        Scene scene = EditorSceneManager.NewScene(
            NewSceneSetup.DefaultGameObjects,
            NewSceneMode.Single
        );

        Material groundMaterial = CreateMaterial(
            "Bootstrap_Ground",
            new Color(0.20f, 0.25f, 0.18f)
        );

        Material roadMaterial = CreateMaterial(
            "Bootstrap_Road",
            new Color(0.12f, 0.13f, 0.14f)
        );

        Material buildingMaterial = CreateMaterial(
            "Bootstrap_Building",
            new Color(0.48f, 0.48f, 0.45f)
        );

        Material markingMaterial = CreateMaterial(
            "Bootstrap_RoadMarking",
            new Color(0.92f, 0.78f, 0.26f)
        );

        GameObject ground = GameObject.CreatePrimitive(PrimitiveType.Plane);
        ground.name = "Naija City Temporary Ground";
        ground.transform.position = Vector3.zero;
        ground.transform.localScale = new Vector3(30f, 1f, 30f);
        ground.GetComponent<Renderer>().sharedMaterial = groundMaterial;

        GameObject road = GameObject.CreatePrimitive(PrimitiveType.Cube);
        road.name = "Naija City Temporary Main Road";
        road.transform.position = new Vector3(0f, 0.08f, 0f);
        road.transform.localScale = new Vector3(13f, 0.12f, 220f);
        road.GetComponent<Renderer>().sharedMaterial = roadMaterial;

        for (int z = -100; z <= 100; z += 12)
        {
            GameObject marking = GameObject.CreatePrimitive(PrimitiveType.Cube);
            marking.name = "Temporary Road Centre Marking";
            marking.transform.position = new Vector3(0f, 0.16f, z);
            marking.transform.localScale = new Vector3(0.18f, 0.025f, 5f);
            marking.GetComponent<Renderer>().sharedMaterial = markingMaterial;
            Object.DestroyImmediate(marking.GetComponent<Collider>());
        }

        int[] heights = { 12, 19, 15, 24, 11, 17, 21, 14 };

        for (int i = 0; i < heights.Length; i++)
        {
            float z = -75f + i * 21f;
            CreateTemporaryBuilding(
                "Temporary Lagos Building Left " + (i + 1),
                new Vector3(-19f, heights[i] * 0.5f, z),
                new Vector3(10f, heights[i], 13f),
                buildingMaterial
            );

            CreateTemporaryBuilding(
                "Temporary Lagos Building Right " + (i + 1),
                new Vector3(19f, heights[heights.Length - 1 - i] * 0.5f, z + 8f),
                new Vector3(10f, heights[heights.Length - 1 - i], 13f),
                buildingMaterial
            );
        }

        GameObject playerMarker = new GameObject("Naija City Player Prototype");
        playerMarker.transform.position = new Vector3(0f, 0f, -8f);

        GameObject playerVisual = GameObject.CreatePrimitive(PrimitiveType.Capsule);
        playerVisual.name = "Temporary Player Body Visual";
        playerVisual.transform.SetParent(playerMarker.transform, false);
        playerVisual.transform.localPosition = new Vector3(0f, 1f, 0f);
        playerVisual.transform.localScale = new Vector3(0.8f, 1f, 0.8f);

        Collider temporaryCapsuleCollider = playerVisual.GetComponent<Collider>();
        if (temporaryCapsuleCollider != null)
            Object.DestroyImmediate(temporaryCapsuleCollider);

        CharacterController characterController =
            playerMarker.AddComponent<CharacterController>();
        characterController.height = 2f;
        characterController.radius = 0.38f;
        characterController.center = new Vector3(0f, 1f, 0f);
        characterController.stepOffset = 0.3f;
        characterController.slopeLimit = 45f;
        characterController.skinWidth = 0.08f;

        NaijaCityPlayerController playerController =
            playerMarker.AddComponent<NaijaCityPlayerController>();

        Camera camera = Camera.main;
        if (camera != null)
        {
            camera.transform.position = new Vector3(0f, 2.8f, -13f);
            camera.transform.rotation = Quaternion.Euler(12f, 0f, 0f);
            camera.fieldOfView = 60f;
            camera.farClipPlane = 500f;

            NaijaCityThirdPersonCamera thirdPersonCamera =
                camera.GetComponent<NaijaCityThirdPersonCamera>();

            if (thirdPersonCamera == null)
                thirdPersonCamera = camera.gameObject.AddComponent<NaijaCityThirdPersonCamera>();

            thirdPersonCamera.SetTarget(playerMarker.transform);
            playerController.SetCamera(camera.transform);
        }

        NaijaCityDriverIK driverIK =
            playerMarker.AddComponent<NaijaCityDriverIK>();

        NaijaCityVehicleInteraction vehicleInteraction =
            playerMarker.AddComponent<NaijaCityVehicleInteraction>();

        CreatePrototypeVehicle();

        NaijaCityFirstMission firstMission =
            playerMarker.AddComponent<NaijaCityFirstMission>();

        SerializedObject missionSerialized =
            new SerializedObject(firstMission);

        missionSerialized.FindProperty("vehicleInteraction")
            .objectReferenceValue = vehicleInteraction;

        missionSerialized.ApplyModifiedPropertiesWithoutUndo();
        EditorUtility.SetDirty(firstMission);

        CreatePrototypeMissionCheckpoint(firstMission);

        SerializedObject interactionSerialized =
            new SerializedObject(vehicleInteraction);

        interactionSerialized.FindProperty("playerController")
            .objectReferenceValue = playerController;
        interactionSerialized.FindProperty("characterController")
            .objectReferenceValue = characterController;
        interactionSerialized.FindProperty("driverIK")
            .objectReferenceValue = driverIK;
        interactionSerialized.FindProperty("placeholderVisualRoot")
            .objectReferenceValue = playerVisual.transform;

        if (camera != null)
        {
            interactionSerialized.FindProperty("playerCamera")
                .objectReferenceValue = camera;

            interactionSerialized.FindProperty("thirdPersonCamera")
                .objectReferenceValue = camera.GetComponent<NaijaCityThirdPersonCamera>();
        }

        interactionSerialized.ApplyModifiedPropertiesWithoutUndo();
        EditorUtility.SetDirty(vehicleInteraction);

        NaijaCityMobileHUD mobileHud =
            playerMarker.AddComponent<NaijaCityMobileHUD>();

        SerializedObject mobileHudSerialized =
            new SerializedObject(mobileHud);

        mobileHudSerialized.FindProperty("playerController")
            .objectReferenceValue = playerController;
        mobileHudSerialized.FindProperty("vehicleInteraction")
            .objectReferenceValue = vehicleInteraction;
        mobileHudSerialized.FindProperty("firstMission")
            .objectReferenceValue = firstMission;

        if (camera != null)
        {
            mobileHudSerialized.FindProperty("thirdPersonCamera")
                .objectReferenceValue = camera.GetComponent<NaijaCityThirdPersonCamera>();
        }

        mobileHudSerialized.ApplyModifiedPropertiesWithoutUndo();
        EditorUtility.SetDirty(mobileHud);

        Light sun = FindObjectOfType<Light>();
        if (sun != null)
        {
            sun.transform.rotation = Quaternion.Euler(48f, -30f, 0f);
            sun.intensity = 1.15f;
        }

        EditorSceneManager.SaveScene(scene, BootstrapScenePath);
        AssetDatabase.Refresh();

        Debug.LogWarning(
            "A temporary blockout scene was generated for build verification. " +
            "It is not the finished Lagos world and must later be replaced with the designed game scene."
        );
    }

    private static void CreatePrototypeVehicle()
    {
        const string profileDirectory = "Assets/_NaijaCity/VehicleProfiles";
        const string profilePath = profileDirectory + "/GidiCruiser_Prototype.asset";

        Directory.CreateDirectory(profileDirectory);
        AssetDatabase.Refresh();

        VehicleClassProfile profile =
            AssetDatabase.LoadAssetAtPath<VehicleClassProfile>(profilePath);

        if (profile == null)
        {
            profile = ScriptableObject.CreateInstance<VehicleClassProfile>();
            profile.ApplyModelPreset(VehicleModel.GidiCruiser);
            AssetDatabase.CreateAsset(profile, profilePath);
        }
        else
        {
            profile.ApplyModelPreset(VehicleModel.GidiCruiser);
            EditorUtility.SetDirty(profile);
        }

        Material bodyMaterial = CreateMaterial(
            "Prototype_GidiCruiser_Body",
            new Color(0.035f, 0.045f, 0.055f)
        );

        Material glassMaterial = CreateMaterial(
            "Prototype_GidiCruiser_Glass",
            new Color(0.12f, 0.20f, 0.25f)
        );

        Material trimMaterial = CreateMaterial(
            "Prototype_GidiCruiser_Trim",
            new Color(0.035f, 0.035f, 0.04f)
        );

        Material tyreMaterial = CreateMaterial(
            "Prototype_GidiCruiser_Tyres",
            new Color(0.025f, 0.025f, 0.025f)
        );

        GameObject vehicleRoot = new GameObject("Gidi Cruiser - Drivable Prototype");
        vehicleRoot.transform.position = new Vector3(0f, 1.17f, 17f);

        Rigidbody rigidbody = vehicleRoot.AddComponent<Rigidbody>();
        rigidbody.mass = profile.mass;
        rigidbody.interpolation = RigidbodyInterpolation.Interpolate;
        rigidbody.collisionDetectionMode = CollisionDetectionMode.ContinuousDynamic;
        rigidbody.linearDamping = 0.04f;
        rigidbody.angularDamping = 0.8f;

        BoxCollider chassisCollider = vehicleRoot.AddComponent<BoxCollider>();
        chassisCollider.center = new Vector3(0f, -0.15f, 0f);
        chassisCollider.size = new Vector3(1.9f, 1.05f, 3.95f);

        CreateVehicleVisual(
            "Main Chassis",
            PrimitiveType.Cube,
            vehicleRoot.transform,
            new Vector3(0f, -0.15f, 0f),
            new Vector3(1.86f, 0.98f, 3.9f),
            bodyMaterial
        );

        CreateVehicleVisual(
            "Front Bonnet",
            PrimitiveType.Cube,
            vehicleRoot.transform,
            new Vector3(0f, 0.22f, 1.18f),
            new Vector3(1.78f, 0.30f, 1.35f),
            bodyMaterial
        );

        CreateVehicleVisual(
            "Cabin Glass Blockout",
            PrimitiveType.Cube,
            vehicleRoot.transform,
            new Vector3(0f, 0.54f, -0.05f),
            new Vector3(1.48f, 0.72f, 1.95f),
            glassMaterial
        );

        CreateVehicleVisual(
            "Front Bumper",
            PrimitiveType.Cube,
            vehicleRoot.transform,
            new Vector3(0f, -0.32f, 2.0f),
            new Vector3(1.92f, 0.22f, 0.20f),
            trimMaterial
        );

        CreateVehicleVisual(
            "Rear Bumper",
            PrimitiveType.Cube,
            vehicleRoot.transform,
            new Vector3(0f, -0.32f, -2.0f),
            new Vector3(1.92f, 0.22f, 0.20f),
            trimMaterial
        );

        VehicleController vehicleController =
            vehicleRoot.AddComponent<VehicleController>();

        SerializedObject vehicleSerialized =
            new SerializedObject(vehicleController);

        vehicleSerialized.FindProperty("profile")
            .objectReferenceValue = profile;

        SerializedProperty wheelsProperty =
            vehicleSerialized.FindProperty("wheels");

        wheelsProperty.arraySize = 4;

        float[] wheelX = { -0.86f, 0.86f, -0.86f, 0.86f };
        float[] wheelZ = { 1.28f, 1.28f, -1.28f, -1.28f };

        for (int i = 0; i < 4; i++)
        {
            bool isFront = i < 2;
            bool isLeft = i == 0 || i == 2;

            Transform suspensionPoint = new GameObject(
                isFront
                    ? (isLeft ? "Front Left Suspension" : "Front Right Suspension")
                    : (isLeft ? "Rear Left Suspension" : "Rear Right Suspension")
            ).transform;

            suspensionPoint.SetParent(vehicleRoot.transform, false);
            suspensionPoint.localPosition =
                new Vector3(wheelX[i], -0.27f, wheelZ[i]);

            GameObject wheelObject = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            wheelObject.name = isFront
                ? (isLeft ? "Front Left Tyre" : "Front Right Tyre")
                : (isLeft ? "Rear Left Tyre" : "Rear Right Tyre");

            wheelObject.transform.SetParent(vehicleRoot.transform, false);
            wheelObject.transform.localPosition =
                new Vector3(wheelX[i], -0.75f, wheelZ[i]);
            wheelObject.transform.localRotation = Quaternion.Euler(0f, 0f, 90f);
            wheelObject.transform.localScale = new Vector3(0.78f, 0.25f, 0.78f);

            Collider wheelCollider = wheelObject.GetComponent<Collider>();
            if (wheelCollider != null)
                Object.DestroyImmediate(wheelCollider);

            wheelObject.GetComponent<Renderer>().sharedMaterial = tyreMaterial;

            SerializedProperty wheelProperty =
                wheelsProperty.GetArrayElementAtIndex(i);

            wheelProperty.FindPropertyRelative("suspensionPoint")
                .objectReferenceValue = suspensionPoint;

            wheelProperty.FindPropertyRelative("wheelVisual")
                .objectReferenceValue = wheelObject.transform;

            wheelProperty.FindPropertyRelative("isFront").boolValue = isFront;
            wheelProperty.FindPropertyRelative("isLeft").boolValue = isLeft;
        }

        vehicleSerialized.ApplyModifiedPropertiesWithoutUndo();
        EditorUtility.SetDirty(vehicleController);

        Transform driverSeatAnchor = CreateAnchor(
            "Driver Seat Anchor",
            vehicleRoot.transform,
            new Vector3(-0.48f, -0.65f, 0.20f)
        );

        Transform exitPoint = CreateAnchor(
            "Driver Exit Point",
            vehicleRoot.transform,
            new Vector3(-1.9f, -0.95f, 0.15f)
        );

        Transform interiorCameraAnchor = CreateAnchor(
            "Interior Camera Anchor",
            vehicleRoot.transform,
            new Vector3(-0.46f, 0.66f, 0.78f)
        );

        Transform steeringWheel = CreateAnchor(
            "Steering Wheel Pivot",
            vehicleRoot.transform,
            new Vector3(-0.46f, 0.49f, 0.83f)
        );

        GameObject steeringWheelDisc =
            GameObject.CreatePrimitive(PrimitiveType.Cylinder);
        steeringWheelDisc.name = "Prototype Steering Wheel";
        steeringWheelDisc.transform.SetParent(steeringWheel, false);
        steeringWheelDisc.transform.localPosition = Vector3.zero;
        steeringWheelDisc.transform.localRotation = Quaternion.Euler(90f, 0f, 0f);
        steeringWheelDisc.transform.localScale = new Vector3(0.28f, 0.025f, 0.28f);

        Collider steeringCollider = steeringWheelDisc.GetComponent<Collider>();
        if (steeringCollider != null)
            Object.DestroyImmediate(steeringCollider);

        steeringWheelDisc.GetComponent<Renderer>().sharedMaterial = trimMaterial;

        Transform leftHandTarget = CreateAnchor(
            "Left Hand IK Target",
            steeringWheel,
            new Vector3(-0.20f, 0.16f, 0f)
        );

        Transform rightHandTarget = CreateAnchor(
            "Right Hand IK Target",
            steeringWheel,
            new Vector3(0.20f, 0.16f, 0f)
        );

        VehicleSeat seat = vehicleRoot.AddComponent<VehicleSeat>();
        SerializedObject seatSerialized = new SerializedObject(seat);

        seatSerialized.FindProperty("driverSeatAnchor")
            .objectReferenceValue = driverSeatAnchor;
        seatSerialized.FindProperty("exitPoint")
            .objectReferenceValue = exitPoint;
        seatSerialized.FindProperty("interiorCameraAnchor")
            .objectReferenceValue = interiorCameraAnchor;
        seatSerialized.FindProperty("steeringWheel")
            .objectReferenceValue = steeringWheel;
        seatSerialized.FindProperty("leftHandTarget")
            .objectReferenceValue = leftHandTarget;
        seatSerialized.FindProperty("rightHandTarget")
            .objectReferenceValue = rightHandTarget;

        seatSerialized.ApplyModifiedPropertiesWithoutUndo();
        EditorUtility.SetDirty(seat);
    }

    private static Transform CreateAnchor(
        string anchorName,
        Transform parent,
        Vector3 localPosition
    )
    {
        GameObject anchorObject = new GameObject(anchorName);
        Transform anchor = anchorObject.transform;
        anchor.SetParent(parent, false);
        anchor.localPosition = localPosition;
        anchor.localRotation = Quaternion.identity;
        return anchor;
    }

    private static GameObject CreateVehicleVisual(
        string objectName,
        PrimitiveType primitiveType,
        Transform parent,
        Vector3 localPosition,
        Vector3 localScale,
        Material material
    )
    {
        GameObject visual = GameObject.CreatePrimitive(primitiveType);
        visual.name = objectName;
        visual.transform.SetParent(parent, false);
        visual.transform.localPosition = localPosition;
        visual.transform.localScale = localScale;

        Collider visualCollider = visual.GetComponent<Collider>();
        if (visualCollider != null)
            Object.DestroyImmediate(visualCollider);

        Renderer renderer = visual.GetComponent<Renderer>();
        if (renderer != null)
            renderer.sharedMaterial = material;

        return visual;
    }

    private static void CreatePrototypeMissionCheckpoint(
        NaijaCityFirstMission mission)
    {
        Material checkpointMaterial = CreateMaterial(
            "Prototype_Marina_Checkpoint",
            new Color(0.08f, 0.55f, 0.95f)
        );

        GameObject checkpointRoot =
            new GameObject("Mission Checkpoint - Marina Route");

        checkpointRoot.transform.position = new Vector3(0f, 0f, 88f);

        BoxCollider trigger = checkpointRoot.AddComponent<BoxCollider>();
        trigger.isTrigger = true;
        trigger.center = new Vector3(0f, 2.25f, 0f);
        trigger.size = new Vector3(14f, 4.5f, 3.5f);

        NaijaCityMissionCheckpoint checkpoint =
            checkpointRoot.AddComponent<NaijaCityMissionCheckpoint>();

        checkpoint.SetMission(mission);

        CreateVehicleVisual(
            "Checkpoint Left Pillar",
            PrimitiveType.Cube,
            checkpointRoot.transform,
            new Vector3(-6.65f, 2.25f, 0f),
            new Vector3(0.35f, 4.5f, 0.45f),
            checkpointMaterial
        );

        CreateVehicleVisual(
            "Checkpoint Right Pillar",
            PrimitiveType.Cube,
            checkpointRoot.transform,
            new Vector3(6.65f, 2.25f, 0f),
            new Vector3(0.35f, 4.5f, 0.45f),
            checkpointMaterial
        );

        CreateVehicleVisual(
            "Checkpoint Top Beam",
            PrimitiveType.Cube,
            checkpointRoot.transform,
            new Vector3(0f, 4.35f, 0f),
            new Vector3(13.65f, 0.30f, 0.45f),
            checkpointMaterial
        );
    }

    private static void CreateTemporaryBuilding(
        string objectName,
        Vector3 position,
        Vector3 scale,
        Material material
    )
    {
        GameObject building = GameObject.CreatePrimitive(PrimitiveType.Cube);
        building.name = objectName;
        building.transform.position = position;
        building.transform.localScale = scale;
        building.GetComponent<Renderer>().sharedMaterial = material;
    }

    private static Material CreateMaterial(string materialName, Color color)
    {
        const string materialDirectory = "Assets/_NaijaCity/Materials";
        string materialPath = materialDirectory + "/" + materialName + ".mat";

        Directory.CreateDirectory(materialDirectory);
        AssetDatabase.Refresh();

        Material material = AssetDatabase.LoadAssetAtPath<Material>(materialPath);

        if (material == null)
        {
            Shader shader = Shader.Find("Standard");

            if (shader == null)
                shader = Shader.Find("Universal Render Pipeline/Lit");

            if (shader == null)
                throw new System.InvalidOperationException(
                    "No supported shader was found for the temporary build materials."
                );

            material = new Material(shader);
            material.name = materialName;
            AssetDatabase.CreateAsset(material, materialPath);
        }

        material.color = color;
        EditorUtility.SetDirty(material);
        return material;
    }
}
