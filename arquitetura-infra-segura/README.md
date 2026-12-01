# Arquitetura de Infraestrutura Segura, MikroTik RouterOS & SQL para Suporte

Documentação prática consolidando padrões de infraestrutura corporativa (baseados na prática **SENAI WorldSkills #54 — Segurança Cibernética**), configuração essencial de **MikroTik RouterOS** para ISPs/MSPs e consultas **SQL** aplicadas ao suporte N2/N3 e implantação de ERPs.

---

## 1. Topologia Corporativa Segmentada (Referência)

```mermaid
flowchart LR
    WAN["Link WAN / ISP"] --> FW["Firewall de Borda\n(pfSense / MikroTik RouterOS)\nNAT • VPN • IDS/IPS"]
    FW --> DMZ["DMZ (VLAN 30)\nProxy Reverso / Web / WAF"]
    FW --> SRV["Servidores (VLAN 10)\nWindows Server AD/DNS/DHCP\nLinux • GLPI • Wazuh SIEM"]
    FW --> USR["Estações & Wi-Fi (VLAN 20)\nUsuários Corporativos\nIsolamento de Visitantes"]
```

### Checklist de Hardening Essencial (Windows Server & Linux)
- **Active Directory / Windows:** princípio do menor privilégio, separação de contas administrativas, GPOs de bloqueio de conta e auditoria de logon, permissões NTFS por grupos (nunca por usuário avulso), backup testado.
- **Linux:** desabilitar login `root` via SSH, autenticação por chave pública, firewall (`ufw`/`nftables`) com política padrão `deny`, atualizações de segurança e envio de logs para **Wazuh SIEM**.
- **Borda (pfSense / Firewall):** segmentação por VLAN, bloqueio de acesso administrativo externo (SSH/Winbox/WebGUI somente via VPN), regras explícitas de saída quando aplicável.

---

## 2. Configuração Essencial — MikroTik RouterOS (Padrão ISP / MSP)

Comandos de referência rápida para subir um roteador corporativo/lab (MikroTik CHR ou RouterBOARD):

```routeros
# 1. Enderecamento IP nas interfaces
/ip address add address=192.168.10.1/24 interface=ether2 comment="LAN Corporativa"

# 2. Pool e DHCP Server na LAN
/ip pool add name=pool_lan ranges=192.168.10.100-192.168.10.200
/ip dhcp-server add name=dhcp_lan interface=ether2 address-pool=pool_lan disabled=no
/ip dhcp-server network add address=192.168.10.0/24 gateway=192.168.10.1 dns-server=1.1.1.1,8.8.8.8

# 3. NAT (Masquerade) para saida WAN
/ip firewall nat add chain=srcnat out-interface=ether1 action=masquerade comment="NAT Saida WAN"

# 4. Segmentacao com VLAN (ex.: VLAN 20 Visitantes)
/interface vlan add name=vlan20_visitantes vlan-id=20 interface=ether2
/ip address add address=192.168.20.1/24 interface=vlan20_visitantes

# 5. Cliente PPPoE (comum em conexoes de provedor)
/interface pppoe-client add name=pppoe-wan interface=ether1 user="usuario_isp" password="***" add-default-route=yes use-peer-dns=yes disabled=no

# 6. Regras basicas de seguranca no Firewall Filter
/ip firewall filter add chain=input connection-state=established,related action=accept comment="Aceitar conexoes estabelecidas"
/ip firewall filter add chain=input in-interface=ether1 protocol=tcp dst-port=22,8291 action=drop comment="Bloquear SSH e Winbox vindos da WAN"
/ip firewall filter add chain=input in-interface=ether1 action=drop comment="Drop restante na WAN"
```

---

## 3. Consultas SQL Úteis para Suporte N2/N3 e Implantação de ERP

Exemplos práticos usados na rotina de investigação de chamados (nunca rodar `UPDATE`/`DELETE` em produção sem `SELECT` prévio e backup):

```sql
-- 1. Investigar pedidos/notas travados sem integracao hoje
SELECT id_pedido, cliente_id, status, data_criacao
FROM pedidos
WHERE status = 'ERRO_INTEGRACAO'
  AND data_criacao >= CURRENT_DATE
ORDER BY data_criacao DESC;

-- 2. Cruzar chamados/pedidos com dados do cliente (INNER JOIN)
SELECT p.id_pedido, c.razao_social, c.cnpj, p.valor_total, p.status
FROM pedidos p
INNER JOIN clientes c ON c.id = p.cliente_id
WHERE p.status <> 'CONCLUIDO'
ORDER BY p.valor_total DESC;

-- 3. Agrupar volume de falhas por categoria/modulo (GROUP BY)
SELECT modulo, COUNT(*) AS total_incidentes
FROM logs_sistema
WHERE nivel = 'ERROR'
  AND data_evento >= CURRENT_DATE - INTERVAL '7 days'
GROUP BY modulo
ORDER BY total_incidentes DESC;
```
