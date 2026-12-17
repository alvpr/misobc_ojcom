# Finite-Constellation MISO Broadcast Channels with Imperfect CSIT

## Please cite this paper

> Á. Pendás-Recondo, J. Alberto López-Fernández and R. González Ayestarán, "On the MISO Broadcast Channel With Finite Constellations and Imperfect CSIT: Rate-Splitting, SDMA, NOMA, and Space-Time Block Coding," in *IEEE Open Journal of the Communications Society*, vol. 6, pp. 8422-8441, 2025, doi: [10.1109/OJCOMS.2025.3614772](https://doi.org/10.1109/OJCOMS.2025.3614772).

## A little bit of Context
I published this paper in the last year of my PhD, 2025. I should have updated the code right away, but I was writing my dissertation and did not take the time to polish everything into something presentable. A year later, and with a little (much) help from Codex, I got back to it, and this is the result. Along the way, some bugs were detected, meaning that the paper text (which is taken as the authoritative reference) and the code used to produce the paper figures had minor discrepancies. Fortunately, although some figures are slightly affected, none of the important conclusions drawn from them have changed. This file includes a detailed report, and the updated figures are available directly in this repo.


## Using the MATLAB models

The seven MATLAB source files implement the two-user channel, modulation, power allocation, detection and error counting. You can edit them directly to study other settings. The defaults reproduce Figures 2–10. Open the repository root in base MATLAB (tested in R2025b).

**View the saved results** without running any simulations.

```matlab
drawFigures(load("figures/results.mat"))
```

**Compute results from the model.** The following command runs the full Monte Carlo simulation and writes to a separate folder. The included results use 1,000,000 trials per SNR and seeds 2025–2045.

```matlab
d = reproduce(1e6,"rerun");
```

[reproduce.m](reproduce.m) calls [simulate.m](private/simulate.m) to generate random channels, symbols and noise through the model functions below. The receivers count symbol and bit errors. No simulation reads the saved results or the published curves. Figure 2 and Figure 5(c) use deterministic calculations in `reproduce.m`.

## Where to make changes

The files in `private/` are editable MATLAB source. The folder name controls which functions can call them.

| To change | Where to look |
| --- | --- |
| SNR grid and CSIT quality | [simulate.m](private/simulate.m) sets `snr` and `alpha` and assigns results to panels. Keep `d.snr` in [reproduce.m](reproduce.m) and the labels and axis limits in [drawFigures.m](drawFigures.m) consistent. Figure 10 uses the first 16 SNR points. |
| Channel statistics, beam design and RSMA power allocation | [precoded.m](private/precoded.m) defines `variance`, `beams` and `selectPower`. The two- and four-antenna cases also use different constellations and power settings. |
| Space-time coding, detection and bit labels | [spaceTime.m](private/spaceTime.m) builds the constellations, detects symbols and counts errors. Its slicer assumes a complete square grid. |
| QAM points and complex Gaussian samples | [squareQam.m](private/squareQam.m) and [cn.m](private/cn.m) supply the shared building blocks. |

For example, to study a different **adaptive RSMA power search** in Figure 6, edit the four-antenna `candidates` in `precoded.m`. Changing the outer values while keeping the second entry at 0.95 preserves the fixed-power reference. This setting also feeds other panels. Trace `rs` into `d.f6` in `simulate.m` to see which curves use it. Rows follow legend order and columns follow SNR.

## How closely do the plots agree?

**The reproduced figures closely follow the published curves overall.**

- **Published paper** refers to the original plots in the article linked above. We read the plotted values from the figure files supplied with the manuscript.
- **This repository** refers to the new Monte Carlo results in [results.mat](figures/results.mat). All figure links open the [reproduced figures](figures).

Both sets of curves show the same main trends. For example, in [Figure 3(a)](figures/figure03.pdf), ST-RSMA has the lowest SER of the three proposed schemes, followed by ST-NOMA and ST-OT throughout 6–20 dB. The absolute rates shift, but this comparison holds.

**Figures 8(a) and 9(a) look very similar to the published plots.** From 6 to 20 dB, the adaptive RSMA curve (α = 0.25) in 8(a) moves up by about 2% of the plot height. The user 1 NOMA curve (α = 0.5) in 9(a) moves down by about 2–3% of the plot height. Both SER axes span four orders of magnitude, from 1 to 0.0001. These small vertical shifts can reverse the order of nearby curves. These percentages measure vertical distance on the logarithmic axis. Relative changes in SER can be larger.

In [Figure 3(b)](figures/figure03.pdf), the paper describes the BERs as nearly identical. The published plot gives ST-RSMA a slight advantage over ST-OT, while the curves in this repository favor ST-OT. The details below identify the affected curves and quantify the differences.

On the logarithmic error-rate axes, the curves in Figures 5(a), 6, 7, 8(b), 9(b) and 10 generally overlap or track each other closely. Even in Figure 5(b), the discrete-interference results agree within Monte Carlo variation. The visible difference there is in the Gaussian approximation.

### Curve-by-curve comparison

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

Let `v = P^(−α)` be the error variance per channel coefficient, with P in linear units. Section III fixes the total variance at one. With independent estimate and error, both allocations therefore use `(1 − v) + v = 1`.

Giving only the adaptive scheme a unit-variance estimate yields `1 + v` after adding the error. This gives it extra channel power and closely reproduces the published curve. The historical cause is unconfirmed. With equal channel power, fixed allocation can win because the adaptive rule maximizes estimated sum rate, which need not minimize SER.

### [9(a)](figures/figure09.pdf) · NOMA, user 1

Both streams share a unit beam w. The channel `h = ĥ + e` combines estimate ĥ and error e. The earlier routine used only `ĥᴴw`. This repository uses the realized gain `g = ĥᴴw + eᴴw`, which the receiver knows under perfect CSIR. Averaging over the independent error gives `E[|g|² given ĥ, w] = |ĥᴴw|² + σ₁² P^(−α)`.

The omitted term contributes power to the same superposed signal. The beam balances two users, so perfect CSIT need not minimize user 1’s SER. The observed reversal is specific to this comparison. The mean received power alone does not determine SER.

## Implementation assumptions

The paper refers elsewhere for the common beam and the [24] baseline. We use a weighted equal-gain common beam and approximate [24] with an Alamouti common block, separate-antenna QPSK private streams and perfect SIC.
