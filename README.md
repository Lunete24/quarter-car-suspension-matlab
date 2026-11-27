# Quarter-Car Suspension Model – MATLAB

An interactive MATLAB project that models one corner of a vehicle as a **2-degree-of-freedom mass-spring-damper system** and analyzes its dynamic response to different road conditions.

This project was developed for a **System Dynamics** course. It brings together the core topics of the course: deriving equations of motion, state-space representation, modal analysis, and time- and frequency-domain response.

> **Note:** The source code comments and the command-window prompts are in Turkish.

---

## Model

```
        +-----------+
        |    ms     |   <- sprung mass (vehicle body),     position xs
        +-----------+
          |       |
         ks       cs     <- suspension spring + damper
          |       |
        +-----------+
        |    mu     |   <- unsprung mass (wheel/axle),     position xu
        +-----------+
          |       |
         kt       ct     <- tire stiffness + damping
          |       |
   ~~~~~~~~~~~~~~~~~~~~~  <- road profile zr(t)
```

### Equations of motion

Applying Newton's second law to each mass (positions measured from static equilibrium):

$$m_s\ddot{x}_s = -k_s(x_s-x_u) - c_s(\dot{x}_s-\dot{x}_u)$$

$$m_u\ddot{x}_u = k_s(x_s-x_u) + c_s(\dot{x}_s-\dot{x}_u) - k_t(x_u-z_r) - c_t(\dot{x}_u-\dot{z}_r)$$

### State-space representation

With the state vector $\mathbf{x} = [x_s,\ \dot{x}_s,\ x_u,\ \dot{x}_u]^T$ and input $\mathbf{u} = [z_r,\ \dot{z}_r]^T$, the system is written as $\dot{\mathbf{x}} = A\mathbf{x} + B\mathbf{u}$:

$$
A = \begin{bmatrix}
0 & 1 & 0 & 0 \\
-\frac{k_s}{m_s} & -\frac{c_s}{m_s} & \frac{k_s}{m_s} & \frac{c_s}{m_s} \\
0 & 0 & 0 & 1 \\
\frac{k_s}{m_u} & \frac{c_s}{m_u} & -\frac{k_s+k_t}{m_u} & -\frac{c_s+c_t}{m_u}
\end{bmatrix},
\qquad
B = \begin{bmatrix}
0 & 0 \\ 0 & 0 \\ 0 & 0 \\ \frac{k_t}{m_u} & \frac{c_t}{m_u}
\end{bmatrix}
$$

---

## Features

- **Interactive input:** masses, stiffnesses, damping coefficients, road type, and vehicle speed are entered by the user (press Enter to accept the default).
- **Three road profiles:** bump, pothole, and sinusoidal (wavy) road.
- **Modal analysis:** natural frequencies and damping ratios from the eigenvalues of the A matrix.
- **Time response:** numerical solution with `ode45`.
- **Frequency response:** road-to-body and road-to-wheel transmissibility.
- **Parameter sweep:** effect of suspension damping ($c_s$) on ride comfort and road holding.
- **Wheel lift-off check:** warns if the tire loses contact with the road.
- **Animation:** optional 2D animation of the system's motion.
- **No toolboxes required:** uses only core MATLAB functions.

---

## Getting Started

1. Clone the repository or download `ceyrek_arac_modeli.m`:
   ```bash
   git clone https://github.com/<username>/<repository>.git
   ```
2. In MATLAB, navigate to the folder containing the file.
3. Run:
   ```matlab
   ceyrek_arac_modeli
   ```
4. Enter the requested values or press **Enter** to use the defaults.

### Requirements

- MATLAB **R2018b** or later (needed for `xline`/`yline`)
- No additional toolboxes

---

## Parameters

| Parameter | Description | Default | Unit |
|---|---|---|---|
| `ms` | Sprung mass (1/4 of vehicle body) | 300 | kg |
| `mu` | Unsprung mass (wheel + axle) | 40 | kg |
| `ks` | Suspension spring stiffness | 20,000 | N/m |
| `cs` | Suspension damping coefficient | 1,500 | N·s/m |
| `kt` | Tire stiffness | 200,000 | N/m |
| `ct` | Tire damping coefficient | 50 | N·s/m |
| `V` | Vehicle speed | 36 | km/h |
| `h` | Bump/pothole height (amplitude for sine road) | 5 (2) | cm |
| `L` | Bump/pothole length (wavelength for sine road) | 1 (5) | m |

---

## Outputs

The program prints a modal analysis and simulation summary to the command window, then opens six figure windows:

| # | Figure | Contents |
|---|---|---|
| 1 | Time response | Road, wheel, and body displacement; suspension deflection; body acceleration |
| 2 | Velocities and forces | Vertical velocities; spring and damper forces; tire–road contact force |
| 3 | Phase portraits | Position vs. velocity for body and wheel |
| 4 | Frequency response | $\|x_s/z_r\|$, $\|x_u/z_r\|$, $\|a_s/z_r\|$, $\|(x_s-x_u)/z_r\|$ |
| 5 | Pole map | Eigenvalues of A with damping ratios |
| 6 | $c_s$ comparison | Comfort vs. road-holding trade-off for five damping values |

### Sample results (default parameters)

| Quantity | Value |
|---|---|
| Body mode natural frequency | ≈ 1.26 Hz (ζ ≈ 0.27) |
| Wheel-hop mode natural frequency | ≈ 11.6 Hz (ζ ≈ 0.27) |
| Max. body displacement | ≈ 1.7 cm |
| Max. suspension deflection | ≈ 5.1 cm |
| Max. body acceleration | ≈ 12.6 m/s² |

> In the default scenario (36 km/h over a 5 cm × 1 m bump), the dynamic tire force exceeds the static load and the program issues a **wheel lift-off** warning. Lowering the speed or lengthening the bump removes this condition.

<!-- Add screenshots to an images/ folder and uncomment the lines below:
![Time response](images/time_response.png)
![Frequency response](images/frequency_response.png)
-->

---

## Code Structure

```
ceyrek_arac_modeli.m
├── 1) User input
├── 2) Model setup and modal analysis
├── 3) Simulation and summary
├── 4–9) Plots
├── 10) Optional animation
└── Local functions
    ├── oku()           – validated user input
    ├── model()         – builds A and B matrices
    ├── yolProfili()    – road height and its derivative
    ├── simule()        – solves with ode45
    ├── ciktilar()      – computes physical quantities (forces, acceleration, ...)
    ├── frekansCevabi() – H(jω) = (jωI − A)⁻¹ B u
    └── animasyon()     – 2D visualization
```

---

## Future Work

- [ ] **3-DOF model** with a seat + driver mass
- [ ] Generalized $M\ddot{x} + C\dot{x} + Kx = F$ matrix formulation
- [ ] Series spring–damper (Maxwell) connection
- [ ] Random road profiles according to ISO 8608
- [ ] Active/semi-active suspension control (Skyhook, PID, LQR)
- [ ] Comparison with a Simulink model
- [ ] Extension to a half-car model (pitch motion)

---

## References

- Ogata, K. – *System Dynamics*
- Gillespie, T. D. – *Fundamentals of Vehicle Dynamics*
- Rajamani, R. – *Vehicle Dynamics and Control*

---

## License

This project is licensed under the [MIT License](LICENSE).
