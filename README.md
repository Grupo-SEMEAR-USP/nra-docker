# EletroQuad 2027: ambiente de simulação

ROS 2 Jazzy, Gazebo Harmonic, PX4 1.16.2, YASMIN, PyTorch e YOLO, prontos num container Docker.
Funciona (deveria) em qualquer Linux de 64 bits.

## 1. Instale o Docker e o git
No Ubuntu (20.04 ou mais novo) e no Pop!_OS:
```bash
sudo apt update
sudo apt install git docker.io docker-compose-v2 docker-buildx x11-xserver-utils
```
Em outras distros, siga https://docs.docker.com/engine/install/ e instale também o `git` e o `xhost`.
Use o **Docker Engine**. O Docker Desktop e o Docker do snap não servem.

Depois libere o uso sem `sudo` e **reinicie o PC**:
```bash
sudo usermod -aG docker $USER
```

## 2. Escolha a sua placa de vídeo
Não sabe qual é? Rode `lspci | grep -iE "vga|3d"`.

| Seu PC | Nome para usar | Espaço livre |
|---|---|---|
| Só vídeo integrado (Intel ou AMD), ou placa Radeon | `intel-amd` | 20 GB |
| Placa NVIDIA (GTX 1650 ou mais nova) | `nvidia` | 30 GB |

### Caminho intel-amd
Nada a instalar.

### Caminho nvidia
1. Rode `nvidia-smi`. A versão do driver precisa ser 580 ou maior. Se for menor ou der erro, instale o driver novo pela sua distro.
2. Instale o `nvidia-container-toolkit`, **inclusive a parte "Configuring Docker"**:
   https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html

Se o NVIDIA der trabalho e o seu notebook também tiver vídeo integrado, use `intel-amd`: a simulação funciona, só o YOLO fica mais lento.

## 3. Primeira vez
Execute
```bash
git clone -b eletroquad27 https://github.com/Grupo-SEMEAR-USP/nra-docker.git eletroquad27
cd eletroquad27
git clone git@github.com:Grupo-SEMEAR-USP/Eletroquad_2027.git colcon_ws/src
echo PLACA=nvidia > .env        # ou PLACA=intel-amd; só na primeira vez
./run.sh
```
Agora você está dentro do container. Compile e abra a simulação:
```bash
colcon build --symlink-install
source ~/.bashrc
ros2 launch harpia_sitl demo.launch.py
```
Para ver o drone voar, abra outro terminal com `./run.sh` e rode:
```bash
ros2 service call /demo/trigger std_srvs/srv/Trigger
```
Ele decola, faz círculos e pousa. Se fez isso, está tudo certo.

## Dia a dia
- **Abrir um terminal:** `./run.sh`. Rode de novo para abrir outro; o container continua o mesmo.
- **Código:** fica no seu PC, em `colcon_ws/src`. Edite e use o git normalmente.
- **Desligar:** `docker compose down`.
- **Trocar de placa:** desligue, mude o `.env` e rode o `./run.sh`.
- **Programa novo:** acrescente no `Dockerfile` e rode `./run.sh --build`. O que for instalado à mão some.
- **Alguém mudou a imagem** (o `Dockerfile` veio diferente no `git pull`): rode `./run.sh --build`.
- **Pixhawk no USB:** conecte antes de ligar o container.
- **Falar com outro PC pelo ROS:** por padrão o ROS só enxerga o próprio PC. Rode `export ROS_AUTOMATIC_DISCOVERY_RANGE=SUBNET`.

## Escolha seu editor
O código fica no seu PC, então **qualquer editor funciona**: abra a pasta `colcon_ws/src` e edite. Para mudanças rápidas, o container tem `nano` e `vim`.

Só que, no PC, o editor não conhece o ROS: não completa o código e marca `import rclpy` como erro. Para resolver isso no **VS Code**:
1. Instale a extensão **Dev Containers**.
2. Com o container ligado, aperte `F1` e escolha **Dev Containers: Attach to Running Container**.
3. Na janela nova, abra a pasta `/home/user/colcon_ws` e instale nela as extensões de Python e C/C++. Só na primeira vez.

## Problemas comuns
| O que aparece | O que fazer |
|---|---|
| `permission denied` ao falar com o Docker | faltou o `usermod` do passo 1, ou reiniciar o PC |
| `Permission denied (publickey)` ou `Repository not found` no `git clone` | falta entrar na organização ou configurar a chave SSH |
| `Permission denied` ao compilar em `colcon_ws` | a pasta foi criada pelo Docker: `sudo chown -R $USER colcon_ws` |
| `could not select device driver "nvidia"` | falta o `nvidia-container-toolkit` ou a parte "Configuring Docker" |
| `torch.cuda.is_available()` dá `False` | atualize o driver da NVIDIA para o 580 ou mais novo |
| O drone não decola num mundo novo do Gazebo | no plugin do magnetômetro do mundo, ponha `<use_earth_frame_ned>false</use_earth_frame_ned>` |
| O pip reclama de `numpy` ou `opencv` | é de propósito: outras versões quebram o `cv_bridge` |

> [!WARNING]
> **Disco enchendo?** O Docker guarda sobras a cada `./run.sh --build`. Veja quanto ele ocupa com `docker system df`.
>
> **1. Limpe as sobras.** Não apaga as imagens em uso nem o seu código:
> ```bash
> docker image prune        # versões antigas das imagens
> docker builder prune -a   # cache de build
> ```
> O próximo `./run.sh --build` vai demorar mais, porque baixa tudo de novo. O `./run.sh` normal não muda.
>
> Não use `docker system prune -a --volumes`: ele apaga também as imagens prontas e pode apagar volumes.
>
> **2. CachyOS, Arch e outros com Snapper (btrfs):** se o espaço não voltou, os snapshots ainda guardam os arquivos apagados.
> ```bash
> sudo snapper -c root list                  # veja os números
> sudo snapper -c root delete --sync 10-25   # troque pelo intervalo que quer apagar
> df -h /                                    # confira o espaço
> ```
> Apagar um snapshot remove a chance de voltar o sistema para aquele ponto. Mantenha os mais recentes.
