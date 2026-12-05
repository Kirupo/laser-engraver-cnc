# Laser engraver CNC: 720 × 900 mm, belt-driven, GRBL

A large-format 2-axis laser engraver designed, built and commissioned during a fabrication internship at
[Vector4 Engineering](https://vector4engineering.com), Addis Ababa (Aug 2026). It was built to take small and
experimental marking jobs off the shop's busy production laser.
The finished machine was sold.

**Team:** Kirubel Girma and Mikiyas Elias.
**Full report:** [docs/laser_engraver_internship_report.pdf](docs/laser_engraver_internship_report.pdf)

![Finished machine](media/photos/20260821_150730.jpg)

## Specifications

| | |
|---|---|
| Travel | X 720 mm, Y 900 mm; Z manual focus (M8 lead screw) |
| Laser | LaserTree 40 W module, 450 nm blue diode |
| Motion | GT2 belt on 20T pulleys (40 mm/rev); 10 mm rods on SCS10UU blocks |
| Actuation | NEMA 17 (0.42 N·m): 1 on X, 2 on the Y gantry (dual drive) |
| Resolution | 1/16 microstepping → 80 steps/mm, 12.5 µm/step (theoretical) |
| Control | Arduino UNO + GRBL, CNC shield, A4988 drivers; open loop |
| Workflow | Artwork → LaserGRBL (G-code, power) → USB → GRBL |
| Moving mass (est.) | X carriage 1.14 kg, Y gantry 3.87 kg |

## What we did

- **Mechanical:** full machine modelled in SolidWorks (`cad/`, open `main assembly.SLDASM`; a STEP export and PDF drawing are included for viewers without SolidWorks); acrylic carriage and
  gantry side plates, rectangular-hollow-section frame, glass work bed.
- **Sizing:** load analysis for both axes (inertia + friction at 0.5 m/s², µ = 0.02): 0.79 N on X,
  ~2.7 N on Y. Required torque is ~0.005 N·m (X) and ~0.009 N·m per Y motor, far inside the NEMA 17
  pull-out curve at the 150 rpm operating point.
- **Electrical:** wiring of UNO, CNC shield, A4988 current setting, laser driver and supply.
- **Firmware and calibration:** GRBL configured for 80 steps/mm on both axes, the two Y motors synchronised, axis
  direction and travel calibrated.
- **Modelling:** kinematic step-to-position model and a full electromechanical (voltage → current → torque →
  carriage) model for each axis, simulated in MATLAB/Simulink.

## Photos

| | | |
|---|---|---|
| ![X carriage plate](media/photos/20260811_102530.jpg) | ![X carriage with motor and bearings](media/photos/20260811_102532.jpg) | ![Laser module and power electronics](media/photos/20260811_150312.jpg) |
| X carriage plate, SCS10UU blocks | Carriage with NEMA 17 and idlers | Laser module and driver |
| ![Arduino and CNC shield](media/photos/20260821_150823.jpg) | ![LaserGRBL job](media/photos/20260811_145351.jpg) | ![Laser running](media/photos/20260820_185144.jpg) |
| UNO + CNC shield + A4988 | Job set up in LaserGRBL | First laser test |
| ![Top view](media/photos/20260821_150751.jpg) | ![Mikiyas Elias with the machine](media/photos/20260821_150926.jpg) | ![Kirubel Girma with the machine](media/photos/20260821_150951.jpg) |
| Gantry over the glass bed | Mikiyas Elias | Kirubel Girma |

Demo video: [`media/demo.mp4`](media/demo.mp4) (18 s, the laser head engraving acrylic; the 4K originals are kept out of git).

## Simulation

![SolidWorks model](cad/main%20assembly.jpg)

Run `sim/run_laser_axes.m` (base MATLAB, no toolboxes). It loads `sim/laser_cnc_params.m` and writes the
plots below to `sim/results/`.

| Model | Result |
|---|---|
| Step → position (GRBL) | x(s)/f_step(s) = 1/(80 s); 8000 steps/s → 100 mm/s |
| X axis, 12 V step | 0.27 m/s steady, 0.36 m/s peak at 5 ms (33 % overshoot, ζ = 0.33), settles in ~18 ms |
| Y axis, 12 V step | 0.27 m/s steady, 0.33 m/s peak at 7 ms (23 % overshoot, ζ = 0.43), settles in ~17 ms |

![X axis step response](sim/results/x_axis_step.png)
![Y axis step response](sim/results/y_axis_step.png)

Per axis, with n motors driving: v(s)/V(s) = n·Kt / (L·m·r s² + (R·m·r + L·b·r) s + R·b·r + n·Ke·Kt/r).
Note that the closed-form X and Y transfer functions printed in §3.3.31–3.3.32 of the report contain expansion
errors; the Simulink results in §4.1 and the model here are correct and agree with each other.

**Limits of the model.** The masses, damping and rotor inertia are estimates. A stepper on an A4988 is
current-chopped and step-commanded, so the voltage-driven model overstates the inrush (3.2 A peak vs the
driver's 2 A limit) and its steady speed is not the machine's top speed; GRBL's max-rate and acceleration
settings set that. The motion is open loop, so lost steps are not detected.

## Next steps (if rebuilt)

Homing switches on both axes, a motorised Z for focus, encoders or closed-loop steppers, an enclosure with
interlock and fume extraction for the Class 4 laser.

## Folder layout

- `cad/`: SolidWorks parts and assemblies, plus `main assembly.STEP` and a PDF drawing
- `sim/`: MATLAB model and results
- `sim/original/`: the Simulink models from the project (`laser_cnc_openloop.slx`, and `laser_cnc_camera_pid.slx`, a proposed camera-feedback PID loop) with their builder script `km.m`, which uses an earlier, lighter parameter set
- `docs/`: internship report (PDF)
- `media/`: photos (JPG; HEIC and 4K video originals are git-ignored)
