%% Run the three axis models from the report and print the key numbers.
% Base MATLAB only (ode45); no Simulink or Control System Toolbox needed.
% Writes PNGs to sim/results/.
clear; clc; close all;
here = fileparts(mfilename('fullpath'));
run(fullfile(here,'laser_cnc_params.m'));
outdir = fullfile(here,'results');
if ~exist(outdir,'dir'), mkdir(outdir); end

%% 1. Step-to-position (what GRBL actually commands)
fstep = 8000;                      % steps/s
t = linspace(0,10,200);
x = fstep/steps_per_mm*t;          % mm
f1 = figure('Position',[100 100 600 320]);
plot(t,x,'LineWidth',1.4); grid on;
xlabel('time (s)'); ylabel('position (mm)');
title('Step-to-position model: 8000 steps/s at 80 steps/mm');
exportgraphics(f1,fullfile(outdir,'kinematic_position.png'),'Resolution',150);
fprintf('Kinematic:  %.0f steps/mm, %.4f mm/step, %.0f mm/s at %d steps/s\n', ...
        steps_per_mm, 1/steps_per_mm, fstep/steps_per_mm, fstep);

%% 2-3. 12 V step into the X and Y electromechanical models
axes_ = {'X', mx_eff, bx, nx; 'Y', my_eff, by, ny};
for k = 1:2
    [name,m,b,n] = axes_{k,:};
    rhs = @(t,s) [ (V_supply - R*s(1) - Ke*s(2)/r)/L ;
                   (n*Kt*s(1)/r - b*s(2))/m ;
                   s(2) ];
    tt = linspace(0,0.1,4001)';
    [~,S] = ode45(rhs, tt, [0 0 0], odeset('MaxStep',1e-5));
    i = S(:,1); v = S(:,2);
    vss = v(end); [vpk,kp] = max(v);
    ts = tt(find(abs(v-vss) > 0.02*vss, 1, 'last'));
    fprintf(['%s-axis:     v_ss = %.3f m/s, peak %.3f m/s at %.1f ms (%.0f%% overshoot), ' ...
             '2%% settling %.0f ms, peak current %.2f A\n'], ...
             name, vss, vpk, 1000*tt(kp), 100*(vpk-vss)/vss, 1000*ts, max(i));
    f = figure('Position',[100 100 900 320]);
    subplot(1,2,1); plot(1000*tt,i,'LineWidth',1.4); grid on;
    xlabel('time (ms)'); ylabel('phase current (A)'); title([name '-axis current, 12 V step']);
    subplot(1,2,2); plot(1000*tt,v,'LineWidth',1.4); hold on; yline(vss,'--'); grid on;
    xlabel('time (ms)'); ylabel('carriage velocity (m/s)'); title([name '-axis velocity']);
    exportgraphics(f,fullfile(outdir,[lower(name) '_axis_step.png']),'Resolution',150);
end
