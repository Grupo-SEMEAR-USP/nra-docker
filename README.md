# nra-base

Receita para a imagem base para toda competição: ROS 2 Jazzy, Gazebo Harmonic, PX4 1.16.2, OpenCV e ferramentas.
Cada competição tem a sua imagem, que começa com `FROM joaovareis/nra-base:<número>`.

| Arquivo | Para que serve |
|---|---|
| `Dockerfile` | a receita, de cima para baixo |
| `travas.txt` | versões que o pip não pode mudar |
| `teste_opencv.py` | faz o build falhar se OpenCV, numpy e ROS não combinarem |
| `patches/` | duas correções do PX4, só na simulação (não vão para a Pixhawk) |

## As duas correções do PX4
- **0001, magnetômetro:** sem ela, a direção do drone na simulação errou de 7 a 8 graus nas curvas; com ela, cerca de 1.
  Exige `<use_earth_frame_ned>false</use_earth_frame_ned>` no plugin do magnetômetro de cada mundo. Sem isso o drone não decola.
- **0002, GPS:** imita o erro e o atraso do nosso GPS, o M9N.

## Publicar uma base nova
1. Edite os arquivos.
2. Execute `docker build -t joaovareis/nra-base:x.x.x .`
3. Troque o número no `FROM` da receita da competição pelo escolhido no passo anterior.
4. Publique: `docker push joaovareis/nra-base:x.x.x`

> [!WARNING]
> **Numeração**
>
> A numeração não pode ser um número aleatório. Ela deve ser definida com base na versão anterior publicada no Dockerhub. Nunca publique por cima de um número que já existe: alguém pode estar usando.
