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

        GameObject playerMarker = GameObject.CreatePrimitive(PrimitiveType.Capsule);
        playerMarker.name = "Naija City Player Prototype";
        playerMarker.transform.position = new Vector3(0f, 0f, -8f);
        playerMarker.transform.localScale = new Vector3(0.8f, 1f, 0.8f);

        Collider temporaryCapsuleCollider = playerMarker.GetComponent<Collider>();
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
