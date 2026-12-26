# Timer para Omarchy

Escolha minutos e segundos na barra do Omarchy. Quando a contagem regressiva chega a zero, o Timer mostra uma notificação e aciona a tela de bloqueio do Omarchy cinco segundos depois.

## Instalação

Da raiz do repositório:

```sh
PLUGIN_DIR="$HOME/.config/omarchy/plugins/io.github.dullius.timer-omarchy"
mkdir -p "$PLUGIN_DIR"
cp -r manifest.json TimerWidget.qml Service.qml README.md LICENSE i18n "$PLUGIN_DIR/"
omarchy plugin validate "$PLUGIN_DIR"
omarchy-shell shell rescanPlugins
omarchy plugin enable io.github.dullius.timer-omarchy
```

Se o Timer ainda não aparecer na barra, use `omarchy bar put io.github.dullius.timer-omarchy --section right`.

## Uso

1. Clique no ícone de relógio da barra.
2. Digite de 0 a 99 minutos e de 0 a 59 segundos. Use Tab para trocar de campo. A primeira duração é de cinco minutos.
3. Clique em **Iniciar**. O Timer salva a duração usada e mostra o tempo restante em destaque no painel.
4. Para interromper a contagem ou impedir o bloqueio durante o aviso, reabra o Timer e clique em **Cancelar**.

A duração usada por último é lembrada ao reiniciar o shell. A contagem em andamento é encerrada se o serviço do plugin for recarregado.

## Dependências

Omarchy Shell com suporte a plugins de serviço e widgets de terceiros (4.5 ou 4.6+), Quickshell, Qt Quick LocalStorage com SQLite e os comandos nativos `omarchy-notification-send` e `omarchy-shell`. O plugin roda dentro do shell existente.

## Remoção

```sh
omarchy plugin disable io.github.dullius.timer-omarchy
omarchy plugin remove io.github.dullius.timer-omarchy
```
