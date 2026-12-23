#!/bin/bash

SENHA="awonolugbe"
SERVIDOR="UsoGeral@10.2.184.170:/home/residencia/PSX/"
PASTA_LOCAL="/home/$USER/Games/PSX"

# Cria a pasta local se não existir
mkdir -p "$PASTA_LOCAL"


if ! mountpoint -q "$PASTA_LOCAL"; then
    echo "$SENHA" | sshfs -o password_stdin,reconnect,ServerAliveInterval=15 "$SERVIDOR" "$PASTA_LOCAL"
fi

# Inicia o PCSX2 (Flatpak)
flatpak run net.pcsx2.PCSX2 "$@"
