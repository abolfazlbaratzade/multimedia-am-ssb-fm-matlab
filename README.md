# Multimedia Transmission with AM, SSB and FM (MATLAB)

A MATLAB simulation of a complete analog communication chain. Three different messages (text, image, and audio) are converted to sampled signals, modulated with three different schemes, and then recovered at the receiver. Recovery quality is measured numerically.

Developed as a computer assignment for the *Principles of Communication Systems* course at the University of Tehran.

## Overview

| Message | Modulation | Receiver |
|---|---|---|
| Text (158 characters) | **AM** (conventional amplitude modulation) | Envelope detector using the Hilbert transform |
| Image (128 x 192 grayscale) | **SSB** (upper sideband, Hilbert-transform method) | Coherent demodulation plus Butterworth low-pass filter |
| Audio (30 s, 16 kHz, music) | **FM** | Instantaneous-frequency detector using the Hilbert transform |

All signals are simulated at a sampling rate of **Fs = 16 kHz**, so every modulated spectrum must stay below the 8 kHz Nyquist frequency.

## Pipeline

1. **Message preparation**
   - Image: convert to grayscale, resize to 128 x 192, flatten column by column (24,576 samples)
   - Text: lowercase, normalize spaces, map `a`-`z` to codes 1-26 and space to 27; each code is held for 160 samples (10 ms) so the message has a limited bandwidth
   - Audio: read at 16 kHz (480,000 samples)
2. **Zero-padding** of all three messages to a common length (N = 480,000), followed by time-domain and spectrum (FFT) plots
3. **Normalization** of each message to [-1, 1]
4. **Modulation**
   - AM: `s(t) = Ac [1 + mu m(t)] cos(2 pi fc t)`, with `Ac = 1`, `mu = 0.8`, `fc = 2000 Hz`
   - SSB (USB): `s(t) = Ac [m(t) cos(2 pi fc t) - m_hat(t) sin(2 pi fc t)]`, with `fc = 3000 Hz`
   - FM: `s(t) = Ac cos(2 pi fc t + 2 pi kf * integral of m)`, with `fc = 6000 Hz`, `kf = 1000 Hz` (cumulative sum used as the integrator)
5. **Demodulation** (noise-free channel)
   - AM: envelope `|s + j*s_hat|`, then `(E/Ac - 1)/mu`, with one decision per character taken at the middle of its interval
   - SSB: multiply by `2 cos(2 pi fc t)` and apply a 5th-order zero-phase Butterworth low-pass filter (4 kHz cutoff, `filtfilt`)
   - FM: analytic signal, unwrapped phase, numerical derivative, then `(fi - fc)/kf`
6. **Evaluation:** MSE for all three, character match for text, PSNR for the image, SNR for the audio

## Results

| Message (method) | MSE | Additional metric |
|---|---|---|
| Text (AM) | 1.11 x 10^-3 | **100% of characters recovered correctly** (0 of 158 wrong) |
| Image (SSB) | 5.25 x 10^-3 | PSNR = 28.83 dB |
| Audio (FM) | 5.30 x 10^-4 | SNR = 12.03 dB |

**Observations**
- The text is recovered without errors because it changes slowly and has a small bandwidth.
- The image is recovered with slight blurring at edges, caused by the low-pass filter removing fast brightness changes.
- The audio shows some distortion because its spectrum extends close to 8 kHz, so the FM bandwidth (Carson's rule) is larger than what the 6 kHz carrier can carry at this sampling rate. Low-pass filtering the music before modulation would reduce this.
- Messages with smaller bandwidth are recovered more accurately.

The script also compares FM spectra for frequency deviations of 250, 1000, and 1800 Hz to show how the bandwidth grows with the modulation index.

## Repository Structure

```
.
├── main.m          # full simulation: messages, modulation, recovery, evaluation
├── image.png       # input image
├── audio.wav       # input audio (16 kHz, mono, 30 s)
├── text.txt        # input text
├── report.pdf      # full report with figures and explanations (in Persian)
└── README.md
```

Running the script creates a `figs/` folder with all figures, plus `audio_rec.wav` (the recovered music) and `results.tex` (numbers used by the LaTeX report).

## Requirements

- MATLAB R2020a or newer (uses `exportgraphics`)
- Signal Processing Toolbox (`hilbert`, `butter`, `filtfilt`)
- Image Processing Toolbox (`imresize`, `psnr`)

## Run

Place `main.m`, `image.png`, `audio.wav`, and `text.txt` in the same folder and run:

```matlab
main
```

## Tools

MATLAB, Signal Processing Toolbox, Image Processing Toolbox

## Author

Abolfazl Baratzade, University of Tehran
