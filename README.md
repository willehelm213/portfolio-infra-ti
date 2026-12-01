# Portfólio Técnico — Infraestrutura de TI, Redes, Suporte N1/N2 e Segurança

**Guilherme Simões** • Rondonópolis – MT  
Técnico em Informática (**IFMT**) | Sistemas de Informação (**UFR**) | Competidor **SENAI WorldSkills #54 / BRICS Skills** (Segurança Cibernética)  
[LinkedIn](https://www.linkedin.com/in/willehelm213/) • `gsimoesprofissional@gmail.com`

---

## Objetivo deste repositório

Reunir **ferramentas práticas, labs reproduzíveis e documentação operacional** voltados para a rotina real de **Suporte Técnico (N1/N2), NOC/Redes e Infraestrutura de TI** em empresas corporativas, provedores de internet (ISPs) e operações agroindustriais/logísticas.

---

## Projetos incluídos

| Projeto | Foco | O que resolve na prática |
|---|---|---|
| **[1. Kit de Suporte N1/N2 em PowerShell](./suporte-ti-powershell/)** | Automação Windows / Help Desk | Diagnóstico completo de rede (DHCP/APIPA, Gateway, NAT, DNS, portas), inventário automático de estações (CSV/HTML) e auditoria de saúde/Event Viewer para anexar em chamados. |
| **[2. Service Desk GLPI em Docker](./lab-glpi-docker/)** | Gestão de Chamados & Ativos | Ambiente reproduzível `docker-compose` (GLPI + MariaDB + volumes persistentes) com fluxo operacional de triagem, SLA e inventário de equipamentos. |
| **[3. Arquitetura de Infraestrutura, MikroTik, Hardening & SQL](./arquitetura-infra-segura/)** | Redes, Segurança & Sistemas | Topologia corporativa segmentada (AD + pfSense/MikroTik + VLANs + DMZ + Wazuh SIEM), guia prático de configuração RouterOS (DHCP, NAT, VLAN, PPPoE, Firewall) e consultas SQL para diagnóstico de ERP/bancos. |

---

## Stack Técnica Demonstrada

- **Sistemas & Diretório:** Windows 10/11, Windows Server, Active Directory (AD), GPOs, NTFS, Linux (Ubuntu/Debian), PowerShell
- **Redes & Provedores (ISP):** TCP/IP, VLANs, VPN, DNS, DHCP, NAT, PPPoE, Firewall (**pfSense** e **MikroTik RouterOS**)
- **Segurança & Monitoramento:** Hardening de servidores e redes, **Wazuh SIEM**, análise de logs, resposta a incidentes (DFIR), IDS/IPS, WAF
- **Serviços & Operação:** Docker, GLPI, Apache, IIS, SQL básico para suporte de sistemas/ERP, documentação técnica operacional
