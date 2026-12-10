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

- ## Results and Visualizations

### Time-Domain Analysis

Example audio waveform collected from an emergency department waiting area, illustrating variations in digital signal amplitude over time.

![Time-Domain Waveform](figures/Time_Domain_Waveform.png)

### A-Weighting Analysis

Comparison of the original and A-weighted frequency spectra, demonstrating the attenuation of low-frequency components.

![A-Weighting Comparison](figures/A_Weighting_Comparison.png)

### Outpatient Department Results

Comparison of mean A-weighted RMS amplitudes across outpatient waiting areas and corridors. Error bars represent one standard deviation.

![Outpatient Comparison](figures/Outpatient_Comparison.png)

### Emergency Department Results

Comparison of mean A-weighted RMS amplitudes across emergency department waiting areas and corridors. Error bars represent one standard deviation.

![Emergency Comparison](figures/Emergency_Comparison.png)

### Statistical Distribution

Distribution of A-weighted RMS amplitudes across hospital locations, illustrating variability, medians, and outliers.

![Statistical Distribution](figures/AWeighted_RMS_Boxplots.png)

### Exploratory Reference Analysis

Relative digital amplitude comparison using an uncalibrated audio reference. These results do not represent absolute sound pressure levels.

![Reference Comparison](figures/Exploratory_Reference_Difference.png)

[View additional reference comparison](figures/Exploratory_Reference_Comparison.png)

## Technical Skills and Tools

- MATLAB
- MATLAB Audio Toolbox
- Digital signal processing
- Fast Fourier Transform (FFT)
- Digital filtering and A-weighting
- Descriptive statistics
- Data visualization

- ## Requirements

- MATLAB R2020b or newer
- MATLAB Audio Toolbox
- Audio recordings in WAV format

## How to Run the Algorithm

1. Download `Hospital_Noise_Analysis.m`.
2. Open the script in MATLAB.
3. Run the script and select the folder containing your audio recordings.
4. Enter the hospital name and department (Outpatient or Emergency).
5. Select an optional reference audio file or cancel to skip reference analysis.
6. Review the generated results in the `Analysis_Results` folder.

For automatic location classification, audio filenames should contain identifiers such as `waiting room`, `waiting area`, `lobby`, `corridor`, or `hallway`.

Custom analysis mode requires all recordings within the selected input folder to belong to the same hospital and department, as the specified hospital and department labels are applied to all recordings.

### Generated Outputs

- Individual audio signal measurements
- Peak and RMS amplitude calculations
- Dominant frequency measurements
- A-weighted RMS amplitudes
- Time-domain waveforms
- Frequency-domain spectra
- Statistical summaries and comparative visualizations
- Audio quality-control reports
- Excel results workbook

The original hospital audio dataset is not publicly available. Users can run the algorithm using their own authorized audio recordings.

## Algorithm Validation

The standalone MATLAB implementation was tested using
125 outpatient audio recordings collected at UI Health.

- Successfully processed all 125 recordings.
- Correctly classified 73 waiting area and 52 corridor recordings.
- Reproduced the original project’s mean A-weighted RMS
  amplitudes and exploratory reference-based results.
- Completed audio processing in 9.68 seconds with no
  processing or classification errors.

This test demonstrates the reproducibility of the original
signal-processing methodology using the standalone implementation.

## Limitations

The audio recordings were not acoustically calibrated. Results represent recorded digital signal amplitudes rather than absolute sound pressure levels. The exploratory comparison with a nominal 35 dB(A) audio reference does not establish compliance with or exceedance of WHO noise guidelines but provides a framework for future implementation using calibrated acoustic measurements.

Original hospital audio recordings are not publicly distributed to protect patient privacy.

## Healthcare Applications

This project demonstrates how biomedical signal-processing techniques can support quantitative investigations of healthcare acoustic environments and inform future noise-reduction research.

## Project Team

Completed as a collaborative biomedical engineering course (BME 240) project at the University of Illinois Chicago.
