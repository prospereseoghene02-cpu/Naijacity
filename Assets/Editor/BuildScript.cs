using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEngine;

public static class BuildScript
{
    public static void BuildIos()
    {
        string outputDir = Path.Combine(Directory.GetCurrentDirectory(), "ios_build");
        if (!Directory.Exists(outputDir))
            Directory.CreateDirectory(outputDir);

        string[] scenes = EditorBuildSettings.scenes
            .Where(s => s.enabled)
            .Select(s => s.path)
            .ToArray();

        if (scenes.Length == 0)
        {
            string fallbackScene = "Assets/_NaijaCity/Scenes/Main.unity";
            if (File.Exists(fallbackScene))
                scenes = new[] { fallbackScene };
        }

        BuildPlayerOptions options = new BuildPlayerOptions
        {
            scenes = scenes,
            locationPathName = outputDir,
            target = BuildTarget.iOS,
            options = BuildOptions.None
        };

        BuildReport report = BuildPipeline.BuildPlayer(options);
        if (report.summary.result != BuildResult.Succeeded)
        {
            Debug.LogError($"Unity iOS build failed: {report.summary.result}");
            EditorApplication.Exit(1);
        }
    }
}
