# dotfiles

Minhas configurações de SO e apps, organizadas para restaurar uma máquina nova
em poucos comandos. Fonte de verdade para **Omarchy/Arch Linux** (principal),
com espaço para **macOS** e **Windows**.

## Estrutura

```
dotfiles/
├── install.sh                  # aplica o repo na máquina atual
├── POST-INSTALL.md             # o que fazer depois (logins, segredos, chaves)
├── linux/omarchy/
│   ├── settings.conf           # escolhas do Omarchy (agente, tema, browser, ...)
│   ├── home/                   # espelho de $HOME: symlinks um a um
│   ├── packages/
│   │   ├── pacman-explicit.txt # pacotes explícitos (pacman -Qqe)
│   │   └── omarchy-curated.txt # pacotes do repo curado do Omarchy
│   └── (macos/ e windows/ ficam na raiz: ver seções abaixo)
├── macos/                      # TODO: Brewfile + defaults + setup
├── windows/
│   ├── ahk/shortcuts.ahk       # AutoHotkey shortcuts
│   └── TODO: winget.json, PowerShell profile, Terminal settings
```

## O que está rastreado (Omarchy)

- **Hyprland**: `~/.config/hypr/*.lua` + `hyprsunset.conf` + `xdph.conf`
- **Omarchy**: `~/.config/omarchy/shell.json`, `defaults/{agent,dictation}`,
  hook `hooks/theme-set.d/10-owe-sync`
- **Neovim**: `~/.config/nvim` (exceto `lua/plugins/theme.lua`, gerado pelo tema)
- **Git**: `~/.config/git/config` (identidade, aliases, credential helper do `gh`)
- **Shell**: `~/.bashrc`, `~/.profile`, `~/.bash_profile`, `~/.XCompose`
- **Custom**: `~/.local/bin/omarchy-agent-usage-hermes-native` +
  `~/.config/systemd/user/omarchy-hermes-native-usage.{service,path}`
  (faz o painel de agentes do Omarchy contar o uso do Hermes via OpenCode Go)
- **Pacotes**: lista explícita do pacman, curados do Omarchy, escolhas padrão
  (`settings.conf`)

Não rastreado de propósito: `~/.local/state`, `~/.cache`, temas/terminais
gerados por `omarchy theme set` (alacritty/foot/ghostty/kitty/btop), histórico,
`~/.config/gh` e qualquer segredo (`.env`, tokens, chaves SSH), `~/.hermes`
(fica no repo `hermes-home`).

## Restaurar uma máquina Omarchy nova

```bash
# 1. Autenticar no GitHub (instala o gh se precisar: omarchy install cli github-cli)
gh auth login

# 2. Clonar
gh repo clone marcelinosandroni/dotfiles ~/dotfiles

# 3. Aplicar
cd ~/dotfiles
./install.sh omarchy --dry-run   # confere o que vai fazer
./install.sh omarchy             # instala pacotes, linka configs, aplica padrões
```

`install.sh` faz backup dos arquivos existentes em
`~/.local/state/dotfiles/backup/<timestamp>/` antes de trocar por symlinks.
Opções: `--skip-packages`, `--link-only`, `--dry-run`.

Depois siga o `POST-INSTALL.md` (login do agente, Hermes, SSH, apps).

## Usar no dia a dia

Os arquivos em `~/.config/...` viram symlinks para este repo; editar o config
normalmente já altera o repo. Para salvar:

```bash
cd ~/dotfiles && git status && git commit -am "config: ..." && git push
```

Em outra máquina já configurada: `cd ~/dotfiles && git pull`.

## Adicionar um arquivo novo ao repo

```bash
mkdir -p ~/dotfiles/linux/omarchy/home/.config/<app>
mv ~/.config/<app>/<arquivo> ~/dotfiles/linux/omarchy/home/.config/<app>/
ln -s ~/dotfiles/linux/omarchy/home/.config/<app>/<arquivo> ~/.config/<app>/<arquivo>
cd ~/dotfiles && git add -A && git commit -m "config: add <app>"
```

## macOS / Windows

Ainda são placeholders (veja `macos/README.md` e `windows/README.md`). O plano
é Brewfile + `defaults` para macOS e `winget.json` + perfil PowerShell +
Windows Terminal para Windows.
