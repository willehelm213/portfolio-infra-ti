# Lab Service Desk GLPI em Docker (Gestão de Chamados & Inventário)

Ambiente containerizado com **GLPI + MariaDB** configurado para fuso horário `America/Cuiaba`, persistência em volumes Docker e `healthcheck` no banco de dados.

## Como subir o ambiente

```bash
cp .env.example .env
# Edite as senhas no arquivo .env
docker compose up -d
```

Acesse `http://localhost:8080` e finalize o assistente de instalação apontando para o host `mariadb`.

## Fluxo Operacional de Suporte (Padrão N1/N2)

1. **Classificação e SLA:** categorizar chamados por impacto/urgência (ex.: *Rede/Conectividade*, *Active Directory/Acesso*, *ERP/Sistemas*, *Hardware/Impressora*).
2. **Inventário de Ativos:** vincular o chamado ao equipamento cadastrado (Serial/Patrimônio coletado via `Inventario-Estacao.ps1`).
3. **Diagnóstico e Evidência:** anexar a saída do `Diagnostico-Rede.ps1` ou logs do sistema no acompanhamento do ticket.
4. **Fechamento Documentado:** registrar **sintoma → causa raiz → ação corretiva** para alimentar a base de conhecimento interna.
