# Image Deblurring with ALM and GIALM (MATLAB)

This repository contains MATLAB code for **image deblurring using augmented Lagrangian–type methods**
combined with wavelet regularization. The script demonstrates how to generate a blurred and noisy image
and then recover it using several optimization algorithms, including **ALM** and **GIALM** with different
parameter settings.

---

## Overview

The workflow consists of the following steps:

1. Load and normalize a grayscale image  
2. Generate a Gaussian blur kernel  
3. Create a blurred and noisy observation  
4. Apply wavelet transforms  
5. Solve the deblurring problem using ALM and GIALM variants  
6. Save intermediate and final results  

---

## Requirements

- MATLAB (Image Processing Toolbox recommended)
- Required user-defined functions:
  - `psfGauss`
  - `ALM`
  - `GIALM`
  - `wavelet`
  - (optional) `deblur_wavelet_PGM`

Make sure these functions are available in your MATLAB path.

---

## Script Description

### 1. Load and Save the Original Image
```matlab
clc; 
X = double(imread('cameraman.pgm'));
X = X / 255;

h = imshow(X, []);
v = getimage(h);
imwrite(v, 'img-qq.jpg');
```

---

### 2. Create Gaussian Blur Kernel
```matlab
[P, center] = psfGauss([9,9], 4);
```

---

### 3. Generate Blurred and Noisy Image
```matlab
B = imfilter(X, P, "symmetric");
randn('seed', 314);
Bobs = B + 1e-3 * randn(size(B));
```

The blurred image is saved as:
```matlab
imwrite(v, 'img-blurred.jpg');
```

---

### 4. Wavelet Transform Setup
```matlab
wav  = @(X) wavelet('2D Haar',  2, X);
iwav = @(X) wavelet('2D Haar', -2, X);
```

---

### 5. Parameter Initialization
```matlab
pars = [];
MAXITER = 50;
pars.MAXITER = 2 * MAXITER;
gamma = 1e-4;
```

---

### 6. Approximate Optimal Solution (Warm Start)
```matlab
[X_GIALM11, GIALM11fun_all, ...
 GIALM11time_all, totalsub_allGIALM11] = ...
 GIALM(Bobs, P, center, wav, iwav, gamma, pars, 1.1);
```

The deblurred image is saved as:
```matlab
img-deblurred-GIALM-11-256-<iter>.jpg
```

---

### 7. Running Algorithms
```matlab
pars.MAXITER = MAXITER;

[X_ALM15,  ...] = ALM(Bobs, P, center, wav, iwav, gamma, pars, 1.5);
[X_GIALM11,...] = GIALM(Bobs, P, center, wav, iwav, gamma, pars, 1.1);
[X_GIALM3, ...] = GIALM(Bobs, P, center, wav, iwav, gamma, pars, 3);
[X_ALM,    ...] = ALM(Bobs, P, center, wav, iwav, gamma, pars, 2);
```

---

## Output Files

- `img-qq.jpg` – original image  
- `img-blurred.jpg` – blurred and noisy image  
- `img-deblurred-GIALM-*.jpg` – restored images  

---

## Notes

- This code is intended for **research and experimentation**.
- Parameter tuning may be necessary for different images or noise levels.
- Wavelet regularization can be replaced by identity operators if needed.

---

## License

Provided for academic and research use.
