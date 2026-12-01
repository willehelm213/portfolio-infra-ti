<#
.SYNOPSIS
    Diagnostico automatizado de rede para Suporte Tecnico N1/N2.
.DESCRIPTION
    Executa a sequencia padrao de troubleshooting de rede em estacoes Windows:
    1) Adaptadores ativos e verificacao DHCP vs APIPA (169.254.x.x)
    2) Conectividade com Gateway Padrao (camada local)
    3) Conectividade externa por IP (rota/NAT - 8.8.8.8)
    4) Resolucao DNS (google.com)
    5) Teste de portas TCP criticas (53, 80, 443)
    Exporta um relatorio limpo em TXT pronto para anexar em chamados (ex.: GLPI).
.EXAMPLE
    .\Diagnostico-Rede.ps1
    .\Diagnostico-Rede.ps1 -SalvarRelatorio
#>
[CmdletBinding()]
param(
    [switch]$SalvarRelatorio,
    [string]$PastaSaida = "."
)

$ErrorActionPreference = "SilentlyContinue"
$linhas = [System.Collections.Generic.List[string]]::new()

function Add-Log {
    param([string]$Texto)
    $linhas.Add($Texto)
    Write-Host $Texto
}

$data = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
Add-Log "============================================================"
Add-Log " DIAGNOSTICO DE REDE N1/N2 - $env:COMPUTERNAME"
Add-Log " Data/Hora: $data | Usuario: $env:USERNAME"
Add-Log "============================================================"

# 1. Adaptadores e IP
Add-Log "`n[1/5] INTERFACES DE REDE ATIVAS"
$configs = Get-NetIPConfiguration | Where-Object { $_.IPv4Address -and $_.NetAdapter.Status -eq "Up" }
if (-not $configs) {
    Add-Log "  [ALERTA] Nenhum adaptador de rede ativo com IPv4 encontrado."
} else {
    foreach ($c in $configs) {
        $ip = $c.IPv4Address.IPAddress
        $gw = if ($c.IPv4DefaultGateway) { $c.IPv4DefaultGateway.NextHop } else { "Sem Gateway" }
        $dns = ($c.DNSServer | Where-Object { $_.AddressFamily -eq 2 }).ServerAddresses -join ", "
        $alertaApipa = if ($ip -like "169.254.*") { " [ERRO: APIPA - FALHA DHCP]" } else { "" }
        Add-Log "  Interface : $($c.InterfaceAlias)"
        Add-Log "  IPv4      : $ip$alertaApipa"
        Add-Log "  Gateway   : $gw"
        Add-Log "  DNS       : $dns"
        Add-Log "  ---"
    }
}

# 2. Ping Gateway
Add-Log "`n[2/5] TESTE DE GATEWAY PADRAO"
$gatewayPrincipal = ($configs | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1).IPv4DefaultGateway.NextHop
if ($gatewayPrincipal) {
    $pingGw = Test-Connection -ComputerName $gatewayPrincipal -Count 2 -Quiet
    if ($pingGw) {
        Add-Log "  [OK] Gateway $gatewayPrincipal acessivel."
    } else {
        Add-Log "  [FALHA] Gateway $gatewayPrincipal nao respondeu ao ping (verificar cabo/switch/VLAN)."
    }
} else {
    Add-Log "  [FALHA] Nenhum gateway padrao configurado."
}

# 3. Teste Rota / NAT (IP externo)
Add-Log "`n[3/5] TESTE DE ROTA EXTERNA / NAT (8.8.8.8)"
$pingExt = Test-Connection -ComputerName "8.8.8.8" -Count 2 -Quiet
if ($pingExt) {
    Add-Log "  [OK] Conectividade externa IP (8.8.8.8) funcionando."
} else {
    Add-Log "  [FALHA] Sem resposta externa por IP (verificar NAT, firewall ou link WAN)."
}

# 4. Teste Resolucao DNS
Add-Log "`n[4/5] TESTE DE RESOLUCAO DNS (google.com)"
$dnsRes = Resolve-DnsName -Name "google.com" -Type A
if ($dnsRes) {
    $ipsResolvidos = ($dnsRes | Where-Object { $_.IPAddress } | Select-Object -ExpandProperty IPAddress) -join ", "
    Add-Log "  [OK] DNS funcional -> $ipsResolvidos"
} else {
    Add-Log "  [FALHA] Erro na resolucao DNS (verificar servidor DNS / porta 53)."
}

# 5. Portas TCP criticas
Add-Log "`n[5/5] TESTE DE PORTAS TCP EXTERNAS (80 / 443)"
foreach ($porta in @(80, 443)) {
    $tcp = Test-NetConnection -ComputerName "google.com" -Port $porta -WarningAction SilentlyContinue
    $status = if ($tcp.TcpTestSucceeded) { "[OK]" } else { "[BLOQUEADA/FALHA]" }
    Add-Log "  Porta $porta (google.com): $status"
}

Add-Log "`n============================================================"
Add-Log " Diagnostico finalizado."
Add-Log "============================================================"

if ($SalvarRelatorio) {
    $arquivo = Join-Path $PastaSaida ("diagnostico_rede_{0}_{1}.txt" -f $env:COMPUTERNAME, (Get-Date -Format "yyyyMMdd_HHmmss"))
    $linhas | Out-File -FilePath $arquivo -Encoding UTF8
    Write-Host "`nRelatorio salvo em: $arquivo" -ForegroundColor Green
}
