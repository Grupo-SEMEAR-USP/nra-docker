# Imagem da EletroQuad 2027. Precisa de um programa novo? Acrescente aqui.
FROM joaovareis/nra-base:1.0.0

# Dá ao usuário do container o mesmo número do seu, para os arquivos do colcon_ws serem seus
ARG USER_UID USER_GID
USER root
RUN groupmod -o -g $USER_GID user && usermod -o -u $USER_UID -g $USER_GID user
USER user

# YASMIN (máquina de estados)
RUN sudo apt-get update && sudo apt-get install -y \
        ros-jazzy-yasmin ros-jazzy-yasmin-ros ros-jazzy-yasmin-viewer

# PyTorch e YOLO. TORCH muda com a placa de vídeo e vem do docker-compose.yml
ARG TORCH
RUN pip install torch torchvision --index-url https://download.pytorch.org/whl/$TORCH \
 && pip install ultralytics

# Configuração do Harpia para a simulação do PX4
COPY 67001_gz_harpia /home/user/PX4-Autopilot/build/px4_sitl_default/etc/init.d-posix/airframes/

# Confere se nada acima quebrou o OpenCV da base
RUN source /opt/ros/jazzy/setup.bash && python3 /opt/teste_opencv.py
