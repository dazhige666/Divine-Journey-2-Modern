[CmdletBinding()]
param(
    [string]$InstanceDir = "D:\Program Files\Minecraft\instances\Divine Journey 2 Modern-1.1.0",
    [string]$JdkHome = "",
    [string]$OutJar = ""
)

$ErrorActionPreference = "Stop"

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = Split-Path -Parent (Split-Path -Parent $here)
if (-not $OutJar) { $OutJar = Join-Path $repo "overrides\mods\Dj2JeiIdFix-1.0.0.jar" }

$modsDir = Join-Path $InstanceDir "minecraft\mods"
$libraryRoot = Join-Path $env:USERPROFILE ".cleanroom\relauncher\libraries\com\cleanroommc"

function Find-Jar {
    param([string]$Root, [string]$Pattern)
    $hit = Get-ChildItem -Path $Root -Recurse -Filter $Pattern -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $hit) { throw "Cannot find $Pattern under $Root" }
    $hit.FullName
}

# The cleanroom jar is Java 25 bytecode, so javac must be JDK 25 or newer; the
# output is still built with --release 8. Default to the runtime the game uses.
if (-not $JdkHome) {
    $javacOnDisk = Get-ChildItem -Path (Join-Path $env:USERPROFILE ".cleanroom\java") -Recurse -Filter javac.exe -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($javacOnDisk) { $JdkHome = Split-Path -Parent (Split-Path -Parent $javacOnDisk.FullName) }
}
$javac = if ($JdkHome) { Join-Path $JdkHome "bin\javac.exe" } else { "javac" }
$jarTool = if ($JdkHome) { Join-Path $JdkHome "bin\jar.exe" } else { "jar" }

$classpath = @(
    (Find-Jar $modsDir "ModularMachinery-CE-*.jar"),
    (Find-Jar $modsDir "Thaumcraft-1.12.2-*.jar"),
    (Find-Jar $modsDir "HadEnoughItems*.jar"),
    (Find-Jar (Join-Path $libraryRoot "cleanmix") "cleanmix-*.jar"),
    (Find-Jar (Join-Path $libraryRoot "cleanroom") "cleanroom-*.jar")
) -join ";"

$buildDir = Join-Path $here "build"
$classes = Join-Path $buildDir "classes"
Remove-Item $buildDir -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Path $classes -Force | Out-Null

$sources = Get-ChildItem -Path (Join-Path $here "src\main\java") -Recurse -Filter *.java | ForEach-Object { $_.FullName }
& $javac --release 8 -encoding UTF-8 -nowarn -d $classes -cp $classpath @sources
if ($LASTEXITCODE -ne 0) { throw "javac failed" }

Copy-Item (Join-Path $here "src\main\resources\*") -Destination $classes -Recurse -Force

$manifestFile = Join-Path $buildDir "MANIFEST.MF"
$manifest = @(
    "Manifest-Version: 1.0",
    "MixinConfigs: dj2jeifix.mixins.json",
    "TweakClass: org.spongepowered.asm.launch.MixinTweaker",
    "FMLCorePluginContainsFMLMod: true",
    "ForceLoadAsMod: true",
    ""
) -join "`r`n"
Set-Content -Path $manifestFile -Value $manifest -Encoding ASCII -NoNewline

New-Item -ItemType Directory -Path (Split-Path -Parent $OutJar) -Force | Out-Null
Remove-Item $OutJar -Force -ErrorAction SilentlyContinue
& $jarTool --create --file $OutJar --manifest $manifestFile -C $classes .
if ($LASTEXITCODE -ne 0) { throw "jar failed" }

Write-Host ("Built {0} ({1} bytes)" -f $OutJar, (Get-Item $OutJar).Length)
