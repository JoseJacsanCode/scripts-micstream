# scripts-micstream

Scripts em Bash para gerenciar o serviço do **Micstream** no Linux com **PipeWire**, automatizando o controle do serviço de usuário (`systemd --user`), ajustes de cancelamento de ruído e liberação/remoção das portas de rede no firewall.

## O que é o Micstream

O **Micstream** transforma um smartphone (Android ou iPhone com iOS 18+) em um microfone externo para o computador via **Wi-Fi** ou **USB** (USB disponível no Android), entregando áudio em até **32-bit float a 48 kHz** sem *downsampling* e com cancelamento de ruído local via **DeepFilterNet**. No Linux, o cliente registra um microfone virtual no **PipeWire** para uso em aplicações como Discord, Zoom, Google Meet e OBS.

## Pré-requisitos

- Linux com **PipeWire** em execução (`pactl` e `systemctl` disponíveis).
- Cliente e aplicativo **Micstream** instalados (o binário `micstream` no PATH para comandos de `status` e `set`).
- Opcional: `ufw` ou `firewalld` (com acesso `sudo`) para gerenciar automaticamente as portas **UDP 37718–37720**.

## Scripts incluídos

### `ativar-micstream.sh`

Verifica o ambiente PipeWire (instalando `pipewire-audio` via `pacman` caso detecte Arch Linux sem o pacote), libera as portas **UDP 37718–37720** no `ufw` ou `firewalld` se o firewall estiver ativo, gerencia a unidade de usuário `micstream` e aplica opções de áudio via `micstream set`.

- **Modos (`ACTION`):** `start` / `enable` (padrão), `restart`, `stop`, `disable`, `status`, `logs`.
- **Parâmetros de áudio opcionais:** `[on|off]` para `noise-suppression` e `[10-25]` para `attenuation-limit`.

## Ativação

```bash
./ativar-micstream.sh start           # Habilita, inicia o serviço e exibe o status
./ativar-micstream.sh start on 20     # Inicia com supressão de ruído ativa e limite de atenuação em 20 dB
./ativar-micstream.sh start off       # Inicia com supressão de ruído desativada
./ativar-micstream.sh status          # Consulta o status do Micstream / systemd
./ativar-micstream.sh logs            # Acompanha os logs do serviço em tempo real (journalctl --user)
./ativar-micstream.sh stop            # Para o serviço
```
## Desativação
```bash
./desativar-micstream.sh              # Para e desabilita o serviço no login (modo disable)
./desativar-micstream.sh stop         # Apenas para o serviço na sessão atual
./desativar-micstream.sh full         # Para, desabilita o serviço e fecha as portas UDP 37718-37720 no firewall
./desativar-micstream.sh status       # Exibe o estado atual (is-active / is-enabled)
```



