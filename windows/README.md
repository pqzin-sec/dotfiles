# Dotfiles para Windows

Configuração nativa para Windows 10/11 com PowerShell 7.2 ou superior. Não requer Git Bash nem WSL. Os scripts do Mac continuam separados.

## Instalação

O WinGet vem com o **Instalador de Aplicativo** da Microsoft Store. Em um PowerShell, instale PowerShell 7 e Git se ainda não tiver:

```powershell
winget install --id Microsoft.PowerShell --exact --source winget
winget install --id Git.Git --exact --source winget
```

Abra uma nova janela do **PowerShell 7**, clone o repo e instale:

```powershell
git clone https://github.com/pqzin-sec/dotfiles.git "$HOME/dotfiles"
Set-Location "$HOME/dotfiles"
./windows/install.ps1
```

Se o Windows bloquear scripts locais, habilite-os para seu usuário e execute novamente:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

Execute como usuário normal; os instaladores dos aplicativos podem solicitar elevação pelo UAC. Abra uma nova janela do Windows Terminal e selecione **Dotfiles**. Para usá-lo por padrão, escolha esse perfil em Configurações → Inicialização. A política de execução de uma organização pode impedir a execução de scripts mesmo após o comando acima.

Para apenas visualizar as etapas, sem instalar ou gravar configurações:

```powershell
./windows/install.ps1 -WhatIf
```

Etapas opcionais podem ser puladas: `-SkipPackages`, `-SkipTools`, `-SkipModules` e `-SkipVSCode`. Por exemplo, com programas e módulos já instalados:

```powershell
./windows/install.ps1 -SkipPackages -SkipTools -SkipModules
```

## Organização

| Pasta/arquivo | Função |
| --- | --- |
| `packages/packages.txt` | IDs WinGet e famílias PHP/Temurin resolvidas para a versão estável atual; instala ausentes e atualiza existentes |
| `packages/python.ps1`, `packages/nmap.ps1` | Versões estáveis dos sites oficiais, com verificação de assinatura digital |
| `powershell/` | Perfil, PATH, funções e aliases do PowerShell |
| `terminal/` | Fragmento com perfil Dotfiles, cores Dracula e transparência |
| `assets/wallpaper.gif` | GIF do Windows Terminal |
| `tools/` | Instalação via pipx da lista própria do Windows |
| `vscode/` | Ajustes Windows sobre as preferências e extensões compartilhadas |

O prompt é o simples do **PowerShell**. O **PSReadLine** fornece realce de sintaxe, sugestões do histórico, Tab com menu e pesquisa com as setas. O Terminal usa **Cascadia Mono** e o VS Code usa **Consolas**, sem instalação de fontes extras.

## Configurações e backups

O instalador adiciona um bloco ao `$PROFILE.CurrentUserAllHosts` do PowerShell 7, preservando o restante do arquivo. Esse bloco carrega as configurações do checkout: mudanças em `powershell/` passam a valer ao abrir outro terminal ou executar `update-profile`. Mantenha o repo no mesmo caminho ou execute novamente o instalador após movê-lo.

Arquivos de texto alterados recebem backup em `%LOCALAPPDATA%/dotfiles/backups/`. A reinstalação não cria backup quando o conteúdo é idêntico. Não são necessários links simbólicos nem Modo de Desenvolvedor.

O Windows Terminal recebe um [fragmento de configuração](https://learn.microsoft.com/windows/terminal/json-fragment-extensions), sem substituir seu `settings.json`. O GIF é copiado para `%LOCALAPPDATA%/dotfiles/terminal/wallpaper.gif` apenas se ainda não existir. Para trocar a imagem, substitua essa cópia local; ela é preservada nas reinstalações. Para mudar a imagem padrão para outros PCs, substitua `windows/assets/wallpaper.gif`.

O VS Code recebe uma configuração gerada das preferências compartilhadas com os ajustes de `windows/vscode/settings.json`. Preferências extras existentes são preservadas, incluindo campos internos de objetos. O caminho de compilador do Mac não é importado e as fontes são adaptadas. Para reaplicar essas preferências, execute novamente `windows/vscode/install.ps1`. Configurações anteriores ficam no backup.

## Atualização

Execute `update` no PowerShell configurado ou `./windows/update.ps1` diretamente. O comando atualiza os pacotes da lista, Python, Nmap, pipx, ferramentas Python, PSReadLine e extensões do VS Code. Não reaplica os arquivos de configuração. `winup` é um atalho para a mesma função. `update -WhatIf` apenas mostra as etapas; as opções `-Skip*` do instalador também estão disponíveis.

Os pacotes usam versões estáveis dos gerenciadores. A edição do Node.js já instalada é mantida. O Burp usa o pacote unificado `PortSwigger.BurpSuite`, compatível com Community e Professional; a licença Pro continua necessária. Python e Nmap consultam as versões estáveis nos sites oficiais, porque seus pacotes WinGet podem estar atrasados. Os instaladores oficiais só executam após a assinatura digital ser validada.

Versões antigas do Python não são desinstaladas, para preservar outros projetos. Os dotfiles selecionam uma instalação real do Python, evitando o alias da Microsoft Store. Nmap usa assistente gráfico e não altera Npcap ou parâmetros TCP/IP; se você ainda não tiver Npcap, instale-o separadamente para os recursos que dependem desse driver.

O JDK Temurin mais recente é selecionado em `JAVA_HOME` do usuário, para que JREs instalados como dependência de aplicativos não substituam o Java de desenvolvimento. Um `JAVA_HOME` pessoal que aponte para outra distribuição é preservado.

## Comandos

| Comando | Comportamento no Windows |
| --- | --- |
| `coding` / `coding projeto` | Lista objetos de diretório / abre o projeto no VS Code; Tab completa nomes |
| `mkcd 'pasta com espaços'` | Cria e entra na pasta |
| `ip` / `my-ip` | Endereços IPv4 das interfaces / IP público |
| `http 8000` | Serve a pasta atual em `127.0.0.1`; `http 8000 -Bind 0.0.0.0` permite acesso pela rede, sujeito ao firewall |
| `update` / `winup` | Instala/atualiza dependências gerenciadas pelos dotfiles sem reaplicar configurações |
| `l`, `ll`, `la`, `lsa` | Listagem visual com eza; `la`/`lsa` incluem ocultos |
| `bcat arquivo` | Exibe com bat |
| `home`, `cl`, `cls` | Vai para casa / limpa o terminal |
| `update-profile` | Recarrega as configurações do PowerShell |
| `ovpn [-Config caminho.ovpn]` | Executa OpenVPN em primeiro plano; requer PowerShell elevado |
| `add-host 127.0.0.1 exemplo.test` | Adiciona ao hosts do Windows, evita duplicatas exatas; requer PowerShell elevado e aceita `-WhatIf` |
| `apkpull pacote`, `pidcat pacote` | Copia APKs / filtra logs via ADB |
| `apktool`, `jdgui` | Executa os JARs pessoais com Java |
| `frida-init` | Prepara tipos e IntelliSense na pasta atual, preservando arquivos existentes |

`ls`, `cat`, `ipconfig`, `tree` e `curl.exe` mantêm seus comportamentos do Windows/PowerShell. `ls` e `cat` continuam retornando objetos; use `l` e `bcat` para apresentação. O instalador não troca aliases nativos por comandos que quebrariam pipelines de objetos.

## Caminhos pessoais

A pasta Documentos é resolvida pela API do Windows, incluindo redirecionamento para OneDrive. Para personalizar, crie `$HOME/.config/dotfiles/local.ps1` e defina somente as variáveis necessárias:

```powershell
$env:DOTFILES_PROJECTS_DIR = 'D:/Projects'
$env:DOTFILES_TOOLS_DIR = 'D:/Tools'
$env:DOTFILES_WORDLISTS_DIR = 'D:/Wordlists'
$env:DOTFILES_OVPN_CONFIG = 'D:/VPN/meu-perfil.ovpn'
```

Esse arquivo fica fora do repositório e carrega antes do cálculo dos caminhos. Os padrões são `Documentos/Projects`, `Documentos/Hacking/Tools` e `Documentos/Hacking/wordlists`. A VPN procura um único `.ovpn` em `Documentos/Hacking/VPN` quando nenhum perfil foi informado.

Restaure `Mobile/apktool.jar` e `Mobile/jdgui.jar` na pasta de ferramentas. Esses JARs não são baixados pelo instalador. `ANDROID_HOME`, `ANDROID_SDK_ROOT`, `JAVA_HOME` e `PIPX_BIN_DIR` são respeitados. ADB, Java e JADX são instalados nativamente; Frida usa pipx. Recursos específicos de cada ferramenta podem depender do suporte dela ao Windows.

## Fora desta versão

- **Docker:** instalado e configurado por fora.
- **Blutter:** excluído por escolha pessoal, incluindo dependências de compilação específicas dele.
- **WSL:** nenhuma distribuição ou integração é instalada/configurada.
- **iTerm2, Zsh, Oh My Zsh e plugins do Zsh:** substituídos por Windows Terminal, PowerShell e PSReadLine.
- **Ajustes do macOS:** `.hushlogin`, `.DS_Store`, Monaco e integração do iTerm2 não se aplicam.

Referências: [WinGet](https://learn.microsoft.com/windows/package-manager/winget/install), [Windows Terminal](https://learn.microsoft.com/windows/terminal/).

## Verificação local

```powershell
pwsh -NoProfile -File ./windows/tests/smoke.ps1
```

Os testes usam pastas temporárias e simulam a CLI do VS Code. Verificam sintaxe, backups, reinstalação, preservação do GIF pessoal, ajustes do editor, caminhos com espaços e `-WhatIf`. Não instalam programas nem alteram seus perfis reais. Execute em um processo separado como no exemplo, pois os testes carregam funções e caminhos de shell.
