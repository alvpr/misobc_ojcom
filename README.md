# Finite-constellation MISO broadcast channels with imperfect CSIT

## Please cite this paper

> Á. Pendás-Recondo, J. Alberto López-Fernández and R. González Ayestarán, "On the MISO Broadcast Channel With Finite Constellations and Imperfect CSIT: Rate-Splitting, SDMA, NOMA, and Space-Time Block Coding," in *IEEE Open Journal of the Communications Society*, vol. 6, pp. 8422-8441, 2025, doi: [10.1109/OJCOMS.2025.3614772](https://doi.org/10.1109/OJCOMS.2025.3614772).

## MATLAB reproduction of Figures 2–10

The [scripts](private/simulate.m) follow the paper’s methods and estimate BER and SER by Monte Carlo error counting.

**The reproduced figures closely follow the published curves overall.**

- **Published paper** refers to the original plots in the article linked above. We read the plotted values from the figure files supplied with the manuscript.
- **This repository** refers to the new Monte Carlo results in [results.mat](figures/results.mat). All figure links below open the [reproduced figures](figures).

Both sets of curves show the same main trends. For example, in [Figure 3(a)](figures/figure03.pdf), ST-RSMA has the lowest SER of the three proposed schemes, followed by ST-NOMA and ST-OT throughout 6–20 dB. The absolute rates shift, but this comparison holds.

Some closely spaced curves change order. In [Figure 3(b)](figures/figure03.pdf), the paper describes the BERs as nearly identical. The published plot gives ST-RSMA a slight advantage over ST-OT, while the curves in this repository favor ST-OT. Two other comparisons change for specific CSIT settings in Figures 8(a) and 9(a). The details below identify the affected curves and quantify the differences.

## Run

Open this folder in base MATLAB (tested in R2025b). The [included figures](figures) use 1,000,000 trials per simulated SNR, with seeds 2025–2045.

```matlab
drawFigures(load("figures/results.mat"))  % View saved results
% d = reproduce(1e6,"rerun");             % Uncomment for a full simulation
```

## How closely do the plots agree?

On the logarithmic error-rate axes, the curves in Figures 5(a), 6, 7, 8(b), 9(b) and 10 generally overlap or track each other closely. Even in Figure 5(b), the discrete-interference results agree within Monte Carlo variation. The visible difference there is in the Gaussian approximation.

<details>
<summary>Curve-by-curve differences and likely causes</summary>

**Percentage points (pp)** measure the absolute difference between two error rates at the same SNR. For example, BERs of 0.10 (10%) and 0.08 (8%) differ by 0.02, or **2 percentage points**. We calculate these differences on the linear scale even though the plots use a logarithmic axis.

Each cell shows which option has the lower error rate and by how much. The ranges give the smallest and largest gaps across eight SNRs from 6 to 20 dB in 2 dB steps. Repeat tests confirmed the ordering in this repository.

| Comparison | Published paper | This repository |
| --- | --- | --- |
| 3(b) · BER | ST-RSMA by 0.2–0.6 pp | ST-OT by 1.0–2.7 pp |
| 8(a) · RSMA SER, α = 0.25 | Adaptive allocation by 0.8–6.8 pp | Fixed allocation by 0.8–3.1 pp |
| 9(a) · NOMA SER, user 1 | Perfect CSIT by 2.0–6.0 pp | Imperfect CSIT (α = 0.5) by 2.9–8.1 pp |

### [3(b)](figures/figure03.pdf) · Bit labeling

Section VIII-A (p. 8435) states, “For BER results, independent Gray coding is applied to each source constellation.” [The detector](private/spaceTime.m) applies reflected Gray coding separately to each PAM and each QAM axis. The paper mentions joint Gray labeling only as a possible improvement.

The earlier PAM routine produced natural binary labels. The original QAM mapping is uncertain. Switching labels reversed the BER ordering under both noise models. Relabeling alone leaves SER unchanged.

### [3](figures/figure03.pdf), [4](figures/figure04.pdf), [8(a)](figures/figure08.pdf) and [9(a)](figures/figure09.pdf) · Two-antenna ST noise

Equation (21) shares two independent slot noises across Alamouti outputs. The scripts sample the equivalent combined noise for a single decision.

Earlier routines used one sample twice within one output. Before normalization this gives conditional variance `abs(h1+h2)^2` instead of `abs(h1)^2 + abs(h2)^2`. For example, in 3(a), ST-OT SER is 3.7–8.1 pp higher in this repository than in the published paper. Changing noise alone did not reverse the 3(b) comparison.

### [5(b)](figures/figure05.pdf) · RSMA interference

Equation (11) uses the interfering stream’s power. At a = 0.95, one of two equal private streams contributes 0.025P.

The earlier approximation used both streams’ combined 0.05P. At α = 0.25, the Gaussian approximation gives 1.0–3.8 pp lower SER in this repository than in the published paper. The discrete-interference curves agree within sampling variation.

### [8(a)](figures/figure08.pdf) · RSMA power allocation

Section III fixes the channel variance. Assuming independent estimate and error, the scripts keep their variances summing to one for both allocations.

Adding error to a unit-variance estimate only for adaptive allocation closely reproduced the published plot. This historical explanation remains unconfirmed.

### [9(a)](figures/figure09.pdf) · NOMA, user 1

Section III assumes perfect CSIR. The transmitter uses the estimate and the signal passes through the realized channel.

The earlier routine propagated the signal through the estimate alone, which reproduced the ordering in the published paper.

</details>

## Implementation assumptions

The paper refers elsewhere for the common beam and the [24] baseline. We use a weighted equal-gain common beam and approximate [24] with an Alamouti common block, separate-antenna QPSK private streams and perfect SIC.
