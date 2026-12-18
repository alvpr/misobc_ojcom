# Finite-Constellation MISO Broadcast Channels with Imperfect CSIT

## Please cite this paper

> Á. Pendás-Recondo, J. Alberto López-Fernández and R. González Ayestarán, "On the MISO Broadcast Channel With Finite Constellations and Imperfect CSIT: Rate-Splitting, SDMA, NOMA, and Space-Time Block Coding," in *IEEE Open Journal of the Communications Society*, vol. 6, pp. 8422-8441, 2025, doi: [10.1109/OJCOMS.2025.3614772](https://doi.org/10.1109/OJCOMS.2025.3614772).

## A little bit of Context
I published this paper in the last year of my PhD, 2025. I should have updated the code right away, but I was writing my dissertation and did not take the time to polish everything into something presentable. A year later, and with a little (much) help from Codex, I got back to it, and this is the result. Along the way, some bugs were detected, meaning that the paper text (which is taken as the authoritative reference) and the code used to produce the paper figures had minor discrepancies. Fortunately, although some figures are slightly affected, none of the important conclusions drawn from them have changed. This file includes a detailed report, and the updated figures are available directly in this repository.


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

**The reproduced figures closely follow the published curves overall.** The curves in Figures 5(a), 6, 7, 8(b), 9(b) and 10 generally overlap or track each other closely. Figures 8(a) and 9(a) look almost identical to their published counterparts. The difference becomes apparent when you check which of two nearby curves lies lower.

The **published paper** column uses values from the manuscript’s figure files. **This repository** uses the [saved Monte Carlo results](figures/results.mat). Figure links open the reproduced plots.

Across the eight SNRs from 6 to 20 dB in 2 dB steps, each cell shows which scheme has the lower error rate and the range of its advantage. **Percentage points (pp)** measure absolute differences on the linear scale. For example, BERs of 0.10 and 0.08 differ by 2 pp.

| Comparison | Published paper | This repository |
| --- | --- | --- |
| 3(b) · BER | ST-RSMA by 0.2–0.6 pp | ST-OT by 1.0–2.7 pp |
| 8(a) · RSMA SER, α = 0.25, 6–20 dB | Adaptive allocation by 0.8–6.8 pp | Fixed allocation by 0.8–3.1 pp |
| 9(a) · NOMA SER, user 1 | Perfect CSIT by 2.0–6.0 pp | Imperfect CSIT (α = 0.5) by 2.9–8.1 pp |

### [3(b)](figures/figure03.pdf) · Bit labeling

Section VIII-A (p. 8435) states, “For BER results, independent Gray coding is applied to each source constellation.” [The detector](private/spaceTime.m) applies Gray coding to each PAM and each QAM axis separately. Changing the labels changes how many bits a symbol error costs, while leaving SER unchanged.

**What changes in the plot?** The paper describes nearly identical BERs, with ST-RSMA slightly below ST-OT in the plot. Here ST-OT lies below ST-RSMA. Natural binary labels reproduce the published ordering. The original PAM code used those labels, but the original QAM mapping is uncertain.

### [3](figures/figure03.pdf), [4](figures/figure04.pdf), [8(a)](figures/figure08.pdf) and [9(a)](figures/figure09.pdf) · Two-antenna ST noise

Equation (21) shares two independent slot noises across Alamouti outputs. Within each output, their contributions have combined variance `|h₁|² + |h₂|²` before normalization. Using the same sample twice within one output gives `|h₁ + h₂|²`, which depends on the relative channel phases.

**What changes in the plot?** In 3(a), ST-OT SER is 3.7–8.1 pp higher here. Both plots still show the lowest SER for ST-RSMA, followed by ST-NOMA and ST-OT. Changing the noise alone did not reverse the BER ordering in 3(b).

### [5(b)](figures/figure05.pdf) · RSMA interference

**Why is the gap largest at α = 0.25?** The channel estimation error variance decreases as `P^(−α)`. Even at 30 dB, it is about 18% of the channel variance for α = 0.25, compared with 3.2% for α = 0.5 and 0.1% for α = 1. This makes weak received signals more frequent. As Section VIII-B explains, the approximation assumes perfect precoding for the intended common and private streams, so it misses this source of errors and predicts a lower SER.

A separate check at 30 dB and α = 0.25 illustrates the two effects. Replacing only the interference with independent Gaussian noise reduced SER from **0.0202 to 0.0170**. Assuming perfect precoding for the intended streams then reduced it to **0.0048**, accounting for most of the gap in this test.

**A bug in the original simulation code affected only the Gaussian approximation curves in Figure 5(b).** At a = 0.95, the two private streams each receive 0.025P. When computing the interference variance, the original code mistakenly used their combined power, 0.05P. Equation (11) counts only the other user’s private stream, so this repository uses `P_d = 0.025P`.

The bug doubled the interference variance and raised the predicted SER. This partly offset the effect of assuming perfect precoding, making the published approximation look closer to the full RSMA simulation. The bug did not affect the full RSMA curves, which agree with the reproduction within Monte Carlo variation.

### [8(a)](figures/figure08.pdf) · RSMA power allocation

Section III fixes the channel variance at one for both schemes. With independent estimation error of variance `v = P^(−α)`, the estimate must have variance `1 − v`. Using a unit-variance estimate for adaptive allocation alone would give it extra channel power, `1 + v`. This closely reproduces the published curve, although the original cause remains uncertain.

**What changes in the plot?** At α = 0.25, the published plot favors adaptive allocation from 0 to 20 dB. The curves nearly coincide at 22 dB and cross between 22 and 24 dB. In the reproduction, fixed allocation already has lower SER throughout the 6–20 dB range in the table. **From 24 to 40 dB, both plots favor fixed allocation.** The plots look very similar overall. From 6 to 20 dB, the reproduced adaptive curve sits about 2% of the logarithmic axis height above the published curve.

### [9(a)](figures/figure09.pdf) · NOMA, user 1

Both streams share a unit beam w. The channel `h = ĥ + e` combines estimate ĥ and error e. The earlier routine used only `ĥᴴw`. This repository uses the realized gain `g = ĥᴴw + eᴴw`, which the receiver knows under perfect CSIR. Averaging over the independent error gives `E[|g|² given ĥ, w] = |ĥᴴw|² + σ₁² P^(−α)`.

**What changes in the plot?** From 6 to 20 dB, the published plot shows lower SER for user 1 with perfect CSIT. With the full channel gain, the α = 0.5 curve moves below the perfect-CSIT curve in this repository. The two versions of Figure 9(a) still look almost identical. The α = 0.5 curve moves down by only about 2–3% of the logarithmic axis height.

In both 8(a) and 9(a), the vertical axis spans four orders of magnitude, from 1 to 0.0001. The percentages above describe the distance between the published and reproduced curves on the page. The table reports the actual error-rate gaps between schemes within each plot.

## Implementation assumptions

The paper refers elsewhere for the common beam and the [24] baseline. We use a weighted equal-gain common beam and approximate [24] with an Alamouti common block, separate-antenna QPSK private streams and perfect SIC.
