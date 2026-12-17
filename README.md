# Dotfiles para macOS e Windows

Minhas configurações de terminal, editor e ferramentas de desenvolvimento. A instalação do macOS está na raiz; a versão nativa para Windows e PowerShell está em [`windows/`](windows/README.md).

## Instalação no macOS

Em um Mac recém-formatado, instale as ferramentas de linha de comando com `xcode-select --install`. Depois, clone este repositório e execute o instalador.

```bash
git clone https://github.com/pqzin-sec/dotfiles.git "$HOME/dotfiles"
cd "$HOME/dotfiles"
bash install.sh
```

Abra um novo terminal para carregar o Zsh e selecione o perfil **Dotfiles** no iTerm2. O instalador vincula as configurações ao repositório e guarda uma cópia dos arquivos que substitui.

### Instalar só o Zsh

Na raiz do repositório, execute `bash zsh/install.sh` e abra outro terminal. Se o macOS solicitar as Command Line Tools, conclua a instalação e rode o comando novamente.

O script usa o Zsh e o curl do macOS e o Git das Command Line Tools. Ele instala o Homebrew se necessário e inclui bat, eza, OpenVPN, Python, Node.js, OpenJDK, Android Platform Tools, VS Code e Hack Nerd Font. Selecione a fonte no terminal para ver os ícones. As funções que usam APKTool, JD-GUI, Blutter ou Frida dependem de configuração separada.

### Quando outra conta administra o Homebrew

Se faltar permissão de escrita ou a instalação falhar, o instalador verifica quais pacotes ainda faltam. A última linha mostra um único comando para a conta com permissão no Homebrew. Por exemplo, se faltarem apenas bat e eza, o comando será `brew install bat eza`.

Execute o comando exibido sem `sudo`. Depois, volte à sua conta e repita a instalação original. Se todos os pacotes já estiverem disponíveis e o diretório do Homebrew for somente leitura, o script continua sem atualizar pacotes. Fontes instaladas na pasta pessoal da outra conta podem precisar de instalação local.

## O que tem no macOS

- **Homebrew e pipx** — aplicativos, fontes, linguagens e ferramentas de linha de comando.
- **Zsh** — plugins, aliases, funções e configuração do PATH.
- **iTerm2** — perfil com fontes, cores, atalhos e papel de parede.
- **VS Code** — preferências do editor, temas e lista de extensões.
- **Ferramentas locais** — integração com ADB, APKTool, JD-GUI e OpenVPN. O instalador baixa o [Blutter](https://github.com/worawit/blutter#environment-setup) do GitHub oficial e prepara um ambiente Python próprio para o comando `blutter`.

## Uso e configurações pessoais no macOS

- **Projetos.** O comando `coding` lista os projetos em `~/Documents/Projects/`, e `coding nome-do-projeto` abre a pasta no VS Code. Use `DOTFILES_PROJECTS_DIR` para apontar para outra pasta.
- **VPN.** Restaure seu arquivo `.ovpn` do backup. O comando `ovpn` usa o perfil automaticamente quando há um único `.ovpn` em `~/Documents/Hacking/CTF/HackTheBox/`. Para escolher outro perfil, defina `DOTFILES_OVPN_CONFIG` com o caminho do arquivo.
- **Ferramentas locais.** Restaure seus arquivos de `~/Documents/Hacking/Tools/` do backup. Para usar outra pasta, defina `DOTFILES_TOOLS_DIR`.
- **Wordlists.** As variáveis `wordlist` e `wordlists` apontam por padrão para `~/Documents/Hacking/wordlists/`. Defina `DOTFILES_WORDLISTS_DIR` se guardar as listas em outro lugar.
- **Papel de parede.** Para usar outra imagem só no seu Mac, substitua `~/.config/iterm2/wallpaper/wallpaper.jpg`. O instalador preserva a imagem que já estiver lá.

Defina as variáveis de que precisar no seu `~/.zprofile` e abra um novo terminal. Por exemplo, para escolher um perfil de VPN específico, adicione:

```bash
export DOTFILES_OVPN_CONFIG="$HOME/caminho/para/meu-perfil.ovpn"
```

## Instalação no Windows

Use o **PowerShell 7.2+** e o **WinGet** (Instalador de Aplicativo da Microsoft Store). Se necessário, instale PowerShell 7 e Git:

```powershell
winget install --id Microsoft.PowerShell --exact --source winget
winget install --id Git.Git --exact --source winget
```

Abra o PowerShell 7 e execute:

```powershell
git clone https://github.com/pqzin-sec/dotfiles.git "$HOME/dotfiles"
Set-Location "$HOME/dotfiles"
.\windows\install.ps1
```

O instalador instala o que faltar e atualiza os programas gerenciados pelo repo. Usa WinGet, Python e Nmap dos sites oficiais, pipx e PSReadLine com o prompt simples do PowerShell. O Burp usa o instalador unificado, compatível com a licença Pro. Nmap pode abrir um assistente de instalação; seus drivers Npcap e ajustes TCP/IP são preservados.

Abra outro Windows Terminal e escolha **Dotfiles**: o perfil usa Cascadia Mono, cores Dracula e `windows/assets/wallpaper.gif`. O VS Code usa Consolas. O perfil padrão atual é preservado. As preferências extras do VS Code e o perfil existente do PowerShell também são mantidos, com backups em `%LOCALAPPDATA%/dotfiles/backups/`.

Para simular, execute `.\windows\install.ps1 -WhatIf`. Se scripts locais estiverem bloqueados, use `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`. Consulte o [guia completo do Windows](windows/README.md) para opções e personalização.

**Caminhos no Windows:** `Documentos/Projects`, `Documentos/Hacking/Tools`, `Documentos/Hacking/wordlists` e `Documentos/Hacking/VPN`. A pasta Documentos é resolvida pelo Windows. As variáveis `DOTFILES_*` permitem mudar esses padrões.

**Comandos:** `coding`, `mkcd`, `ip`, `my-ip`, `http`, `ovpn`, `add-host`, `apkpull`, `pidcat`, `apktool`, `jdgui` e `frida-init`. `l`/`la` usam eza; `bcat` usa bat. `ls` e `cat` preservam os objetos nativos do PowerShell.

**Docker é instalado por fora. Blutter e integração com WSL não estão incluídos no Windows.**

## Atualização

No Windows ou macOS, abra um terminal configurado e execute:

```text
update
```

O comando instala dependências ausentes e atualiza os pacotes do repo, ferramentas Python, componentes do shell e extensões do VS Code, sem reaplicar seus arquivos de configuração. `winup` (Windows) e `brewup` (Mac) chamam a mesma função. No Windows, `update -WhatIf` simula as etapas e as opções `-SkipPackages`, `-SkipTools`, `-SkipModules` e `-SkipVSCode` permitem selecionar o que atualizar.

No macOS, o script reaproveita as ferramentas do Android SDK, o iTerm em `~/Applications` e o VS Code em `/Applications` ou `~/Applications`. Também aproveita o Docker CLI do Docker Desktop se a fórmula do Homebrew estiver ausente. O VS Code atualiza o próprio aplicativo, e `update` verifica as extensões instaladas antes de instalar as que faltam. Se alguma etapa falhar, o script tenta as demais e retorna um erro ao final.

Se já houver um `frida` de outra instalação em uso no macOS, o script usa esse executável e pula o `frida-tools` no pipx.

Usamos versões estáveis disponíveis nos gerenciadores, sem fixar versões antigas. Python e Nmap no Windows consultam os sites oficiais. Atualizações maiores podem exigir ajustes nos seus projetos; versões antigas do Python não são desinstaladas. Alterações locais em checkouts de plugins e do Blutter no Mac são preservadas.
