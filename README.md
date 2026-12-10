# Signal Processing of Hospital Noise

**University of Illinois Chicago | Biomedical Engineering | Fall 2026**

## Project Overview

This project investigates ambient noise across healthcare environments using a MATLAB-based biomedical signal-processing algorithm. A total of 654 audio recordings were collected across four Chicagoland hospitals to characterize and compare acoustic signals in outpatient and emergency department environments.

## Objectives

- Develop an automated MATLAB algorithm for audio signal processing.
- Analyze time-domain and frequency-domain signal characteristics.
- Apply A-weighting to account for the frequency-dependent sensitivity of human hearing.
- Compare recorded noise characteristics across equivalent healthcare environments.

## Dataset

| Hospital | Department | Recordings |
|---|---|---:|
| UI Health | Outpatient | 125 |
| UI Health | Emergency | 75 |
| Stroger | Outpatient | 155 |
| Advocate | Emergency | 172 |
| UChicago | Emergency | 127 |
| **Total** | | **654** |

## Methodology

1. Audio acquisition and preprocessing
2. Peak and root-mean-square (RMS) amplitude calculations
3. Fast Fourier Transform (FFT)
4. Dominant frequency extraction
5. A-weighting and A-weighted RMS calculations
6. Exploratory reference comparison
7. Descriptive statistical analysis and data visualization

## Key Findings

- UI Health outpatient waiting areas exhibited approximately 2.55 times the mean A-weighted RMS amplitude of Stroger.
- UI Health outpatient corridors exhibited approximately 3.84 times the mean A-weighted RMS amplitude of Stroger.
- Advocate exhibited the lowest mean A-weighted RMS amplitude in both emergency department comparisons.
- All 654 recordings were successfully processed.

## Technical Skills and Tools

- MATLAB
- MATLAB Audio Toolbox
- Digital signal processing
- Fast Fourier Transform (FFT)
- Digital filtering and A-weighting
- Descriptive statistics
- Data visualization

## Limitations

The audio recordings were not acoustically calibrated. Results represent recorded digital signal amplitudes rather than absolute sound pressure levels. The exploratory comparison with a nominal 35 dB(A) audio reference does not establish compliance with or exceedance of WHO noise guidelines but provides a framework for future implementation using calibrated acoustic measurements.

Original hospital audio recordings are not publicly distributed to protect patient privacy.

## Healthcare Applications

This project demonstrates how biomedical signal-processing techniques can support quantitative investigations of healthcare acoustic environments and inform future noise-reduction research.

## Project Team

Completed as a collaborative biomedical engineering course (BME 240) project at the University of Illinois Chicago.
