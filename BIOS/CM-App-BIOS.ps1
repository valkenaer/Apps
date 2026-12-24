Import-Module $env:SMS_ADMIN_UI_PATH.Replace("\bin\i386","\bin\configurationmanager.psd1")
$SiteCode = Get-PSDrive -PSProvider CMSITE
Set-Location "$($SiteCode.Name):\"
$SiteServer = $Env:COMPUTERNAME
       
   $Manu            = "Dell"
   $Model           = "OptiPlex SFF Plus 7020"  #   "Dell Pro Max Tower T2 FCT2250" "Precision3660" "Precision3680"
   $ORD             = "BIOS"
   $ExpectedVersion = "1.31.0"
   $AppDesc         = "This application installs the $ORD update $ExpectedVersion for $Manu $Model"
   $ExeLocation     = "\\$SiteServer\Sources$\Drivers\$Manu\$Model\$ORD\$ExpectedVersion"
   $InstStr         = "powershell.exe -ExecutionPolicy Bypass -File .\Install-BIOS.ps1"
   $UninstStr   = "powershell.exe Remove-Applications.ps1 -Recurse -Force"
       $DevColl03     = "BSCC0750_BSCC0750"
       $DevColl04     = "Computer All Physical (incl Spark)"
       $DevColl05     = "BSC-P All VDI's"
   $Purp        = "Required"
   $ConsoleFolderPath = "\$ORD and Drivers"
   $AppFullName = "$Manu $Model $ORD version $ExpectedVersion"
   $DPGName     = "BSC_DPG"

New-CMApplication -Name $AppFullName -Description $AppDesc -Publisher $Manu -SoftwareVersion $ExpectedVersion 
Add-CMScriptDeploymentType -ContentLocation $ExeLocation -ApplicationName $AppFullname -DeploymentTypeName $Model -InstallCommand $InstStr -UninstallCommand $UninstStr -ScriptLanguage Powershell -ScriptContent "Invoke-DummyScript -Really" -MaximumRuntimeMins 20 -InstallationBehaviorType InstallForSystem -UserInterActionMode Hidden
Start-CMContentDistribution -ApplicationName $AppFullName -DistributionPointGroupName $DPGName

# New-CMApplicationDeployment -CollectionName $DevColl03 -Name $AppFullName -DeployAction Install -DeployPurpose $Purp -UserNotification HideAll -AvailableDateTime (get-date) -TimeBaseOn LocalTime -Verbose
# New-CMApplicationDeployment -CollectionName $DevColl04 -Name $AppFullName -DeployAction Install -DeployPurpose $Purp -UserNotification HideAll -AvailableDateTime (get-date) -TimeBaseOn LocalTime -Verbose

$MoveApp = Get-CMApplication -Name $AppFullName

If($ConsoleFolderPath) {
    $MoveApp | Move-CMObject -FolderPath "$($SiteCode):\Application$($ConsoleFolderPath)"
    }


<#

$TargetVersion = "1.31.0"
$CurrentVersion = (Get-CimInstance -ClassName Win32_BIOS).SMBIOSBIOSVersion
if ($CurrentVersion -ge $TargetVersion) { Write-Output "Installed" }

#>
