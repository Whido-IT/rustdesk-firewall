#!/bin/bash

# rustdesk-firewall.sh
# 17/05/2026 - 10:38
# yuri

# Esse script deve ser usado antes da instalação do rustdesk em um ubuntu server
# com o ufw.

# Ele automatiza a configuração de regras de filtragem do firewall, deixando as portas
# corretas já abertas, evitando problemas de conexão com os clientes rustdesk.


PORTAS=(
	"22/tcp"
	"80/tcp"
	"53/tcp"
	"443/tcp"
	"853/tcp"
	"953/tcp"
	"8000/tcp"
	"21114/tcp"
    "21115/tcp"
    "21116/tcp"
    "21117/tcp"
    "21118/tcp"
    "21119/tcp"
	"21116/udp"
)



if [[ $EUID -ne 0 ]]; then
    echo "Este script precisa ser executado como root."
    echo "Use: sudo $0"
    exit 1
fi


if ! command -v ufw &> /dev/null; then
    echo "UFW não está instalado."
    echo "Instale com:"
    echo "apt update && apt install -y ufw"
    exit 1
fi


UFW_STATUS=$(ufw status | head -n1)

if [[ "$UFW_STATUS" == *"inactive"* ]]; then
    echo "⚠️ UFW está inativo. Ativando..."

    ufw --force enable

    if [[ $? -ne 0 ]]; then
        echo "Falha ao ativar o UFW."
        exit 1
    fi

    echo "UFW ativado."
fi


echo "Verificando portas..."

for PORTA in "${PORTAS[@]}"; do

    if ufw status | grep -qw "$PORTA"; then
        echo "Porta $PORTA já está liberada."
    else
        echo "Liberando porta $PORTA..."
        ufw allow "$PORTA"
    fi

done

ufw default allow outgoing 2>&1 /dev/null
ufw default deny incoming 2>&1 /dev/null

ufw app list
ufw status numbered
