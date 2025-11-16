param(
    [switch]$Simulate
)

# ULTJBSharp full build-and-package script
# Root layout after extraction:
#   .\src\... (csproj tree)
# This script will:
#   - build all plugin projects in Release/net8.0
#   - copy the DLLs into .\output\addons\counterstrikesharp\plugins\UltimateJailbreak
#   - generate simple JSON manifests for each plugin

$ErrorActionPreference = "Stop"

function New-Log {
    param(
        [string]$Message,
        [string]$Level = "INFO"
    )
    $ts = (Get-Date).ToString("HH:mm:ss")
    Write-Host "$ts [$Level] $Message"
}

$root    = Split-Path -Parent $MyInvocation.MyCommand.Path
$srcRoot = Join-Path $root "src"
$outRoot = Join-Path $root "output"
$pluginRoot = Join-Path $outRoot "addons\counterstrikesharp\plugins\UltimateJailbreak"

New-Item -ItemType Directory -Path $pluginRoot -Force | Out-Null

$projects = @(
    @{ Name = "Core";             Path = "Core\Core.csproj";             Dll = "Core.dll"             }
    @{ Name = "Commands";         Path = "Commands\Commands.csproj";     Dll = "Commands.dll"         }
    @{ Name = "Config";           Path = "Config\Config.csproj";         Dll = "Config.dll"           }
    @{ Name = "Events";           Path = "Events\Events.csproj";         Dll = "Events.dll"           }
    @{ Name = "FunCommands";      Path = "FunCommands\FunCommands.csproj"; Dll = "FunCommands.dll"   }
    @{ Name = "LastRequests";     Path = "LastRequests\LastRequests.csproj"; Dll = "LastRequests.dll"}
    @{ Name = "Minigames";        Path = "Minigames\Minigames.csproj";   Dll = "Minigames.dll"        }
    @{ Name = "Models";           Path = "Models\Models.csproj";         Dll = "Models.dll"           }
    @{ Name = "Movement";         Path = "Movement\Movement.csproj";     Dll = "Movement.dll"         }
    @{ Name = "PlayerManagement"; Path = "PlayerManagement\PlayerManagement.csproj"; Dll = "PlayerManagement.dll" }
    @{ Name = "SpecialDays";      Path = "SpecialDays\SpecialDays.csproj"; Dll = "SpecialDays.dll"    }
    @{ Name = "WeaponSystems";    Path = "WeaponSystems\WeaponSystems.csproj"; Dll = "WeaponSystems.dll" }
    @{ Name = "Tests";            Path = "Tests\AutoTest.csproj";        Dll = "Tests.dll"            }
)

foreach ($proj in $projects) {
    $projPath = Join-Path $srcRoot $proj.Path
    if (-not (Test-Path $projPath)) {
        New-Log "Skipping $($proj.Name) (csproj not found at $projPath)" "WARN"
        continue
    }

    New-Log "Building $($proj.Name) from $projPath (Release/net8.0)..."

    if (-not $Simulate) {
        dotnet build $projPath -c Release | Out-Host
    } else {
        New-Log "(Simulate) dotnet build `"$projPath`" -c Release"
    }

    $dllSource = Join-Path (Split-Path $projPath -Parent) "bin\Release\net8.0\$($proj.Dll)"
    if (-not (Test-Path $dllSource)) {
        New-Log "DLL not found after build: $dllSource" "WARN"
        continue
    }

    $dllDest = Join-Path $pluginRoot $proj.Dll
    if (-not $Simulate) {
        Copy-Item $dllSource $dllDest -Force
    }
    New-Log "Copied $($proj.Dll) -> $dllDest"

    $manifest = @{
        name    = "ULTJBSharp.$($proj.Name)"
        author  = "ULTJBSharp"
        version = "1.0.0"
        main    = $proj.Dll
    }

    $manifestPath = Join-Path $pluginRoot ("ULTJBSharp." + $proj.Name + ".json")
    if (-not $Simulate) {
        $manifest | ConvertTo-Json -Depth 3 | Set-Content -Path $manifestPath -Encoding UTF8
    }
    New-Log "Wrote manifest $manifestPath"
}

New-Log "Build + packaging complete. Final output:"
New-Log $pluginRoot "INFO"
