"""Converte uma imagem de OpenCV para ROS e de volta; falha se as versões não combinarem."""
import cv2
import numpy as np
from cv_bridge import CvBridge

imagem = np.random.randint(0, 255, (48, 64, 3), np.uint8)
ponte = CvBridge()
volta = ponte.imgmsg_to_cv2(ponte.cv2_to_imgmsg(imagem, 'bgr8'), 'bgr8')

assert np.array_equal(imagem, volta)
assert cv2.__version__ == '4.11.0', cv2.__version__
print('OK: OpenCV', cv2.__version__, 'e numpy', np.__version__)
