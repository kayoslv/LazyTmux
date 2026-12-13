sudo tee /usr/local/bin/tmux > /dev/null << 'EOF'
#!/usr/bin/env bash

REAL_TMUX="/usr/bin/tmux"
RESURRECT_DIR="$HOME/.local/share/tmux/resurrect"
[ ! -d "$RESURRECT_DIR" ] && RESURRECT_DIR="$HOME/.tmux/resurrect"
RESTORE_SCRIPT="$HOME/.tmux/plugins/tmux-resurrect/scripts/restore.sh"
SAVE_SCRIPT="$HOME/.tmux/plugins/tmux-resurrect/scripts/save.sh"

list_snapshots() {
    echo "=== Snapshots Salvos ==="
    if [ -d "$RESURRECT_DIR" ] && ls "$RESURRECT_DIR"/tmux_resurrect_*.txt >/dev/null 2>&1; then
        ls -1t "$RESURRECT_DIR"/tmux_resurrect_*.txt | nl -w2 -s") " | sed "s|$RESURRECT_DIR/||g"
    else
        echo "Nenhum snapshot encontrado. Rode 'tmux save' primeiro."
    fi
}

load_snapshot() {
    local target="$1"
    if [ -z "$target" ]; then
        echo "Uso: tmux load <número ou nome_do_arquivo>"
        list_snapshots
        exit 1
    fi

    if [[ "$target" =~ ^[0-9]+$ ]]; then
        TARGET_FILE=$(ls -1t "$RESURRECT_DIR"/tmux_resurrect_*.txt 2>/dev/null | sed -n "${target}p")
    else
        TARGET_FILE="$RESURRECT_DIR/$target"
    fi

    if [ -f "$TARGET_FILE" ] && [ -f "$RESTORE_SCRIPT" ]; then
        ln -sf "$TARGET_FILE" "$RESURRECT_DIR/last"
        "$RESTORE_SCRIPT"
        echo "Snapshot restaurado: $(basename "$TARGET_FILE")"
    else
        echo "Erro: Snapshot '$target' não encontrado."
    fi
}

case "$1" in
    left)
        exec "$REAL_TMUX" split-window -hb -c "#{pane_current_path}"
        ;;
    right)
        exec "$REAL_TMUX" split-window -h -c "#{pane_current_path}"
        ;;
    top)
        exec "$REAL_TMUX" split-window -vb -c "#{pane_current_path}"
        ;;
    bottom|button)
        exec "$REAL_TMUX" split-window -v -c "#{pane_current_path}"
        ;;
    close)
        exec "$REAL_TMUX" kill-pane
        ;;
    save)
        if [ -f "$SAVE_SCRIPT" ]; then
            "$SAVE_SCRIPT"
            echo "Sessão e divisões salvas com sucesso!"
        else
            echo "Erro: tmux-resurrect não encontrado."
        fi
        ;;
    list)
        list_snapshots
        ;;
    load)
        load_snapshot "$2"
        ;;
    clean)
        if [ -d "$RESURRECT_DIR" ] && ls "$RESURRECT_DIR"/tmux_resurrect_*.txt >/dev/null 2>&1; then
            LATEST=$(ls -1t "$RESURRECT_DIR"/tmux_resurrect_*.txt | head -n 1)
            COUNT=$(ls -1 "$RESURRECT_DIR"/tmux_resurrect_*.txt | wc -l)
            if [ "$COUNT" -gt 1 ]; then
                ls -1t "$RESURRECT_DIR"/tmux_resurrect_*.txt | tail -n +2 | xargs rm -f
                ln -sf "$LATEST" "$RESURRECT_DIR/last"
                echo "Limpeza concluída! Mantido apenas o snapshot mais recente: $(basename "$LATEST")"
            else
                echo "Já existe apenas 1 snapshot salvo. Nada para limpar."
            fi
        else
            echo "Nenhum snapshot encontrado para limpar."
        fi
        ;;
    all)
        case "$2" in
            save)
                if [ -f "$SAVE_SCRIPT" ]; then
                    "$SAVE_SCRIPT"
                    echo "Todas as sessões, janelas e divisões foram salvas!"
                else
                    echo "Erro: tmux-resurrect não encontrado."
                fi
                ;;
            list)
                list_snapshots
                ;;
            load)
                load_snapshot "$3"
                ;;
            *)
                exec "$REAL_TMUX" "$@"
                ;;
        esac
        ;;
    exit)
        exec "$REAL_TMUX" kill-server
        ;;
    init)
        # Inicia uma nova sessão limpa (ou conecta se já houver uma ativa)
        exec "$REAL_TMUX" new-session -A -s main
        ;;
    restore)
        # Inicia o tmux e restaura a última sessão salva
        if ! "$REAL_TMUX" has-session 2>/dev/null; then
            "$REAL_TMUX" new-session -d -s main
            if [ -f "$RESTORE_SCRIPT" ]; then
                "$RESTORE_SCRIPT"
            fi
        fi
        exec "$REAL_TMUX" attach-session -t main
        ;;
    help)
        echo "=== Framework Tmux Customizado ==="
        echo "  tmux init           -> Inicia uma nova sessão limpa do tmux"
        echo "  tmux restore        -> Inicia o tmux e restaura a última sessão salva"
        echo "  tmux left           -> Abre divisão na esquerda"
        echo "  tmux right          -> Abre divisão na direita"
        echo "  tmux top            -> Abre divisão em cima"
        echo "  tmux bottom         -> Abre divisão embaixo (aceita 'button')"
        echo "  tmux close          -> Fecha a divisão atual"
        echo "  tmux save           -> Salva o estado atual"
        echo "  tmux all save       -> Salva todas as sessões e divisões"
        echo "  tmux list           -> Lista todos os snapshots salvos (numerados)"
        echo "  tmux all list       -> Mesmo que 'tmux list'"
        echo "  tmux load <num>     -> Restaura um snapshot pelo número da lista"
        echo "  tmux all load <num> -> Mesmo que 'tmux load <num>'"
        echo "  tmux clean          -> Apaga snapshots antigos (mantém só o último)"
        echo "  tmux exit           -> Fecha todo o servidor tmux"
        echo "  tmux help           -> Mostra este menu"
        ;;
    *)
        exec "$REAL_TMUX" "$@"
        ;;
esac
EOF
