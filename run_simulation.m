%% MiniSat attitude determination and control: run the simulation
% Spacecraft Attitude Dynamics, Politecnico di Milano, A.Y. 2021-22 (team project)
%
% Runs one full orbit (10,760 s, fixed step 0.1 s, ode4) of the Simulink
% model Final_Simulation.slx and plots the body angular velocity and the
% attitude quaternion. Pointing error, estimation error, actuator activity
% and disturbance torques are shown by the scopes inside the model.
%
% All spacecraft, orbit, sensor and actuator data are defined in the Data
% subsystem of the model, so no setup script is needed.
%
% Requires Simulink, Aerospace Blockset and Simulink 3D Animation
% (vector utility blocks), R2021a or later.

clear; clc; close all;
root = fileparts(mfilename('fullpath'));
addpath(root);

out = sim('Final_Simulation');

t     = out.Omega_B.Time;
omega = samples_as_rows(out.Omega_B);         % [rad/s]
quat  = samples_as_rows(out.q_normalized);    % [-]

figure
plot(t, rad2deg(omega))
grid on
xlabel('Time [s]')
ylabel('\omega [deg/s]')
legend('\omega_1', '\omega_2', '\omega_3')
title('Body angular velocity')

figure
plot(out.q_normalized.Time, quat)
grid on
xlabel('Time [s]')
ylabel('q [-]')
legend('q_1', 'q_2', 'q_3', 'q_4')
title('Attitude quaternion')

function X = samples_as_rows(ts)
% Return the samples of a logged timeseries as an N-by-k array
% (To Workspace stores vector signals either as N-by-k or as k-by-1-by-N).
X = squeeze(ts.Data);
if size(X, 1) ~= numel(ts.Time)
    X = X.';
end
end
