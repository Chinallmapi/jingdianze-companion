# Exercises the packaged NSIS installer in an isolated Windows runner.
param(
    [Parameter(Mandatory)][string]$Setup,
    [Parameter(Mandatory)][ValidateSet('x64', 'arm64')][string]$Arch
)
$ErrorActionPreference = 'Stop'
if ($env:RUNNER_ENVIRONMENT -ne 'github-hosted') { throw 'Requires disposable GitHub runner' }
$newSetup = (Resolve-Path $Setup).Path
$clean = $env:QA_CASE -in 'clean','first-run'
$Setup = if ($clean) { $newSetup } else { (Resolve-Path ../old.exe).Path }
$root = Join-Path $env:RUNNER_TEMP ('泽宝 installer ' + [guid]::NewGuid())
$install = Join-Path $root 'app'
$state = Join-Path $install '.coopanion-update'
$exe = Join-Path $install '泽宝.exe'
$data = Join-Path $install 'data'
$notice = Join-Path $data 'logs\last-update-error.txt'
$uninstaller = Join-Path $install 'Uninstall 泽宝.exe'
$installId = 'a6f5692c-0065-5890-98e0-01f6b54e0744'
$installKey = "HKCU:\Software\$installId"
$uninstallKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\$installId"
$desktop = [Environment]::GetFolderPath('DesktopDirectory')
$shortcut = Join-Path $desktop '泽宝.lnk'
$user = '*' + [Security.Principal.WindowsIdentity]::GetCurrent().User.Value

function Install([switch]$QuoteDirectory, [switch]$Manual) {
    $directoryArgument = "/D=$install"
    if ($QuoteDirectory) { $directoryArgument = '"' + $directoryArgument + '"' }
    $arguments = "/S $directoryArgument"
    if (-not $Manual) { $arguments = "--updated $arguments" }
    $process = Start-Process -FilePath $Setup -ArgumentList $arguments -Wait -PassThru
    return $process.ExitCode
}

function Wait-For([scriptblock]$Condition, [string]$Failure) {
    $watch = [Diagnostics.Stopwatch]::StartNew()
    while (-not (& $Condition)) {
        if ($watch.Elapsed.TotalSeconds -ge 30) { throw $Failure }
        Start-Sleep -Milliseconds 250
    }
}

function Assert-Exit([int]$Code, [bool]$Success) {
    if (($Code -eq 0) -ne $Success) {
        throw "Unexpected installer exit code $Code"
    }
}

function Assert-Preserved {
    if ((Get-Content -LiteralPath "$data\memory.txt") -ne 'user data' -or
        (Get-Content -LiteralPath "$install\notes.txt") -ne 'user file') {
        throw 'The installer changed a user file.'
    }
}

try {
    $deployment = Join-Path $data 'home\companion'
    $resources = Join-Path $install 'resources'
    if ((Test-Path $installKey) -or (Test-Path $uninstallKey) -or (Test-Path -LiteralPath $exe)) {
        throw 'The partial-install fixture must have no application or registration.'
    }

    if (Test-Path -LiteralPath $install) { throw 'Expected absent program directory' }
    Assert-Exit (Install -Manual) $true
    if (!(Test-Path -LiteralPath $exe)) { throw 'Missing program executable' }
    if (Test-Path -LiteralPath "$data\home") { throw 'First run would skip the wizard' }
    if (!(Test-Path -LiteralPath $shortcut)) { throw 'Missing 泽宝.lnk' }
    $link = (New-Object -ComObject WScript.Shell).CreateShortcut($shortcut)
    $target = (New-Object -ComObject Shell.Application).NameSpace($desktop).ParseName('泽宝.lnk').ExtendedProperty('System.Link.TargetParsingPath')
    Write-Host "Explorer target [$target] WScript [$($link.TargetPath)] expected [$exe] display [$((Get-ItemProperty $uninstallKey).DisplayName)]"
    if ($target -ne $exe) { throw 'Shortcut target mismatch' }
    if ((Get-ItemProperty $uninstallKey).DisplayName -ne '泽宝') { throw 'Wrong display name' }
    Write-Host "Verified 泽宝.lnk -> 泽宝.exe and uninstall display name"
    Write-Host "PASS blank directory, no existing profile, shortcut present: $(Test-Path -LiteralPath $shortcut)"
    if ($env:QA_CASE -eq 'first-run') {
        if ($env:CORTICO_COMPANION_DATA) { throw 'Unexpected data override' }
        if ((Get-Content -LiteralPath "$resources\app\package.json" -Raw | ConvertFrom-Json).version -ne '0.2.30-jdz.8') { throw 'Wrong release' }
        Start-Process -FilePath $shortcut
        Wait-For { Get-Process -Name '泽宝' -ErrorAction SilentlyContinue | Where-Object Path -eq $exe } 'Desktop shortcut failed to launch'
        $app = Get-Process -Name '泽宝' | Where-Object Path -eq $exe | Sort-Object StartTime | Select-Object -First 1
        try {
            Wait-For {
                (Test-Path -LiteralPath "$data\logs\core.log") -and (Select-String -LiteralPath "$data\logs\core.log" -SimpleMatch "core/started" -Quiet)
            } 'First launch blocked before Core startup'
            if ($app.HasExited -or !(Test-Path -LiteralPath "$data\home")) { throw 'First launch failed' }
            Write-Host 'PASS fresh installed launch reached core/started without user input'
            Assert-Exit (Install -Manual) $true
        } finally {
            if (-not $app.HasExited) { Stop-Process -InputObject $app }
        }
        return
    }
    New-Item -ItemType Directory -Path $deployment, $resources -Force | Out-Null
    Set-Content -LiteralPath "$data\memory.txt" -Value 'user data'
    Set-Content -LiteralPath "$install\notes.txt" -Value 'user file'
    Set-Content -LiteralPath "$deployment\deployment.json" -Value '{"bot":"cormini"}'
    Set-Content -LiteralPath "$deployment\config.json" -Value '{"companion":{"telemetry":false,"autoUpdate":false}}'
    if (Test-Path -LiteralPath "$install\.coopanion-update-cleanup") {
        throw 'The successful installation left its retired transaction.'
    }
    if (Test-Path -LiteralPath "$resources\partial.txt") { throw 'The repair kept a partial program file.' }
    Assert-Preserved
    function Assert-Version($wanted) {
        if ((Get-Content -LiteralPath "$resources\app\package.json" -Raw | ConvertFrom-Json).version -ne $wanted) { throw "Expected $wanted" }
        Write-Host "Verified installed version $wanted"
    }
    if ($clean) { Assert-Version '0.2.30-jdz.8' } else { Assert-Version '0.2.30-jdz.6' }
    New-Item -ItemType Directory -Force "$deployment\data" | Out-Null
    Set-Content -LiteralPath "$deployment\data\session-main.jsonl" -Value '{"version":2,"item":{"type":"message","role":"user","content":[{"type":"input_text","text":"娉藉疂楠屾敹"}]},"context":{}}'
    Set-Content -LiteralPath "$deployment\data\qa-notes.json" -Value '{"note":"鎶硅尪","skin":"gu"}'
    $files = @('config.json','deployment.json','data\session-main.jsonl','data\qa-notes.json')
    $before = foreach ($file in $files) { (Get-FileHash -LiteralPath (Join-Path $deployment $file)).Hash }
    $Setup = $newSetup
    Assert-Exit (Install -Manual) $true
    Assert-Version '0.2.30-jdz.8'
    Assert-Preserved
    $after = foreach ($file in $files) { (Get-FileHash -LiteralPath (Join-Path $deployment $file)).Hash }
    if (($before -join ',') -ne ($after -join ',')) { throw 'Changed data' }
    Write-Host 'PASS retained all four synthetic files during upgrade'
    $exeHash = (Get-FileHash -LiteralPath $exe).Hash
    $loader = Join-Path $install 'resources\app\node_modules\tsx\dist\loader.mjs'

    # An existing file at the staging path prevents unpacking before the install is modified.
    Set-Content -LiteralPath $state -Value 'occupied'
    Assert-Exit (Install) $false
    if ((Get-FileHash -LiteralPath $exe).Hash -ne $exeHash -or -not (Test-Path -LiteralPath $loader)) {
        throw 'A staging failure changed the previous install.'
    }
    Assert-Preserved
    if ((Get-Content -LiteralPath "$data\logs\installer.log" -Tail 1) -notmatch 'stage=staging') {
        throw 'The installer did not report the staging failure.'
    }
    $failure = @(Get-Content -LiteralPath $notice)
    if ($failure.Count -ne 2 -or $failure[0] -ne $install -or $failure[1] -ne (Get-Content package.json -Raw | ConvertFrom-Json).version) {
        throw 'The quiet failure did not record its installation and target version.'
    }
    Remove-Item -LiteralPath $state

    # A staged transaction reaches the process check before unpacking. The app
    # process outlives the former 3 s wait, then exits during the updater's grace period.
    $hold = Join-Path $root 'hold.cjs'
    $ready = Join-Path $root 'running'
    Set-Content -LiteralPath $hold -Value 'require("node:fs").writeFileSync(process.argv[2], "ready"); setTimeout(() => {}, 10000);'
    New-Item -ItemType Directory -Path "$state\old", "$state\new" | Out-Null
    Set-Content -LiteralPath "$state\owned" -Value '1'
    $env:ELECTRON_RUN_AS_NODE = '1'
    try {
        $closing = Start-Process -FilePath $exe -ArgumentList ('"{0}" "{1}"' -f $hold, $ready) -PassThru
    } finally {
        Remove-Item Env:ELECTRON_RUN_AS_NODE
    }
    Wait-For { Test-Path -LiteralPath $ready } 'The updater wait fixture did not start.'

    # Windows denies a rename when a file is open without FILE_SHARE_DELETE.
    $locked = [IO.File]::Open("$install\icudtl.dat", 'Open', 'Read', 'Read')
    try {
        Assert-Exit (Install) $false
        if ((Get-FileHash -LiteralPath $exe).Hash -ne $exeHash -or -not (Test-Path -LiteralPath $loader)) {
            throw 'The installer did not restore the files it had already moved.'
        }
        Assert-Preserved
    } finally {
        $locked.Dispose()
        if (-not $closing.HasExited) { Stop-Process -InputObject $closing }
    }
    if (Test-Path -LiteralPath $state) { throw 'The rollback did not finish.' }
    if ((Get-Content -LiteralPath "$data\logs\installer.log" -Tail 1) -notmatch 'stage=back up previous files file=icudtl.dat result=rollback complete move=icudtl.dat error=32$') {
        throw 'The expected sharing violation did not cause the rollback.'
    }

    # Disk state after an interruption between moving the old files and publishing
    # the whole new version. Lock one backup to interrupt the recovery itself.
    $old = Join-Path $state 'old'
    $new = Join-Path $state 'new'
    New-Item -ItemType Directory -Path $old, $new | Out-Null
    foreach ($line in Get-Content installer/program-files.nsh) {
        if ($line -match '^\s+!insertmacro \$\{OP\} "([^"]+)"$') {
            $entry = Join-Path $install $Matches[1]
            if (Test-Path -LiteralPath $entry) { Move-Item -LiteralPath $entry -Destination $old }
        }
    }
    Set-Content -LiteralPath "$state\owned" -Value '1'
    Set-Content -LiteralPath "$state\apply" -Value '1'
    Set-Content -LiteralPath "$install\snapshot_blob.bin" -Value 'partially applied file'
    $locked = [IO.File]::Open("$old\icudtl.dat", 'Open', 'Read', 'Read')
    try {
        Assert-Exit (Install) $false
        if (-not (Test-Path -LiteralPath "$state\restore")) {
            throw 'The installer did not finish moving the partial new version out of the way.'
        }
        if ((Get-FileHash -LiteralPath "$old\泽宝.exe").Hash -ne $exeHash) {
            throw 'The interrupted recovery changed the executable in the backup.'
        }
        if ((Get-Content -LiteralPath "$data\logs\installer.log" -Tail 1) -notmatch 'stage=recover interrupted installation file=icudtl.dat result=recovery pending move=\.coopanion-update\\old\\icudtl.dat error=32$') {
            throw 'The installer went on after the recovery failed to move a file.'
        }
        Assert-Preserved
    } finally {
        $locked.Dispose()
    }
    Assert-Exit (Install) $true
    if (Test-Path -LiteralPath $state) { throw 'The installer left a transaction after a successful retry.' }
    if (Test-Path -LiteralPath $notice) { throw 'The successful install left an obsolete failure notice.' }
    Assert-Preserved

    # The registered previous uninstaller rejects the arguments from a legacy upgrade.
    # Setup replaces the registered file and the running app through the transaction.
    if ((Get-ItemProperty $installKey).InstallLocation -ne $install -or
        (Get-ItemProperty $uninstallKey).UninstallString -notlike ('"{0}"*' -f $uninstaller)) {
        throw 'The previous install is missing its uninstall registration.'
    }
    Copy-Item -LiteralPath "$env:SystemRoot\System32\where.exe" -Destination $uninstaller -Force
    Start-Process -FilePath $shortcut
        Wait-For { Get-Process -Name '泽宝' -ErrorAction SilentlyContinue | Where-Object Path -eq $exe } 'Desktop shortcut failed to launch'
        $app = Get-Process -Name '泽宝' | Where-Object Path -eq $exe | Sort-Object StartTime | Select-Object -First 1
    try {
        Wait-For {
            (Test-Path -LiteralPath "$data\logs\core.log") -and (Select-String -LiteralPath "$data\logs\core.log" -SimpleMatch "core/started" -Quiet)
        } 'The installed application did not start its Core.'
        Assert-Exit (Install -Manual) $true
        if (-not $app.HasExited) { throw 'The application did not exit for the manual upgrade.' }
        Assert-Preserved
    } finally {
        if (-not $app.HasExited) { Stop-Process -InputObject $app }
    }

    $env:ELECTRON_RUN_AS_NODE = '1'
    try {
        $script = (Resolve-Path scripts/check-native.cjs).Path
        $check = Start-Process -FilePath $exe -ArgumentList ('"{0}" "{1}\resources\app" {2}' -f $script, $install, $Arch) -Wait -PassThru -RedirectStandardOutput "$root\native.out" -RedirectStandardError "$root\native.err"
        Get-Content "$root\native.out", "$root\native.err"
        if ($check.ExitCode -ne 0) { throw "Native dependencies failed to load on $Arch" }
        $boot = (Resolve-Path tests/boot-installed-core.cjs).Path
        $check = Start-Process -FilePath $exe -ArgumentList ('"{0}" "{1}\resources\app" "{2}\boot"' -f $boot, $install, $root) -Wait -PassThru -RedirectStandardOutput "$root\boot.out" -RedirectStandardError "$root\boot.err"
        Get-Content "$root\boot.out", "$root\boot.err"
        if ($check.ExitCode -ne 0) { throw "The installed Core failed on $Arch" }
    } finally {
        Remove-Item Env:ELECTRON_RUN_AS_NODE
    }

    $uninstall = Start-Process -FilePath $uninstaller -ArgumentList '/S /KEEP_APP_DATA' -Wait -PassThru
    if ($uninstall.ExitCode -ne 0 -or (Test-Path -LiteralPath $exe)) { throw 'Uninstall failed.' }
    Assert-Preserved
} catch {
    Get-Content -LiteralPath "$data\logs\installer.log" -ErrorAction SilentlyContinue
    Get-Content -LiteralPath "$data\logs\core.log" -Tail 60 -ErrorAction SilentlyContinue
    foreach ($path in @($install, $state, $old, $new, "$install\.coopanion-update-cleanup")) {
        if ($path -and (Test-Path -LiteralPath $path -PathType Container)) {
            Write-Host "$path"
            Get-ChildItem -LiteralPath $path -Force -Name
        }
    }
    throw
} finally {
    Remove-Item -LiteralPath $root -Recurse -Force
}
