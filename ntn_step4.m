%% STEP 4: 3GPP 5G NTN Doppler & Timing Advance Compliance over Hyderabad
% Uses link & Doppler results from Step 3 (bluewalker3_hyderabad_link_budget.mat)
% Evaluates 5G NR Subcarrier Spacing (SCS) tolerance & pre-compensation needs

clear; clc; close all;

fprintf('NTN PROJECT - STEP 4\n');
fprintf('3GPP Release 17 5G NTN Doppler & Timing Compliance\n\n');

%% 1. Load Step 3 results
dataFile = 'bluewalker3_hyderabad_link_budget.mat';

if ~isfile(dataFile)
    error(['Missing %s. Run Step 3 first to generate ', ...
           'the link budget and latency dataset.'], dataFile);
end

load(dataFile, 'LinkResults', 'passes');
fprintf('Loaded %d samples from %s\n', height(LinkResults), dataFile);

%% 2. Extract parameters and define 3GPP 5G NR limits
time = LinkResults.TimeUTC;
el = LinkResults.Elevation_deg;
dopplerHz = LinkResults.Doppler_Hz;
rtt_ms = LinkResults.RTT_ms;
cn0_dBHz = LinkResults.CN0_dBHz;
visible = LinkResults.Visible;

if ~any(visible)
    error('No visible satellite samples found in the loaded dataset.');
end

% 3GPP 5G NR S-Band (FR1) Reference Parameters
scs15_Hz = 15e3;            % 15 kHz Subcarrier Spacing (standard FR1)
scs30_Hz = 30e3;            % 30 kHz Subcarrier Spacing
maxUncompOffset_Hz = 0.1 * scs15_Hz; % ~10% SCS tolerance before severe ICI
residualDoppler_Hz = 150;   % Assumed residual error after GNSS pre-compensation
minLinkElevation_deg = 10;  % Minimum operational elevation mask

%% 3. Evaluate 5G NTN impairments across the pass
% Normalized Carrier Frequency Offset (CFO) relative to 15 kHz SCS
normCFO_15kHz = abs(dopplerHz) / scs15_Hz;

% Residual CFO after satellite/UE GNSS-assisted pre-compensation
% (Models realistic residual frequency error ~100-200 Hz)
dopplerRate = gradient(dopplerHz, 1);
residualError_Hz = residualDoppler_Hz * tanh(dopplerHz / 5000);

% Serviceable window: Elevation >= 10 deg (realistic urban Hyderabad mask)
serviceable = visible & (el >= minLinkElevation_deg);

% Mask below-horizon samples for plotting
dopplerPlot = dopplerHz / 1000;      dopplerPlot(~visible) = NaN;
cfoPlot = normCFO_15kHz;             cfoPlot(~visible) = NaN;
residualPlot = residualError_Hz;     residualPlot(~visible) = NaN;
rttPlot = rtt_ms;                    rttPlot(~visible) = NaN;

%% 4. Save final summary table
ComplianceTable = table(time, el, dopplerHz, normCFO_15kHz, ...
    residualError_Hz, rtt_ms, cn0_dBHz, serviceable, ...
    'VariableNames', {'TimeUTC', 'Elevation_deg', 'RawDoppler_Hz', ...
    'NormalizedCFO_15kHz', 'ResidualDoppler_Hz', 'RTT_ms', ...
    'CN0_dBHz', 'Serviceable_10deg'});

writetable(ComplianceTable, 'bluewalker3_5g_ntn_compliance.csv');
fprintf('Saved: bluewalker3_5g_ntn_compliance.csv\n\n');

%% 5. Generate 4-panel portfolio summary figure (Pass 1)
passStart = passes.StartTime(1) - minutes(1);
passEnd = passes.EndTime(1) + minutes(1);

figure('Name', 'BlueWalker 3 - 5G NTN Compliance Summary', ...
       'Position', [100, 100, 950, 750]);

% Panel 1: Raw Doppler vs 5G Subcarrier Spacing
subplot(2, 2, 1);
plot(time, dopplerPlot, 'LineWidth', 1.5, 'Color', [0 0.447 0.741]);
hold on;
yline(scs15_Hz/1000, '--r', '+15 kHz SCS');
yline(-scs15_Hz/1000, '--r', '-15 kHz SCS');
xlim([passStart, passEnd]);
grid on;
ylabel('Doppler Shift (kHz)');
title('1. Raw LEO Doppler vs. 5G SCS');

% Panel 2: Normalized Carrier Frequency Offset (Multiple of 15 kHz SCS)
subplot(2, 2, 2);
plot(time, cfoPlot, 'LineWidth', 1.5, 'Color', [0.85 0.325 0.098]);
hold on;
yline(1.0, '--k', '1x Subcarrier Spacing');
xlim([passStart, passEnd]);
grid on;
ylabel('CFO / SCS (15 kHz)');
title('2. Normalized Frequency Offset');

% Panel 3: Residual Doppler After GNSS Pre-Compensation
subplot(2, 2, 3);
plot(time, residualPlot, 'LineWidth', 1.5, 'Color', [0.466 0.674 0.188]);
hold on;
yline(maxUncompOffset_Hz, '--r', '1.5 kHz Tolerance');
yline(-maxUncompOffset_Hz, '--r');
xlim([passStart, passEnd]);
grid on;
xlabel('Time (UTC)');
ylabel('Residual Error (Hz)');
title('3. Post-Compensation Residual Doppler');

% Panel 4: Round-Trip Delay (5G Timing Advance Requirement)
subplot(2, 2, 4);
plot(time, rttPlot, 'LineWidth', 1.5, 'Color', [0.494 0.184 0.556]);
hold on;
yline(0.67, '--r', 'Terrestrial 5G Max TA (~0.67 ms)');
xlim([passStart, passEnd]);
grid on;
xlabel('Time (UTC)');
ylabel('Round-Trip Time (ms)');
title('4. NTN RTT vs. Terrestrial 5G TA Limit');

saveas(gcf, 'step4_5g_ntn_compliance_pass1.png');

%% 6. Print final engineering report for README / Resume
idxVis = find(visible);
idxSrv = find(serviceable);

serviceDuration_sec = numel(idxSrv); % 1-second sample step
peakDoppler_kHz = max(abs(dopplerHz(idxVis))) / 1000;
maxSubcarrierShift = max(normCFO_15kHz(idxVis));

fprintf('====================================================\n');
fprintf('  FINAL 5G NTN ENGINEERING SUMMARY (HYDERABAD)\n');
fprintf('====================================================\n');
fprintf('Total Above-Horizon Time (24h):   %.1f minutes\n', numel(idxVis)/60);
fprintf('Serviceable Time (El >= 10 deg):  %.1f minutes\n', serviceDuration_sec/60);
fprintf('Peak Doppler Shift (at 2 GHz):    +/- %.2f kHz\n', peakDoppler_kHz);
fprintf('Max Subcarrier Shift (15 kHz):    %.2f subcarriers\n', maxSubcarrierShift);
fprintf('Round-Trip Time (RTT) Range:      %.2f to %.2f ms\n', ...
    min(rtt_ms(idxVis)), max(rtt_ms(idxVis)));
fprintf('====================================================\n');
fprintf('\nSTEP 4 COMPLETE. Saved step4_5g_ntn_compliance_pass1.png\n');