<#
.SYNOPSIS
    Coleta de inventario de hardware, sistema operacional e discos para gestao de ativos de TI.
.DESCRIPTION
    Reune dados essenciais de uma estacao Windows (hostname, SO, fabricante/modelo, serial BIOS,
    CPU, RAM total, uso de disco com alerta abaixo de 15% livre e IPv4 ativo) e exporta para CSV
    pronto para importacao em planilhas de controle ou sistemas como GLPI.
.EXAMPLE
    .\Inventario-Estacao.ps1
    .\Inventario-Estacao.ps1 -ExportarCsv
#>
[CmdletBinding()]
param(
    [switch]$ExportarCsv,
    [string]$PastaSaida = "."
)

$ErrorActionPreference = "SilentlyContinue"

$cs   = Get-CimInstance Win32_ComputerSystem
$os   = Get-CimInstance Win32_OperatingSystem
$bios = Get-CimInstance Win32_BIOS
$cpu  = Get-CimInstance Win32_Processor | Select-Object -First 1
$ip   = (Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1).IPv4Address.IPAddress
$discos = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
    $totalGB = [math]::Round($_.Size / 1GB, 1)
    $livreGB = [math]::Round($_.FreeSpace / 1GB, 1)
    $pctLivre = if ($_.Size -gt 0) { [math]::Round(($_.FreeSpace / $_.Size) * 100, 1) } else { 0 }
    $alerta = if ($pctLivre -lt 15) { " [ALERTA ESPACO]" } else { "" }
    "$($_.DeviceID) ${livreGB}GB/${totalGB}GB (${pctLivre}% livre)$alerta"
}

$registro = [PSCustomObject]@{
    DataColeta   = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Hostname     = $env:COMPUTERNAME
    Dominio      = $cs.Domain
    UsuarioAtual = $env:USERNAME
    Fabricante   = $cs.Manufacturer
    Modelo       = $cs.Model
    SerialBIOS   = $bios.SerialNumber
    Sistema      = "$($os.Caption) ($($os.Version))"
    CPU          = $cpu.Name.Trim()
    RAM_GB       = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
    Discos       = ($discos -join " | ")
    IPv4Ativo    = $ip
    UltimoBoot   = $os.LastBootUpTime.ToString("yyyy-MM-dd HH:mm")
}

$registro | Format-List

if ($ExportarCsv) {
    $arquivo = Join-Path $PastaSaida ("inventario_{0}_{1}.csv" -f $env:COMPUTERNAME, (Get-Date -Format "yyyyMMdd_HHmmss"))
    $registro | Export-Csv -Path $arquivo -NoTypeInformation -Encoding UTF8 -Delimiter ";"
    Write-Host "Inventario exportado para: $arquivo" -ForegroundColor Green
}
