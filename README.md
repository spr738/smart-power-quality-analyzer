# Smart Power Quality Analyzer

MATLAB analysis of single-phase voltage with an interactive app. The analyzer reports causal one-cycle RMS, sag, swell and interruption events, and FFT-based harmonic distortion.

## Run
Add `src` to the MATLAB path and run `power_quality_app`. The app opens a synthetic example and accepts a uniformly sampled CSV with time and voltage columns. The nominal voltage is 230 V and the configured fundamental is 50 Hz in the app.

Run `run_tests` from the repository root. Tests cover known harmonics, three disturbances, noise and short inputs. The GitHub Actions workflow uses MATLAB's test runner.

## Method and limits
The initial reference is bounded to 95–105% of nominal. A slow adaptive update runs only in the healthy band. Events use 0.9, 1.1 and 0.1 per-unit thresholds and a half-cycle minimum duration. Reported times use the end of the causal RMS window, so onset and duration include window effects.

THD integrates FFT bins around harmonics 2–10 relative to the fundamental in the final ten cycles. A Hann window reduces leakage. Use a steady segment for THD. This is an educational detector with fixed fundamental frequency and illustrative thresholds. It does not claim standards certification.

The UI is a programmatic MATLAB app using App Designer components. An editable .mlapp file is not included.

## Validation status
The independent Python reference passed its harmonic and noisy-disturbance tests. Run them with `python -m unittest discover -s reference -v`. MATLAB batch startup failed in the local environment with a filesystem inconsistency, so the MATLAB tests and UI remain unverified here.
