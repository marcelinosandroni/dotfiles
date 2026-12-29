# POST-INSTALL — depois de rodar `./install.sh omarchy`

Segredos não ficam no repo. Numa máquina nova, refaça os logins:

## GitHub
- `gh auth login` (escopos: `repo, read:org, gist, workflow`)
- `gh auth setup-git` (já é o credential helper do `~/.config/git/config`)
- Chaves SSH: gere/restaure `~/.ssh/id_ed25519` e adicione em
  https://github.com/settings/keys

## Agente padrão (Hermes)
- O Hermes é instalado pelo Omarchy: `omarchy default agent hermes`
  (abre o instalador do app Hermes Desktop e deixa `hermes` no PATH).
- Depois reautentique o Hermes/modelo: `hermes setup` ou `hermes auth add ...`.
- `~/.config/omarchy/defaults/agent` já vem com `hermes`.

## App de ditado (Superwhisper)
- Login no app e ajuste do modelo nos prompts dele.

## Login automático em desktop
- Chrome: entre na conta (sincroniza extensões, senhas e flags).
- Obsidian: abra o vault (`~/obsidian-main-vault` ou re-clone `obsidian-main-vault`).
- `opencode` / `hermes` / Claude: refazer login de cada conta.

## Hermes home (repo separado)
- `gh repo clone marcelinosandroni/hermes-home ~/.hermes` (ou copie o que precisa);
  reautentique o provider e as chaves em `~/.hermes/.env`.

## Confirmar
```bash
gh auth status
hermes --version
omarchy default agent            # esperado: hermes
omarchy theme                    # esperado: tokyo-night
hyprctl configerrors             # deve ser vazio
systemctl --user is-active omarchy-hermes-native-usage.path   # active
```
