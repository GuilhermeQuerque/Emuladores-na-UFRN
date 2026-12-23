# Preparando o PCSX2 no Linux

Este guia explica como configurar o PCSX2 no Linux para acessar os arquivos disponibilizados em um servidor remoto da rede UFRN.

O objetivo é permitir que o emulador acesse diretamente a pasta compartilhada do servidor, onde ficam armazenados os arquivos do PlayStation 2, incluindo as ROMs e a BIOS.

A configuração utiliza SSHFS para montar a pasta remota no sistema local e autenticação SSH por chave pública para automatizar as conexões.

Após a configuração inicial, será possível iniciar o PCSX2 normalmente pelo menu de aplicativos, sem precisar montar manualmente a pasta do servidor.

## 1. Instalação do PCSX2

Instale o PCSX2 diretamente pelo Flatpak.

O identificador do aplicativo utilizado na configuração é:

```text
net.pcsx2.PCSX2
```

## 2. Configuração inicial

Após instalar o emulador, execute o script `connect_PSX.sh`:

```bash
chmod +x connect_PSX.sh
./connect_PSX.sh
```

Esse script realiza toda a configuração inicial do ambiente.

### O que o script configura?

- Verifica e instala as dependências necessárias (`sshfs` e `openssh-clients`).
- Verifica se o PCSX2 está instalado pelo Flatpak.
- Cria o diretório `~/.ssh`, caso não exista.
- Verifica se já existe uma chave SSH Ed25519 e cria uma caso necessário.
- Cadastra a chave pública no servidor remoto utilizando `ssh-copy-id`.
- Testa a autenticação SSH sem senha.
- Cria o diretório local `~/Games/PSX`.
- Monta a pasta remota utilizando SSHFS.
- Libera o acesso permanente à pasta para o PCSX2 Flatpak.
- Inicia o emulador.

### Autenticação SSH

Na primeira execução, o script poderá solicitar a senha da conta utilizada no servidor para cadastrar a chave pública.

Também poderá ser necessário confirmar a identidade do servidor SSH na primeira conexão.

Depois que a chave pública estiver cadastrada, as próximas conexões serão realizadas automaticamente, sem solicitar novamente a senha da conta remota.

A chave privada permanece armazenada localmente em:

```text
~/.ssh/id_ed25519
```

A chave pública correspondente fica em:

```text
~/.ssh/id_ed25519.pub
```

**Importante:** não compartilhe sua chave privada. Somente a chave pública deve ser enviada ao servidor.

## 3. Configurando o script de inicialização

Para permitir que o PCSX2 seja iniciado automaticamente com a conexão ao servidor, disponibilize o script `iniciar-pcsx2.sh` no diretório de executáveis do usuário.

Crie o diretório, caso ainda não exista:

```bash
mkdir -p ~/.local/bin
```

Copie o script:

```bash
cp iniciar-pcsx2.sh ~/.local/bin/iniciar-pcsx2.sh
```

Conceda permissão de execução:

```bash
chmod +x ~/.local/bin/iniciar-pcsx2.sh
```

O script será responsável por:

1. Criar o diretório local, caso não exista.
2. Verificar se a pasta remota já está montada.
3. Conectar ao servidor utilizando SSHFS caso necessário.
4. Iniciar o PCSX2 pelo Flatpak.

Como a autenticação SSH já foi configurada na etapa anterior, não será necessário informar a senha do servidor durante a inicialização cotidiana.

## 4. Configurando o atalho do PCSX2

Para que o menu de aplicativos utilize o novo script de inicialização, copie o arquivo `.desktop` para o diretório de aplicações do usuário.

Crie o diretório, caso necessário:

```bash
mkdir -p ~/.local/share/applications
```

Copie o atalho:

```bash
cp net.pcsx2.PCSX2.desktop ~/.local/share/applications/net.pcsx2.PCSX2.desktop
```

Confira se a propriedade `Exec` aponta para o script instalado:

```ini
Exec=/home/SEU_USUARIO/.local/bin/iniciar-pcsx2.sh %f
```

Substitua `SEU_USUARIO` pelo nome da sua conta no Linux.

Confira também se a propriedade `Terminal` possui um valor válido:

```ini
Terminal=true
```

O terminal permite acompanhar as mensagens do script durante a conexão com o servidor.

## 5. Utilização

Após concluir todas as etapas, basta iniciar o PCSX2 pelo menu de aplicativos.

O processo de inicialização será:

1. O atalho executa `iniciar-pcsx2.sh`.
2. O script verifica se o diretório remoto já está montado.
3. Caso não esteja, realiza a conexão SSH utilizando a chave cadastrada.
4. O SSHFS disponibiliza os arquivos do servidor no diretório local.
5. O PCSX2 é iniciado pelo Flatpak.

Os arquivos do servidor ficam disponíveis localmente em:

```text
~/Games/PSX
```

## 6. Considerações finais

A configuração inicial precisa ser realizada apenas uma vez por usuário e instalação do PCSX2.

Nas próximas utilizações, basta iniciar o emulador pelo atalho configurado.

A pasta `~/Games/PSX` funciona como ponto de acesso aos arquivos armazenados no servidor remoto. Portanto, seu funcionamento depende da disponibilidade do servidor e da conexão com a rede da UFRN.

Caso a autenticação SSH apresente problemas, será necessário verificar o cadastro da chave pública no servidor e as permissões dos arquivos em `~/.ssh`.
