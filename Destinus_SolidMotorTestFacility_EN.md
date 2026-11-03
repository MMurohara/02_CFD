---
documentclass: ltjsarticle
header-includes:
  - \usepackage[margin=1in]{geometry} 
  - \usepackage[version=3]{mhchem}
  - \setkeys{Gin}{width=8cm}

title: |
  Destinus Project: Test Facility for Solid Motor
author: |
  Masaya MUROHARA
titlepage: true
titlepage-color: "FFFFFF"

bibliography: refs_Destinus.bib

figureTitle: "Fig. "
tableTitle: "Table "
listingTitle: "Code "
figPrefix: "Fig."
eqnPrefix: "Eq."
tblPrefix: "Table "
lstPrefix: "Code "
---

# Project Overview
The primary objective of this project is to assess the environmental compliance and operational safety of a ground static-firing test facility for Destinus's solid rocket motors. The proposed methods include a literature review, zero-dimensional model analysis, and 2D/3D CFD simulations. Specific topics to be investigated include:

1. Minimization of pollutant emissions through water injection
2. Effects of the scrubber on thrust measurements
3. Temporal variation of pressure inside the bunker
4. Thermal loads imposed by the plume on bunker structures

Other activities include preliminary scrubber system design, scaling laws, and proposals for additional mitigation measures.

## References
Both experimental/empirical correlations and CFD simulations are important in this project. For the former, [@Barbarika1978-pn] is the principal reference. This report considers three scales: small (22 kN), medium (220 kN), and large (2000 kN). Destinus's target thrust range is 5–120 kN, which is adequately covered by this reference. The findings may also be applicable to future scale-up. In addition, an actual 10-second firing test was conducted using the small-scale system.

The following paper on acoustics is of interest, but I have not been able to obtain it:
* [https://arc.aiaa.org/doi/10.2514/1.43421](https://arc.aiaa.org/doi/10.2514/1.43421)

# Pollutants in the Plume and Their Removal
Although this depends on the solid rocket motor (SRM) formulation, Al2O3 and HCl generally account for most of the pollutants in the plume. Of these, HCl removal is particularly important, while Al2O3 can be removed as a secondary effect.

## HCl Removal
HCl is highly soluble in water and can therefore be absorbed using pure water. However, simple absorption may allow HCl to be released again during evaporation, so injection of an alkaline aqueous solution is considered effective. In this project, CFD calculations will be performed using pure water, while the use of an alkaline aqueous solution will be considered as an additional mitigation measure. For HCl absorption, liquid water must be present in the plume; in other words, the plume temperature must be reduced to 100°C or below. Therefore, a multistage injector arrangement is reasonable, with the first stage used for plume cooling and the second and subsequent stages used for HCl absorption. In this arrangement, the first stage is regarded as the quenching section and the subsequent stages as the scrubbing section. Defining the water injection ratio as $R_{\mathrm{w},i} = \dot{m}_{\mathrm{w}, i} / \dot{m}_{\mathrm{e}}$, where $\dot{m}_{\mathrm{e}}$ is the mass flow rate at the rocket nozzle exit and $\dot{m}_{\mathrm{w}, i}$ is the water injection rate at stage $i$, [@fig:Rw_parameters] shows that the plume temperature falls below 100°C for $R_{\mathrm{w},1} > 5.6$, indicating sufficient cooling. [@Barbarika1978-pn] Therefore, the first-stage water injection ratio is set to $R_{\mathrm{w},1} = 5.6$.

![Ejected water ratio vs. plume density, temperature, and velocity](img_Destinus/Rw_parameters.png){#fig:Rw_parameters}

For the scrubbing section, $R_{\mathrm{w},>2} = 8.8$ is specified under the assumption that 99.6% of the HCl entering the section is removed.

Next, consider the absorption of HCl into water droplets. The absorption of gaseous HCl into liquid droplets can be described by a film model. Denoting the molar flux of HCl by $N$, the overall mass transfer coefficient by $k_{\mathrm{g}}$, the partial pressure of HCl in the plume by $p_{\mathrm{g}}$, and the equilibrium partial pressure of HCl by $p_{\mathrm{e}}$, we obtain

$$
N = k_{\mathrm{g}} \left( p_{\mathrm{g}} - p_{\mathrm{e}}\right)
$${#fig:molar_flux}

As noted above, because HCl is highly soluble in water, the liquid-side mass transfer resistance can be neglected and the gas-side film resistance can be treated as the overall resistance. Here, the mass transfer described by the film model is provisionally referred to as physical transfer. HCl absorbed into water through physical transfer dissociates, reducing the concentration of molecular HCl in the liquid phase. This allows droplets to absorb large amounts of HCl. However, modeling dissociation in CFD would increase computational cost, so this project considers physical transfer only. This provides a conservative estimate.

Consider a spherical particle in a gas flow, with gaseous species dissolving into the particle. Under these conditions, the gas-to-droplet mass transfer coefficient is expressed using the Sherwood number. For the laminar regime ($1 < Re < 500$), the Frössling correlation is used, whereas for the laminar and turbulent regimes ($1 < Re < 48000$), the Geankoplis correlation is used. [@Barbarika1978-pn] (published in 1978) used the Frössling correlation, possibly because the Geankoplis correlation, reported in 1972, had not yet been extensively validated. This project uses the Geankoplis correlation:

$$
Sh = 2 + 0.552 Re^{0.53}Sc^{1/3}
$${#eq:Geankoplis_eq}

Here, $Sh$, $Re$, and $Sc$ are the dimensionless Sherwood, Reynolds, and Schmidt numbers, respectively, defined as

$$
Sh = \frac{k_{\mathrm{g}} d_{\mathrm{w}}}{D_{\mathrm{g}}}
$${#eq:Sh}

$$
Re = \frac{d_{\mathrm{w}} u_{\mathrm{G}} \rho_{\mathrm{G}}}{\mu_{\mathrm{G}}}
$${eq:Re}

$$
Sc = \frac{\mu_{\mathrm{G}}}{\rho_{\mathrm{G}} D_{\mathrm{g}}}
$$

where $k_{\mathrm{g}}$ is the gas-side mass transfer coefficient, $d_{\mathrm{w}}$ is the droplet diameter, and $D_{\mathrm{g}}$ is the gas-phase diffusion coefficient. The droplet diameter is given by the Nakiyama-Tanasawa equation:

$$
d_{\mathrm{w}} \; \mathrm{[cm]} = \frac{1}{2u_{\mathrm{G}}} + 91.8 \left( \frac{Q_{\mathrm{L}}}{Q_{\mathrm{G}}} \right)^{1.5}
$${#eq:nakiyama-tanasawa}

Here, $u$ is the velocity $\mathrm{[m/s]}$, $Q$ is the volumetric flow rate $\mathrm{[m^3/s]}$, and subscripts $L$ and $G$ denote the bulk liquid and bulk gas, respectively. Among these parameters, the diffusion coefficient $D_{\mathrm{g}}$ of HCl in the plume is problematic. Transport properties of such gas mixtures can be calculated using the open-source software Cantera.

Finally, the equilibrium partial pressure of HCl in water droplets must be determined. Reliable values of the Henry's law constant are still lacking, and the available reference values are limited to T = 298.15 K [@Sander2023-ki] [@UnknownUnknown-aq]. In this project, the Henry's law constant is taken as $H = 19 \; [\mathrm{mol/kg/bar}]$ and treated as constant. Qualitatively, the Henry's law constant decreases with increasing temperature, so this assumption may overestimate the amount of HCl absorbed.

## Al2O3 Removal
Al2O3 has a melting point of 2345 K and a boiling point of 3250 K. The flame temperature at an SRM nozzle exit is generally around 2500 K, so Al2O3 is present as a liquid at the nozzle exit and subsequently solidifies as the plume cools. The size of Al2O3 particles in the plume depends on their initial size and the flow field, but is generally considered to be on the order of 10–100 um.

In 1967, Radke et al. provided an experimental/empirical expression for the particle diameter downstream of the motor as a function of nozzle diameter. [@Barbarika1978-pn]

$$
\begin{aligned}
d_{\mathrm{p}} &= A + BD_{\mathrm{t}} + CD_{\mathrm{t}}^2 + DD_{\mathrm{t}}^3 + ED_{\mathrm{t}}^4 + FD_{\mathrm{t}}^5  \\
  A &= 1.439\\
  B &= 6.2403 \times 10^{-1}\\
  C &= -3.0535 \times 10^{-3}\\
  D &= -4.278 \times 10^{-4}\\
  E &= 8.6194 \times 10^{-6}\\
  F &= -4.634 \times 10^{-8}\\
\end{aligned}
$${#eq:dp_plume}

Here, $d_{\mathrm{p}}$ is the mass-mean particle diameter $[\mathrm{\mu m}]$, and $D_{\mathrm{t}}$ is the nozzle throat diameter $[\mathrm{inch}]$. Particular care must be taken with these units. The applicable range is $0.24 \; [\mathrm{m}] < D_{\mathrm{t}} < 2.26 \; [\mathrm{m}]$. Their relationship is shown in [@fig:alumina_diameter].

![Nozzle throat diameter vs. Alumina mean mass diameter.](img_Destinus/alumina_diameter.png){#fig:alumina_diameter}

Subsequent studies have reported a bimodal particle size distribution, with one peak in the 1–20 um range and another in the submicron range. Nevertheless, the general order of magnitude appears to be approximately 10–100 um. Al2O3 collection is mainly a secondary effect of HCl removal. In other words, appropriate HCl removal appears to achieve simultaneous removal of more than 99% of Al2O3 on a mass basis. This is attributed to alumina particles colliding with and being captured by water droplets in the plume, as well as downstream filters installed for acid mist removal.

# System Design
## Duct Cross-Sectional Area
In the quenching section, it is important that sufficient water evaporates to produce saturated vapor and that the plume velocity decreases to approximately 100 m/s. This ensures sufficient cooling and provides adequate residence time for HCl removal in the downstream scrubbing section. For an SRM with a composite propellant, the duct cross-sectional area $A_{\mathrm{duct}}$ is given by

$$
A_{\mathrm{duct}} = \frac{F [\mathrm{N}]}{40,000 [\mathrm{N/m^2}]}
$${#eq:duct_area}

according to [@Barbarika1978-pn]. For the thrust range of 5–120 kN considered by Destinus, the relationship is shown in [@fig:duct_size]. Duct dimensions are shown for both circular and square cross sections.

![thrust vs. duct_size.](img_Destinus/duct_size.png){#fig:duct_size}

# Noise Reduction by Water Injection
Noise from supersonic jets is mainly attributed to:

* Acoustic fluctuations arising from mixing and shear between the jet and the surrounding atmosphere
* Fluctuations associated with shock waves (shock cells) caused by overexpansion or underexpansion
* Low-frequency noise associated with afterburning of unburned fuel in the plume

Naturally, this discussion is limited to plume-generated noise in free space and does not account for acoustic reflection or attenuation inside the bunker. When a rocket produces thrust $F$ and ejects a plume at nozzle exit velocity $u_{\mathrm{e}}$, the total acoustic power $W_{\mathrm{a}}$ can be expressed in terms of the acoustic efficiency $\eta$ as

$$
W_{\mathrm{a}} = \eta F u_{\mathrm{e}}
$${#eq:acoustic_power}

Converting this to decibels gives

$$
L_{\mathrm{w}} = 10 \log_{10}W_{\mathrm{a}} + 120, \; \mathrm{(re 10^{-12} watts)}
$${#eq:acoustic_power_level}

The acoustic efficiency $\eta$ is generally known to be approximately 0.005–0.01, with 0.005 apparently used most frequently. This scaling law can be applied to both solid- and liquid-propellant rockets. Water injection can attenuate acoustic power by rapidly cooling the plume, shortening its supersonic region, and reducing shock cells, among other effects. According to [@Eldred1971-rk], a reduction in acoustic power of approximately 10 dB has been reported with a water injection ratio of about $R_{\mathrm{w}} = 2$. Denoting the acoustic power level by $L_{\mathrm{w}}$ and the acoustic powers before and after mitigation by $W_1$ and $W_2$, respectively,

$$
\Delta L_{\mathrm{w}} = 10 \log_{10}\left( \frac{W_1}{W_2} \right)
$$

A reduction of 10 dB, i.e., $\Delta L_{\mathrm{w}} = 10$, corresponds to $W_2 = 1/10 W_1$, meaning that the acoustic power is reduced by 90%.

Water can be injected at multiple locations, such as the quenching section and above the deflector, to enhance noise suppression. However, the detailed physics of acoustic suppression is not fully understood, making quantitative evaluation of noise reduction through water injection difficult [@Keegan2001-pu]. Empirically, the maximum suppression effect is reported to be approximately 20 dB [@Keegan2001-pu]. In studies related to the Space Shuttle, water injection at $R_{\mathrm{w}} = 10$ achieved an acoustic reduction of approximately $\Delta L_{\mathrm{w}} \approx 14$.

![Water injection ratio vs. Reduction overall sound pressure level. It should be noted that the tested engines were 6.4%-scale SSME+SRM.](img_Destinus/Reduction_sound_SST.png){#fig:acoustic_reduction_level}

## Water Injection Design

* An injection angle of approximately 45–60 degrees relative to the plume axis is considered favorable. At 90 degrees, water penetrates the plume more rapidly and cooling is enhanced, but low-frequency noise also increases [@Zolla2022-ol].
* From the perspective of reducing shock cells, injection closer to the nozzle exit is preferable. In this sense, water injection for noise suppression can also serve as quenching injection. However, risks such as thermal damage to injectors located too close to the nozzle have not been considered.
* A water injection ratio of $R_{\mathrm{w}} \sim 3-5$ is considered appropriate. Increasing water flow generally improves noise reduction, but the additional benefit becomes limited beyond a certain flow rate [@Zolla2022-ol]. This finding is somewhat inconsistent with [@fig:acoustic_reduction_level], which shows continued noise reduction up to approximately $R_{\mathrm{w}} \approx 10$. Several factors, including cost, ground facility configuration, and scale, may explain this difference (for example, a small rocket with a lower initial acoustic power level may require less effort to reduce noise). In this project, the quenching section is already planned to operate at $R_{\mathrm{w}} = 5.6$, which falls within a reasonable range.
* Finer atomization of the injected water improves the suppression effect. Increasing injection pressure is one way to enhance atomization, but parasitic noise is reportedly generated at pressures above approximately 10 bar. A pressure range of approximately 2–10 bar is considered preferable, and 8 bar was used in the cited example.
* Orifice design: A flat-fan nozzle is adopted, with a V-shaped cut at the outlet producing an elliptical opening. The spray angle is selected such that the water coverage spans approximately 75% of the nozzle exit diameter. In addition, rounding the injector flow passage inlet (with a radius approximately 1.5 times the passage diameter) and setting the passage length to approximately six times its diameter can improve injection flow reproducibility and suppress cavitation.
* Manifold design: Maintaining a velocity of 1 m/s inside the manifold can reduce pressure losses and allow uniform distribution of water flow rate and pressure among the injectors.

# CFD
In this project, frozen flow is assumed. Under this assumption, chemical reactions within the plume are neglected, and afterburning is therefore ignored. Although water injection and the resulting plume cooling are known to substantially suppress afterburning,

# Additional Mitigation Measures

* Installation of a centrifugal separator or demister
* Use of alkaline water for injection
* Additional water injection from above the deflector

# Notes

Water injectors are mainly used for two purposes: (1) reducing the plume temperature and thereby reducing thermal loads on the test facility, and (2) capturing chemical substances. In particular, for the second purpose, substances such as calcium may be added to the injected water.

A configuration consisting of a horizontal plume discharge, followed by a deflector and a vertical tower with water injection, appears suitable for a scrubber. I recall seeing this configuration in historical NASA documentation. On the other hand, recent test facilities also seem to frequently employ water injection immediately into a horizontal plume. Perhaps this is simply because such a system is easier to manufacture.

Is it relatively unusual to comprehensively address pollutants such as Al2O3 and HCl together?

* For the NASA Glenn Research Center facility built in 1957, documents are available on its construction history and functions, but apparently not as technical design documents.
* In studies of LOX/LH2 systems, the main exhaust products are described as H2O/CO2, so the subject is not generally discussed in terms of pollutants. Instead, the main concern is thermal loading from high-temperature plumes (LOX/LH2 plume temperature > 3000 K, versus approximately 2500 K for SRM plumes).
* The main pollutants are HCl and Al2O3. Cases of more than 99% Al2O3 collection have been reported; further investigation is needed. HCl is apparently treated by KOH injection. However, based on what I have read, KOH may not actually be essential, and pure water might suffice. Perhaps the captured liquid can simply be treated afterward. Or perhaps not? For absorption alone, pure water may be adequate, but using alkaline water seems important to prevent acid gas from being released again even if the water evaporates.
* The paper *NUMERICAL SIMULATION OF WATER COOLING OF THE PLUME OF AN EXPERIMENTAL SOLID ROCKET MOTOR* looks promising, but I cannot download it.
* Installing a demister appears to be a viable further mitigation strategy.
* The main paper by Saccone et al. considers a mass flow rate of approximately 0.2–1 kg/s, whereas Destinus's target range is 2–53 kg/s. This substantial difference in scale should be kept in mind.
* If the injection velocity itself, rather than the water mass flow rate, is important, the water flow may need to be restricted considerably relative to mdot_SRM, which could be problematic. Could a restricted flow passage be used?
*

# Questions for Destinus
* I found a reference suggesting that calcium is added to water to prevent acid mist formation. Is the current plan to use this kind of alkaline water, or pure water?
