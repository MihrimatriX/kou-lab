using System;
using System.IO;
using UnityEditor;
using UnityEditor.Build.Reporting;

// Komut satirindan exe/apk uretimi: scripts\build-unity.ps1 tarafindan cagrilir.
public static class ExeBuilder
{
    static readonly string[] Scenes = { "Assets/Gamepaly.unity" };

    [MenuItem("KOU Lab/Windows exe uret")]
    public static void BuildWindows()
    {
        Build(BuildTarget.StandaloneWindows64, "Build/SwipeCorrectWord.exe");
    }

    static void Build(BuildTarget target, string fallbackPath)
    {
        string path = ReadArgument("-buildOutput") ?? fallbackPath;
        Directory.CreateDirectory(Path.GetDirectoryName(Path.GetFullPath(path)));

        BuildReport report = BuildPipeline.BuildPlayer(new BuildPlayerOptions
        {
            scenes = Scenes,
            locationPathName = path,
            target = target,
            options = BuildOptions.StrictMode
        });

        if (report.summary.result != BuildResult.Succeeded)
        {
            throw new Exception("Derleme basarisiz: " + report.summary.result + ", hata sayisi " + report.summary.totalErrors);
        }
    }

    static string ReadArgument(string name)
    {
        string[] args = Environment.GetCommandLineArgs();
        int i = Array.IndexOf(args, name);
        return i >= 0 && i + 1 < args.Length ? args[i + 1] : null;
    }
}
