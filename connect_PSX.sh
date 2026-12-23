
#!/bin/bash

set -Eeuo pipefail

# ==========================================
# CONFIGURAÇÕES
# ==========================================

USUARIO_REMOTO="UsoGeral"
IP_SERVIDOR="10.2.184.170"
PASTA_REMOTA="/home/residencia/PSX"

SERVIDOR="${USUARIO_REMOTO}@${IP_SERVIDOR}:${PASTA_REMOTA}/"
DESTINO_SSH="${USUARIO_REMOTO}@${IP_SERVIDOR}"

PASTA_LOCAL="$HOME/Games/PSX"
CHAVE_SSH="$HOME/.ssh/id_ed25519"

APP_FLATPAK="net.pcsx2.PCSX2"

# ==========================================
# VERIFICAÇÕES INICIAIS
# ==========================================

echo "=========================================="
echo "       CONFIGURAÇÃO DO PCSX2"
echo "=========================================="

# Verifica o gerenciador de pacotes
if ! command -v dnf &>/dev/null; then
    echo "ERRO: Este script precisa de uma distribuição com DNF."
    exit 1
fi

# Instala dependências necessárias
if ! command -v sshfs &>/dev/null || \
   ! command -v ssh-copy-id &>/dev/null; then

    echo "Instalando dependências..."

    sudo dnf install -y fuse-sshfs openssh-clients
fi

# Verifica o Flatpak
if ! command -v flatpak &>/dev/null; then
    echo "ERRO: Flatpak não encontrado."
    exit 1
fi

# Verifica se o PCSX2 está instalado
if ! flatpak info "$APP_FLATPAK" &>/dev/null; then
    echo "ERRO: PCSX2 não encontrado no Flatpak."
    exit 1
fi

# ==========================================
# CONFIGURAÇÃO DA CHAVE SSH
# ==========================================

echo
echo "[1/5] Configurando autenticação SSH..."

mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"

if [[ ! -f "$CHAVE_SSH" ]]; then

    echo "Nenhuma chave Ed25519 encontrada."
    echo "Gerando uma nova chave SSH..."

    ssh-keygen -t ed25519 \
        -f "$CHAVE_SSH" \
        -N "" \
        -C "$USER@pcsx2"

elif [[ ! -f "${CHAVE_SSH}.pub" ]]; then

    echo "Chave pública ausente. Recuperando..."

    ssh-keygen -y -f "$CHAVE_SSH" > "${CHAVE_SSH}.pub"

fi

chmod 600 "$CHAVE_SSH"
chmod 644 "${CHAVE_SSH}.pub"

# ==========================================
# CADASTRO DA CHAVE NO SERVIDOR
# ==========================================

echo
echo "[2/5] Verificando autenticação no servidor..."

if ssh -o BatchMode=yes \
       -o ConnectTimeout=10 \
       "$DESTINO_SSH" true 2>/dev/null; then

    echo "Autenticação SSH por chave já configurada."

else

    echo "É necessário cadastrar a chave pública."
    echo "Na primeira configuração, será solicitada a senha do servidor."
    echo

    ssh-copy-id -i "${CHAVE_SSH}.pub" "$DESTINO_SSH"

fi

# ==========================================
# TESTE DA CONEXÃO
# ==========================================

echo
echo "[3/5] Testando conexão SSH..."

if ! ssh -o BatchMode=yes \
         -o ConnectTimeout=10 \
         "$DESTINO_SSH" true; then

    echo "ERRO: Não foi possível autenticar no servidor."
    exit 1
fi

echo "Conexão SSH estabelecida com sucesso!"

# ==========================================
# MONTAGEM DA PASTA REMOTA
# ==========================================

echo
echo "[4/5] Preparando diretório de arquivos..."

mkdir -p "$PASTA_LOCAL"

if mountpoint -q "$PASTA_LOCAL"; then

    echo "A pasta já está montada."

else

    echo "Conectando ao servidor via SSHFS..."

    sshfs "$SERVIDOR" "$PASTA_LOCAL" \
        -o reconnect,ServerAliveInterval=15,ServerAliveCountMax=3

fi

if ! mountpoint -q "$PASTA_LOCAL"; then
    echo "ERRO: Não foi possível montar a pasta remota."
    exit 1
fi

# ==========================================
# PERMISSÕES DO FLATPAK
# ==========================================

echo
echo "[5/5] Configurando acesso do PCSX2..."

flatpak override --user \
    --filesystem="$PASTA_LOCAL" \
    "$APP_FLATPAK"

echo
echo "=========================================="
echo " CONFIGURAÇÃO CONCLUÍDA!"
echo "=========================================="

# ==========================================
# INICIALIZAÇÃO DO PCSX2
# ==========================================

echo "Iniciando PCSX2..."

flatpak run "$APP_FLATPAK" "$@"

