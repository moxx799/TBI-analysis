# IAC-DPMM
Iterative Active Constrained DPMM
# Clustering with Dirichlet Process Mixture Models (DPMM)

This repository contains implementations for unsupervised and semi-supervised clustering using Dirichlet Process Mixture Models (DPMM) with Gibbs Sampling and Variational Inference.

---

## Files

### Unsupervised Clustering (DPMM)
**Unsupervised Clustering via DPMM with Gibbs Sampling / Variational Inference**  
- Entry point: `main_dpmm.m`

### Semi-supervised Clustering (C-DPMM)
**Semi-supervised Clustering via C-DPMM with Gibbs Sampling / Variational Inference**  
- Entry point: `main_ss_cdpmm.m`

---

## Variational Dirichlet Process Gaussian Mixture Models

Written by **Kenichi Kurihara**  
Distributed under the **modified BSD license**.

---

## Algorithms

(See References at the end of this document)

1. Accelerated Variational Dirichlet Process Gaussian Mixture Model  
2. Collapsed Variational Stick-Breaking Dirichlet Process Gaussian Mixture Model  
3. Variational Gaussian Mixture Model with a Collapsed Dirichlet Prior  
4. Variational Dirichlet Process Gaussian Mixture Model (Blei & Jordan)

---

## Usage

```matlab
result = vdpgm(X, opts);
