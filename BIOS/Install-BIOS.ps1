$BiosExe = "OptiPlex-7020-1.31.0-SEMB.exe"
$BiosPWD = "PASSWORDHERE"                         
$LogFile = "C:\Windows\Temp\DellBIOSUpdate.log"

Suspend-BitLocker -MountPoint "C:" -RebootCount 1 -ErrorAction SilentlyContinue

$Arguments = "/s /f /p=BiosPWD /l=`"$LogFile`""
$Process = Start-Process -FilePath ".\$BiosExe" -ArgumentList $Arguments -Wait -PassThru

# Exit code 2 means success and reboot required; pass 3010 to SCCM for soft reboot
if ($Process.ExitCode -eq 2 -or $Process.ExitCode -eq 0) {
    exit 3010
} else {
    exit $Process.ExitCode
}

<#

$TargetVersion = "1.31.0"
$CurrentVersion = (Get-CimInstance -ClassName Win32_BIOS).SMBIOSBIOSVersion
if ($CurrentVersion -ge $TargetVersion) { Write-Output "Installed" }

#>
