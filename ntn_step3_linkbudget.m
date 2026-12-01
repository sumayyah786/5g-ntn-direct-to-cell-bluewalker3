clear; clc; close all;

fprintf('NTN PROJECT - STEP 3\n');
fprintf('5G Direct-to-Cell Link Budget & Latency Analysis\n\n');

% Loading Step 2 results
dataFile = 'bluewalker3_hyderabad_doppler.mat';

if ~isfile(dataFile)
    error(['Missing %s. Run Step 2 first to generate ', ...
           'the orbital and Doppler dataset.'], dataFile);
end

load(dataFile, 'Results', 'passes');
fprintf('Loaded %d time samples from %s\n', height(Results), dataFile);

% parameters and link constants
time = Results.TimeUTC;
el = Results.Elevation_deg;
slantRange_m = Results.SlantRange_km * 1000;
dopplerHz = Results.Doppler_Hz;
visible = Results.Visible;

if ~any(visible)
    error('No visible satellite samples found in the loaded dataset.');
end

% Physical and 3GPP NTN reference parameters 
fc = 2e9;                   % Carrier frequency: 2 GHz
c = 299792458;              % Speed of light: m/s
k_B = 1.380649e-23;         % Boltzmann constant: J/K

% Assumed Direct-to-Cell Downlink Parameters (LEO High-Gain Phased Array)
satEIRP_dBW = 34.0;         % Satellite EIRP per beam (dBW)
ueAntennaGain_dBi = 0.0;    % Standard smartphone antenna gain (dBi)
noiseFigure_dB = 7.0;       % Smartphone receiver noise figure (dB)
ambientTemp_K = 290;        % Standard noise temperature (K)
miscLoss_dB = 3.0;          % Polarization, body, and atmospheric loss (dB)

%propagation delay and link budget
oneWayDelay_ms = (slantRange_m / c) * 1000;
rtt_ms = 2 * oneWayDelay_ms;

% Free Space Path Loss (FSPL) in dB
fspl_dB = 20 * log10(slantRange_m) + 20 * log10(fc) - 147.55;

% Received Isotropic Power and (C/N0)
rxPower_dBW = satEIRP_dBW - fspl_dB - miscLoss_dB + ueAntennaGain_dBi;
noiseDensity_dBWHz = 10 * log10(k_B * ambientTemp_K) + noiseFigure_dB;
cn0_dBHz = rxPower_dBW - noiseDensity_dBWHz;

delayPlot = oneWayDelay_ms; delayPlot(~visible) = NaN;
fsplPlot = fspl_dB;         fsplPlot(~visible) = NaN;
cn0Plot = cn0_dBHz;         cn0Plot(~visible) = NaN;
elPlot = el;                elPlot(~visible) = NaN;

%Saving updated dataset
LinkResults = table(time, el, Results.SlantRange_km, dopplerHz, ...
    oneWayDelay_ms, rtt_ms, fspl_dB, rxPower_dBW, cn0_dBHz, visible, ...
    'VariableNames', {'TimeUTC', 'Elevation_deg', 'SlantRange_km', ...
    'Doppler_Hz', 'OneWayDelay_ms', 'RTT_ms', 'FSPL_dB', ...
    'RxPower_dBW', 'CN0_dBHz', 'Visible'});

writetable(LinkResults, 'bluewalker3_hyderabad_link_budget.csv');
save('bluewalker3_hyderabad_link_budget.mat', 'LinkResults', 'passes');
fprintf('Saved: bluewalker3_hyderabad_link_budget.csv\n\n');

% Plots
passStart = passes.StartTime(1) - minutes(1);
passEnd = passes.EndTime(1) + minutes(1);

figure('Name', 'BlueWalker 3 - 5G NTN Link Budget (Pass 1)', ...
       'Position', [100, 100, 900, 650]);

subplot(3, 1, 1);
plot(time, elPlot, 'LineWidth', 1.5, 'Color', [0 0.447 0.741]);
yline(10, '--r', '10 deg Min Elevation');
xlim([passStart, passEnd]);
grid on;
ylabel('Elevation (deg)');
title('Pass 1: Elevation, Propagation Delay & Signal Quality over Hyderabad');

subplot(3, 1, 2);
plot(time, delayPlot, 'LineWidth', 1.5, 'Color', [0.85 0.325 0.098]);
xlim([passStart, passEnd]);
grid on;
ylabel('1-Way Delay (ms)');

subplot(3, 1, 3);
plot(time, cn0Plot, 'LineWidth', 1.5, 'Color', [0.466 0.674 0.188]);
xlim([passStart, passEnd]);
grid on;
xlabel('Time (UTC)');
ylabel('C/N_0 (dB-Hz)');
saveas(gcf, 'step3_link_budget_pass1.png');

