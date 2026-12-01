# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

source /usr/share/cachyos-zsh-config/cachyos-config.zsh

# O cachyos-config fixa ENABLE_CORRECTION="true", e com isso o oh-my-zsh liga
# `correct_all` (o prompt "zsh: correct 'x' to 'y' [nyae]?"). Não dá para
# sobrescrever a variável antes do source, então desliga as opções depois.
unsetopt correct correct_all

# Sem BEL: o zsh não apita em erro de edição, completação ou histórico.
unsetopt beep hist_beep list_beep

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# nvm
source /usr/share/nvm/init-nvm.sh

# uv
eval "$(uv generate-shell-completion zsh)"



# Added by Antigravity CLI installer
export PATH="/home/goku/.local/bin:$PATH"

# ══════════════════════════════════════════════════════════════════════════════
#  gh — a conta certa por repositório
# ══════════════════════════════════════════════════════════════════════════════
#
# O PROBLEMA
# ----------
# Há duas contas github.com logadas nesta máquina (hoje: `maraal` e
# `lucasmaraal`). O `gh` guarda UMA conta ativa por host em
# ~/.config/gh/hosts.yml, e `gh auth switch` é GLOBAL — não existe configuração
# de conta por repositório. Trabalhando em dois repositórios em paralelo, a
# conta ativa vira debaixo da sessão.
#
# E o sintoma é traiçoeiro, porque NÃO se parece com um problema de permissão:
#
#     gh pr view 99
#     GraphQL: Could not resolve to a Repository with the name 'dono/repo'.
#
# Isso lê como "esse PR não existe" ou "errei o nome do repo". Quem está no
# teclado (pessoa ou agente) vai conferir o número do PR, conferir o remote,
# conferir se o PR foi apagado — tudo certo — antes de desconfiar da IDENTIDADE.
# Já custou várias idas e vindas. A dica no fim deste arquivo existe para
# encurtar isso para uma linha.
#
# NÃO É SÓ O `gh`. O credential helper do git é `!gh auth git-credential`, então
# `git push`/`fetch` seguem a mesma conta ativa e falham com
# `remote: Repository not found`. Num repo em que AS DUAS contas escrevem, é
# pior: o push funciona e sobe com a identidade errada, sem erro nenhum.
#
# COMO ESTA FUNÇÃO RESOLVE
# ------------------------
# Cada repositório declara de quem ele é, no seu próprio .git/config:
#
#     git config gh.account lucasmaraal
#
# Guarda só o NOME da conta — nunca um token. O token é buscado do cofre do
# próprio gh na hora da chamada (`gh auth token --user <conta>`), então nada
# novo é gravado em disco e nada vaza para dentro do repositório.
#
# `GH_TOKEN` é o mecanismo, e foi o único que funcionou de fato: `GH_CONFIG_DIR`
# apontando para um segundo diretório de config devolve HTTP 401, porque o gh
# resolve o token pelo chaveiro do sistema (kwallet), que é compartilhado. Não
# vale a pena tentar de novo.
#
# PARA O GIT (push/fetch), a mesma coisa se faz por repositório assim:
#
#     git config credential.helper ""
#     git config --add credential.helper \
#       '!f(){ GH_TOKEN=$(gh auth token --user lucasmaraal) gh auth git-credential "$@"; }; f'
#
# O primeiro valor VAZIO é essencial: credential helpers são ADITIVOS, e sem
# limpar a lista o helper global responde primeiro e a falha continua igual.
#
# CUSTO: uma chamada extra a `gh auth token` por invocação (~50ms). Como toda
# chamada ao gh já vai à rede, não vale a complexidade de um cache.
# ------------------------------------------------------------------------------

# Lista as contas logadas (uma por linha). Silenciosa se o gh não souber responder.
_gh_contas() {
  command gh auth status --json hosts --jq '.hosts[][] | .login' 2>/dev/null
}

# Nome da conta ativa globalmente, ou vazio.
_gh_conta_ativa() {
  command gh auth status --json hosts --jq '.hosts[][] | select(.active) | .login' 2>/dev/null
}

# Dica impressa APENAS quando um `gh` sem pin falhou e há mais de uma conta.
# Não intercepta stdout: roda depois, olhando só o código de saída — então nunca
# atrapalha pipes, --json, ou saída interativa.
_gh_dica_conta_errada() {
  local contas ativa n
  contas="$(_gh_contas)"
  [[ -n "$contas" ]] || return 0
  n=$(print -r -- "$contas" | grep -c .)
  (( n > 1 )) || return 0   # uma conta só: a falha é outra coisa, fica quieto.
  ativa="$(_gh_conta_ativa)"

  print -u2 -r -- ""
  print -u2 -r -- "  ┌─ gh falhou, e há ${n} contas logadas nesta máquina ─────────────────────"
  print -u2 -r -- "  │  ativa agora : ${ativa:-<desconhecida>}"
  print -u2 -r -- "  │  disponíveis : $(print -r -- "$contas" | paste -sd' ')"
  print -u2 -r -- "  │"
  print -u2 -r -- "  │  ATENÇÃO: 'Could not resolve to a Repository' e 'Repository not found'"
  print -u2 -r -- "  │  quase sempre significam CONTA ERRADA aqui — não repo errado, não PR"
  print -u2 -r -- "  │  apagado. Confira a identidade antes de duvidar do alvo."
  print -u2 -r -- "  │"
  print -u2 -r -- "  │  Para fixar este repositório de uma vez (grava só o nome, nunca o token):"
  print -u2 -r -- "  │      git config gh.account <conta>"
  print -u2 -r -- "  │  Depois disso, este wrapper usa a conta certa sozinho."
  print -u2 -r -- "  │"
  print -u2 -r -- "  │  Para trocar a conta global (afeta TODOS os repositórios):"
  print -u2 -r -- "  │      gh auth switch --user <conta>"
  print -u2 -r -- "  └────────────────────────────────────────────────────────────────────────"
  print -u2 -r -- ""
}

gh() {
  emulate -L zsh

  # (1) Token explícito no ambiente manda mais que tudo. Se alguém já definiu
  #     GH_TOKEN/GITHUB_TOKEN de propósito, sai da frente.
  if [[ -n "${GH_TOKEN:-}" || -n "${GITHUB_TOKEN:-}" ]]; then
    command gh "$@"
    return $?
  fi

  # (2) `gh auth ...` É a gestão de contas. Forçar um token aqui faria
  #     `gh auth status` mentir (reportaria "via GH_TOKEN") e `gh auth switch`
  #     parecer não ter efeito. Passa direto, sempre.
  if [[ "${1:-}" == "auth" ]]; then
    command gh "$@"
    return $?
  fi

  local conta
  conta="$(command git config --get gh.account 2>/dev/null)"

  # (3) Repositório sem pin (ou fora de um repo): comportamento normal do gh.
  #     Se falhar E houver mais de uma conta, explica o que provavelmente houve.
  if [[ -z "$conta" ]]; then
    command gh "$@"
    local rc=$?
    (( rc != 0 )) && _gh_dica_conta_errada
    return $rc
  fi

  # (4) Com pin: busca o token dessa conta no cofre do gh.
  local token
  if ! token="$(command gh auth token --user "$conta" 2>/dev/null)" || [[ -z "$token" ]]; then
    print -u2 -r -- ""
    print -u2 -r -- "  ┌─ gh: este repositório está fixado na conta '${conta}' ────────────────"
    print -u2 -r -- "  │  ...mas não consegui pegar o token dela."
    print -u2 -r -- "  │"
    print -u2 -r -- "  │  Contas logadas: $(_gh_contas | paste -sd' ' || print -n '<nenhuma>')"
    print -u2 -r -- "  │  Pin lido de   : .git/config → gh.account = ${conta}"
    print -u2 -r -- "  │"
    print -u2 -r -- "  │  Causas prováveis, em ordem:"
    print -u2 -r -- "  │    1. essa conta não está logada  →  gh auth login --user ${conta}"
    print -u2 -r -- "  │    2. o nome no pin está errado   →  git config gh.account <conta>"
    print -u2 -r -- "  │    3. o pin não serve mais        →  git config --unset gh.account"
    print -u2 -r -- "  │"
    print -u2 -r -- "  │  NÃO rodei o comando, de propósito: rodar com a conta errada é pior"
    print -u2 -r -- "  │  que não rodar — num repo compartilhado ele passaria, com a"
    print -u2 -r -- "  │  identidade errada e sem erro nenhum."
    print -u2 -r -- "  └────────────────────────────────────────────────────────────────────────"
    print -u2 -r -- ""
    return 1
  fi

  GH_TOKEN="$token" command gh "$@"
}
