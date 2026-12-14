# Dotfiles para macOS

Minhas configurações de terminal, editor e ferramentas de desenvolvimento para preparar um Mac novo.

## Instalação

Em um Mac recém-formatado, instale as ferramentas de linha de comando com `xcode-select --install`. Depois, clone este repositório e execute o instalador.

```bash
git clone https://github.com/pqzin-sec/dotfiles.git "$HOME/dotfiles"
cd "$HOME/dotfiles"
bash install.sh
```

Abra um novo terminal para carregar o Zsh e selecione o perfil **Dotfiles** no iTerm2. O instalador vincula as configurações ao repositório e guarda uma cópia dos arquivos que substitui.

## O que tem

- **Homebrew e pipx** — aplicativos, fontes, linguagens e ferramentas de linha de comando.
- **Zsh** — plugins, aliases, funções e configuração do PATH.
- **iTerm2** — perfil com fontes, cores, atalhos e papel de parede.
- **VS Code** — preferências do editor, temas e lista de extensões.
- **Ferramentas locais** — integração com ADB, APKTool, JD-GUI e OpenVPN. O instalador baixa o [Blutter](https://github.com/worawit/blutter#environment-setup) do GitHub oficial e prepara um ambiente Python próprio para o comando `blutter`.

## Configurações pessoais

- **Projetos.** O comando `coding` lista os projetos em `~/Documents/Projects/`, e `coding nome-do-projeto` abre a pasta no VS Code. Use `DOTFILES_PROJECTS_DIR` para apontar para outra pasta.
- **VPN.** Restaure seu arquivo `.ovpn` do backup. O comando `ovpn` usa o perfil automaticamente quando há um único `.ovpn` em `~/Documents/Hacking/CTF/HackTheBox/`. Para escolher outro perfil, defina `DOTFILES_OVPN_CONFIG` com o caminho do arquivo.
- **Ferramentas locais.** Restaure seus arquivos de `~/Documents/Hacking/Tools/` do backup. Para usar outra pasta, defina `DOTFILES_TOOLS_DIR`.
- **Listas de palavras.** As variáveis `wordlist` e `wordlists` apontam por padrão para `~/Documents/Hacking/Payloads/Listas de palavras/`. Defina `DOTFILES_WORDLISTS_DIR` se guardar as listas em outro lugar.
- **Papel de parede.** Para usar outra imagem só no seu Mac, substitua `~/.config/iterm2/wallpaper/wallpaper.jpg`. O instalador preserva a imagem que já estiver lá.

Defina as variáveis de que precisar no seu `~/.zprofile` e abra um novo terminal. Por exemplo, para escolher um perfil de VPN específico, adicione:

```bash
export DOTFILES_OVPN_CONFIG="$HOME/caminho/para/meu-perfil.ovpn"
```
