# LazyTmux

Utilize o **tmux** de forma mais prática, intuitiva e simplificada diretamente pelo terminal, sem precisar decorar atalhos de teclado complicados e com suporte nativo a salvar e restaurar suas sessões.

Feito em **Shell Script puro**, leve e sem dependências pesadas.

---

## Pré-requisitos

Certifique-se de ter o **tmux** e o **git** instalados no seu sistema:

* **Gentoo:**
  ```bash
  sudo emerge --ask app-misc/tmux dev-vcs/git
  ```
* **Debian / Ubuntu:**
  ```bash
  sudo apt update && sudo apt install -y tmux git
  ```
* **Arch Linux:**
  ```bash
  sudo pacman -S tmux git
  ```

---

## Instalação Rápida

Siga os passos abaixo para baixar e ativar o **LazyTmux** globalmente no seu sistema:

### 1. Clone o repositório
```bash
git clone https://github.com/kayoslv/LazyTmux.git
cd LazyTmux
```

### 2. Instale o plugin `tmux-resurrect` (motor de save/restore)
```bash
mkdir -p ~/.tmux/plugins
git clone https://github.com ~/.tmux/plugins/tmux-resurrect
```

### 3. Configure o `~/.tmux.conf`
Adicione o suporte ao plugin e à captura do conteúdo das telas:
```bash
echo "run-shell ~/.tmux/plugins/tmux-resurrect/resurrect.tmux" >> ~/.tmux.conf
echo "set -g @resurrect-capture-pane-contents 'on'" >> ~/.tmux.conf
```

### 4. Instale o `LazyTmux.sh` como comando global
Copie o script para `/usr/local/bin/tmux` e dê permissão de execução:
```bash
sudo cp LazyTmux.sh /usr/local/bin/tmux
sudo chmod +x /usr/local/bin/tmux
```

Pronto! Agora você pode chamar os comandos do **LazyTmux** de qualquer lugar do terminal.

---

## Como Usar

### Iniciar e Encerrar
* `tmux init` — Inicia uma nova sessão limpa do tmux.
* `tmux restore` — Inicia o tmux restaurando a última sessão salva.
* `tmux exit` — Fecha tudo e encerra o servidor do tmux.
* `tmux help` — Exibe o menu de ajuda com todos os comandos.

### Dividir a Tela
* `tmux left` — Abre uma nova divisão à esquerda.
* `tmux right` — Abre uma nova divisão à direita.
* `tmux top` — Abre uma nova divisão em cima.
* `tmux bottom` — Abre uma nova divisão embaixo (também aceita `tmux button`).
* `tmux close` — Fecha apenas a divisão onde você está no momento.

### Salvar e Gerenciar Snapshots
* `tmux save` (ou `tmux all save`) — Salva o layout, diretórios e estado atual.
* `tmux list` (ou `tmux all list`) — Lista todos os snapshots salvos de forma numerada.
* `tmux load <num>` (ou `tmux all load <num>`) — Restaura um snapshot específico pelo número da lista (ex: `tmux load 2`).
* `tmux clean` — Apaga os snapshots antigos e mantém apenas o mais recente.

*(Nota: Todos os comandos originais e flags nativas do `tmux` continuam funcionando normalmente).*

---

## Créditos

---

## Créditos e Agradecimentos

Este projeto funciona como uma camada de simplificação em cima de ferramentas incríveis criadas pela comunidade open-source:

* **[tmux](https://github.com/tmux/tmux.git)** — O multiplexador de terminais que torna tudo isso possível.
* **[tmux-resurrect](https://github.com/tmux-plugins/tmux-resurrect.git)** (criado por [Bruno Sutic](https://github.com/bruno-)) — O plugin responsável por persistir e restaurar sessões, layouts e conteúdos das telas.

## Licença

Distribuído sob a licença **MIT**. Veja o arquivo `LICENSE` para mais detalhes.
