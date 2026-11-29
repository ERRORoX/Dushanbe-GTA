using UnrealBuildTool;
using System.Collections.Generic;

public class DushanbeGTAEditorTarget : TargetRules
{
    public DushanbeGTAEditorTarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Editor;
        DefaultBuildSettings = BuildSettingsVersion.V4;
        IncludeOrderVersion = EngineIncludeOrderVersion.Unreal5_4;
        ExtraModuleNames.Add("DushanbeGTA");
    }
}