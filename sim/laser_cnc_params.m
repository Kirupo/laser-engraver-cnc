%% LASER CNC ENGRAVER - model parameters
% Source: internship report, Appendix B (Kirubel Girma, Mikiyas Elias, Vector4 Engineering, 2026).
% Machine: X = 1 x NEMA 17, Y = 2 x NEMA 17 (gantry), Z = manual M8 lead screw.
% Drive:   Arduino UNO + GRBL + CNC shield + A4988, GT2 belt on 20T pulleys.
% Values marked (est.) are engineering estimates, not measurements.

%% Machine
x_travel = 720;            % mm
y_travel = 900;            % mm

%% Motor (NEMA 17, supplier data unless noted)
step_angle_deg = 1.8;
steps_per_rev  = 360/step_angle_deg;   % 200
holding_torque = 0.42;     % N.m
motor_current  = 1.5;      % A rated
R  = 1.6;                  % ohm
L  = 3.8e-3;               % H
Jm = 5.4e-6;               % kg.m^2 (est.)
Kt = holding_torque/motor_current;     % 0.28 N.m/A
Ke = 0.28;                 % V/(rad/s), SI-equivalent to Kt

%% Driver
microstep = 16;            % A4988 1/16
V_supply  = 12;            % V, step input used in the Simulink runs

%% Belt and pulley
belt_pitch_mm = 2;
pulley_teeth  = 20;
belt_travel_mm = pulley_teeth*belt_pitch_mm;   % 40 mm/rev
r = (belt_travel_mm/1000)/(2*pi);              % 6.366 mm pitch radius
steps_per_mm = steps_per_rev*microstep/belt_travel_mm;   % 80

%% Moving masses (est.)
mx = 0.45 + 0.15 + 0.18 + 0.28 + 0.08;         % laser, mount, 3x SCS10UU, motor, clamp+wiring = 1.14 kg
my = mx + 0.89 + 0.89 + 0.24 + 2*0.28 + 0.15;  % X carriage, rods, acrylic plates, 4x SCS10UU, 2 motors, belt = 3.87 kg
nx = 1; ny = 2;
mx_eff = mx + nx*Jm/r^2;
my_eff = my + ny*Jm/r^2;

%% Motion and friction (design assumptions)
vmax  = 0.1;   % m/s
accel = 0.5;   % m/s^2
mu    = 0.02;
g     = 9.81;
bx = mu*mx*g/vmax;   % equivalent viscous damping, N.s/m
by = mu*my*g/vmax;

%% Voltage-to-velocity models (n motors in parallel per axis)
%   V = (R + L s) I + Ke*v/r,   n*Kt*I/r = m_eff*s*v + b*v
%   v(s)/V(s) = n*Kt / (L*m*r s^2 + (R*m*r + L*b*r) s + (R*b*r + n*Ke*Kt/r))
%   position = velocity / s
den_x = [L*mx_eff*r, R*mx_eff*r + L*bx*r, R*bx*r + nx*Ke*Kt/r];
den_y = [L*my_eff*r, R*my_eff*r + L*by*r, R*by*r + ny*Ke*Kt/r];
num_x = nx*Kt;
num_y = ny*Kt;
