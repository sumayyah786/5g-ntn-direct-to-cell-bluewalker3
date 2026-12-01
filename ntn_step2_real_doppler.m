%% STEP 2: Real-orbit Doppler analysis over Hyderabad
% Satellite: AST SpaceMobile BlueWalker 3 (NORAD 53807)
% Receiver: Hyderabad, India
% Carrier frequency: 2 GHz (assumed simulation frequency)

clear; clc; close all;

fprintf('STEP 2: REAL-ORBIT DOPPLER ANALYSIS\n\n');

%% 1. Download and validate current TLE
tleURL = ['https://celestrak.org/NORAD/elements/gp.php?', ...
          'CATNR=53807&FORMAT=TLE'];
tleFile = 'bluewalker3_step2.tle';

try
    websave(tleFile,tleURL);
catch ME
    error('TLE download failed. Check internet. Details: %s',ME.message);
end

fid = fopen(tleFile,'r');
if fid < 0
    error('Cannot open downloaded TLE file.');
end

lines = {};
while ~feof(fid)
    line = strtrim(fgetl(fid));
    if ~isempty(line)
        lines{end+1,1} = line; %#ok<SAGROW>
    end
end
fclose(fid);

idx = find(startsWith(lines,'1 '),1,'first');

if isempty(idx) || idx < 2 || idx+1 > numel(lines)
    error('Downloaded file does not contain a valid three-line TLE.');
end

name = lines{idx-1};
line1 = lines{idx};
line2 = lines{idx+1};

if ~startsWith(line2,'2 ') || ...
        ~contains(line1,'53807') || ~contains(line2,'53807')
    error('TLE validation failed: expected NORAD ID 53807.');
end

fid = fopen(tleFile,'w');
fprintf(fid,'%s\n%s\n%s\n',name,line1,line2);
fclose(fid);

fprintf('Satellite: %s\n',name);

%% 2. Create a 24-hour scenario
sampleTime = 1;               % seconds
fc = 2e9;                     % 2 GHz carrier
c = 299792458;                % speed of light, m/s

startTime = datetime('now','TimeZone','UTC');
stopTime = startTime + hours(24);

sc = satelliteScenario(startTime,stopTime,sampleTime);
sat = satellite(sc,tleFile);

gs = groundStation(sc,17.395,78.471, ...
    'Name','Hyderabad Receiver');

%% 3. Calculate visibility intervals
ac = access(sat,gs);
passes = accessIntervals(ac);

if isempty(passes)
    error(['No visible pass found in the next 24 hours. ', ...
        'Try a longer scenario window.']);
end

disp('Predicted satellite passes (UTC):');
disp(passes(:,{'StartTime','EndTime','Duration'}));

%% 4. Calculate azimuth, elevation and slant range
% AER returns values over the scenario simulation time.
[az,el,slantRange] = aer(gs,sat);

az = squeeze(az);
el = squeeze(el);
slantRange = squeeze(slantRange);

az = az(:);
el = el(:);
slantRange = slantRange(:);

time = (startTime:seconds(sampleTime):stopTime)';
n = min([numel(time),numel(az),numel(el),numel(slantRange)]);

time = time(1:n);
az = az(1:n);
el = el(1:n);
slantRange = slantRange(1:n);

%% 5. Derive range rate and Doppler
% Positive range rate means the satellite is moving away.
% Doppler convention: approaching satellite -> positive Doppler.
rangeRate = gradient(slantRange,sampleTime);  % m/s
dopplerHz = -(fc/c).*rangeRate;
dopplerRateHzps = gradient(dopplerHz,sampleTime);

visible = el >= 0;

%% 6. Save results
Results = table(time,az,el,slantRange/1000,rangeRate/1000, ...
    dopplerHz,dopplerRateHzps,visible, ...
    'VariableNames',{'TimeUTC','Azimuth_deg','Elevation_deg', ...
    'SlantRange_km','RangeRate_kmps','Doppler_Hz', ...
    'DopplerRate_Hzps','Visible'});

writetable(Results,'bluewalker3_hyderabad_doppler.csv');
save('bluewalker3_hyderabad_doppler.mat','Results','passes');

fprintf('\nSaved: bluewalker3_hyderabad_doppler.csv\n');

%% 7. Plot elevation and Doppler during the pass
figure('Name','BlueWalker 3 - Hyderabad Elevation');
plot(time,el,'LineWidth',1.2);
hold on;
yline(0,'--');
grid on;
xlabel('Time (UTC)');
ylabel('Elevation (degrees)');
title('Satellite Elevation over Hyderabad');

figure('Name','BlueWalker 3 - Hyderabad Doppler');
plot(time,dopplerHz/1000,'LineWidth',1.2);
hold on;
yline(0,'--');
grid on;
xlabel('Time (UTC)');
ylabel('Doppler shift (kHz)');
title('Predicted Doppler at 2 GHz');

figure('Name','BlueWalker 3 - Doppler Rate');
plot(time,dopplerRateHzps,'LineWidth',1.2);
grid on;
xlabel('Time (UTC)');
ylabel('Doppler rate (Hz/s)');
title('Doppler Rate over Hyderabad');

%% 8. Print visible-pass summary
idxVisible = find(visible);

if isempty(idxVisible)
    fprintf('No above-horizon samples were found.\n');
else
    fprintf('\nAbove-horizon samples: %d\n',numel(idxVisible));
    fprintf('Maximum elevation: %.2f degrees\n',max(el(idxVisible)));
    fprintf('Visible-pass Doppler range: %.2f to %.2f Hz\n', ...
        min(dopplerHz(idxVisible)),max(dopplerHz(idxVisible)));
    fprintf('Maximum absolute Doppler rate: %.2f Hz/s\n', ...
        max(abs(dopplerRateHzps(idxVisible))));
end

fprintf('\nSTEP 2 COMPLETE if all three plots and the CSV are created.\n');