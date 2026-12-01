<#
.SYNOPSIS
    Checklist rapido de saude de estacoes Windows para manutencao preventiva e triagem N1/N2.
.DESCRIPTION
    Verifica uptime, uso de memoria RAM, estado de servicos criticos (DHCP, DNS, Spooler,
    Windows Defender) e lista os 5 erros mais recentes do Event Viewer (System).
.EXAMPLE
    .\Saude-Windows.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "SilentlyContinue"

$os = Get-CimInstance Win32_OperatingSystem
$uptime = (Get-Date) - $os.LastBootUpTime
$ramTotal = [math]::Round($os.TotalVisibleMemorySize / 1MB, 2)
$ramLivre = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
$ramUsoPct = [math]::Round((($ramTotal - $ramLivre) / $ramTotal) * 100, 1)

Write-Host "============================================================"
Write-Host " CHECKLIST DE SAUDE WINDOWS - $env:COMPUTERNAME"
Write-Host "============================================================"
Write-Host (" Uptime : {0}d {1}h {2}m" -f $uptime.Days, $uptime.Hours, $uptime.Minutes)
Write-Host (" RAM    : {0}% em uso ({1} GB livre de {2} GB)" -f $ramUsoPct, $ramLivre, $ramTotal)

Write-Host "`n[SERVICOS CRITICOS]"
$servicos = @("Dhcp", "Dnscache", "Spooler", "WinDefend", "W32Time")
foreach ($nome in $servicos) {
    $svc = Get-Service -Name $nome
    if ($svc) {
        Write-Host ("  {0,-12} : {1}" -f $svc.Name, $svc.Status)
    } else {
        Write-Host ("  {0,-12} : Nao encontrado" -f $nome)
    }
}

Write-Host "`n[ULTIMOS 5 ERROS CRITICOS NO EVENT VIEWER - SYSTEM]"
$eventos = Get-WinEvent -FilterHashtable @{ LogName = "System"; Level = 1, 2 } -MaxEvents 5
if ($eventos) {
    foreach ($ev in $eventos) {
        $msgCurta = ($ev.Message -replace "`r`n|`n", " ")
        if ($msgCurta.Length -gt 110) { $msgCurta = $msgCurta.Substring(0, 110) + "..." }
        Write-Host ("  [{0}] ID {1} ({2}): {3}" -f $ev.TimeCreated.ToString("dd/MM HH:mm"), $ev.Id, $ev.ProviderName, $msgCurta)
    }
} else {
    Write-Host "  Nenhum erro critico recente encontrado no log System."
}
Write-Host "============================================================"
