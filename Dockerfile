# Imagem base do SEMEAR: o que é igual em toda competição e não pode mudar de versão.
# Mudou algo aqui? Publique com um número novo (veja o README).
FROM osrf/ros:jazzy-desktop-full@sha256:d2870da0bc7d667f7e3cc79832bad9061c4193c94f87491328959e316103c998

SHELL ["/bin/bash", "-c"]

# Ferramentas
RUN apt-get update && apt-get install -y --no-install-recommends \
        ros-dev-tools python3-pip python3-venv wget gdb clangd clang-format \
        nano vim tmux tmuxinator htop less tree jq fzf ripgrep xclip zip unzip bash-completion \
        iputils-ping net-tools usbutils mesa-utils \
 && rm -rf /var/lib/apt/lists/*

# Usuário "user", com sudo sem senha
RUN usermod -l user -d /home/user -m ubuntu && groupmod -n user ubuntu \
 && echo 'user ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/user
USER user
WORKDIR /home/user
RUN rosdep update

# OpenCV. O travas.txt impede qualquer "pip install" futuro de quebrar o cv_bridge
COPY travas.txt /etc/pip-travas.txt
ENV PIP_CONSTRAINT=/etc/pip-travas.txt PIP_BREAK_SYSTEM_PACKAGES=1 PIP_NO_CACHE_DIR=1
RUN pip install opencv-python

# Ponte entre o PX4 e o ROS 2
RUN git clone --depth 1 -b v2.4.3 https://github.com/eProsima/Micro-XRCE-DDS-Agent.git /tmp/xrce \
 && cmake -S /tmp/xrce -B /tmp/xrce/build \
 && cmake --build /tmp/xrce/build -j4 \
 && sudo cmake --install /tmp/xrce/build && sudo ldconfig \
 && sudo rm -rf /tmp/xrce

# Mensagens do PX4 no ROS 2 (sempre a mesma versão do PX4)
RUN git clone --depth 1 -b v1.16.2 https://github.com/PX4/px4_msgs.git ~/px4_ws/src/px4_msgs \
 && source /opt/ros/jazzy/setup.bash && cd ~/px4_ws \
 && MAKEFLAGS=-j4 colcon build \
 && rm -rf build log

# PX4, na mesma versão que está na Pixhawk
RUN git clone --depth 1 -b v1.16.2 --recurse-submodules --shallow-submodules \
        https://github.com/PX4/PX4-Autopilot.git ~/PX4-Autopilot \
 && ~/PX4-Autopilot/Tools/setup/ubuntu.sh --no-nuttx

# Correções da simulação (explicadas no README) e compilação.
# O PX4 exige uma tag do NuttX que o clone com --depth 1 não traz; o número não importa.
COPY patches/ /tmp/patches/
RUN cd ~/PX4-Autopilot \
 && git apply /tmp/patches/*.patch \
 && git -C platforms/nuttx/NuttX/nuttx tag nuttx-0.0.0 \
 && make -j4 px4_sitl_default

# Onde o VS Code se instala quando alguém o conecta ao container
RUN mkdir ~/.vscode-server

# Deixa ROS, px4_msgs, o código da equipe e os programas do pip prontos em todo terminal
ENV PATH=/home/user/.local/bin:$PATH
RUN echo 'source /opt/ros/jazzy/setup.bash' >> ~/.bashrc \
 && echo 'source ~/px4_ws/install/setup.bash' >> ~/.bashrc \
 && echo '[ -f ~/colcon_ws/install/setup.bash ] && source ~/colcon_ws/install/setup.bash' >> ~/.bashrc

# Terminal: print() aparece na hora, cores, e dados para o autocompletar de C++
ENV PYTHONUNBUFFERED=1 TERM=xterm-256color CMAKE_EXPORT_COMPILE_COMMANDS=ON

# Simulação só neste PC: não se mistura com a de outra pessoa na mesma rede
ENV GZ_IP=127.0.0.1 ROS_AUTOMATIC_DISCOVERY_RANGE=LOCALHOST

# O build falha aqui se OpenCV, numpy e cv_bridge não funcionarem juntos
COPY teste_opencv.py /opt/teste_opencv.py
RUN source /opt/ros/jazzy/setup.bash && python3 /opt/teste_opencv.py

WORKDIR /home/user/colcon_ws
