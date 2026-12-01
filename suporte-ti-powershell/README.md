# Kit de Automação de Suporte N1/N2 em PowerShell

Scripts prontos para acelerar o atendimento diário de Help Desk / Field Service em ambientes Windows corporativos — reduzindo o tempo de diagnóstico e padronizando evidências para abertura/fechamento de chamados (GLPI).

## Scripts incluídos

### 1. `Diagnostico-Rede.ps1`
Executa a sequência completa de troubleshooting de rede sem pular camadas:
1. Adaptadores ativos, IPv4, Gateway, DNS e detecção automática de **APIPA (`169.254.x.x`)**
2. Teste de conectividade com o **Gateway Padrão**
3. Teste de rota externa / NAT (`8.8.8.8`)
4. Validação de resolução **DNS** (`Resolve-DnsName`)
5. Teste de portas TCP críticas (`80` e `443`)

```powershell
# Rodar em tela
.\Diagnostico-Rede.ps1

# Rodar e gerar TXT pronto para anexar no chamado
.\Diagnostico-Rede.ps1 -SalvarRelatorio
```

### 2. `Inventario-Estacao.ps1`
Coleta dados essenciais da máquina (Hostname, Domínio, Fabricante/Modelo, Serial BIOS, SO, CPU, RAM, Espaço livre por disco com alerta `<15%`, IPv4 ativo e último boot) e exporta CSV compatível com Excel PT-BR (`;` como delimitador) e importação de ativos.

```powershell
.\Inventario-Estacao.ps1 -ExportarCsv
```

### 3. `Saude-Windows.ps1`
Checklist preventivo rápido: uptime, consumo de RAM, status de serviços críticos (`Dhcp`, `Dnscache`, `Spooler`, `WinDefend`, `W32Time`) e últimos 5 erros críticos do Event Viewer (`System`).

```powershell
.\Saude-Windows.ps1
```
