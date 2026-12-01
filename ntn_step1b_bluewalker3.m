%% STEP 1B: Real BlueWalker 3 trajectory over Hyderabad
% Requires Satellite Communications Toolbox and internet access.
% This script does not modify any previous project files.

clear; clc; close all;

fprintf('NTN PROJECT - STEP 1B\n');
fprintf('AST SpaceMobile BlueWalker 3 / Hyderabad\n\n');

%% 1. Download orbital data for BlueWalker 3
tleURL = ['https://celestrak.org/NORAD/elements/gp.php?', ...
          'CATNR=53807&FORMAT=TLE'];
tleFile = 'bluewalker3_current.tle';

try
    websave(tleFile, tleURL);
catch ME
    error(['Could not download BlueWalker 3 orbital data. ', ...
           'Check internet access and rerun. Details: %s'], ME.message);
end

%% 2. Validate and read the TLE file
fid = fopen(tleFile, 'r');
if fid < 0
    error('Could not open the downloaded orbital data file.');
end

lines = {};
while ~feof(fid)
    line = strtrim(fgetl(fid));
    if ~isempty(line)
        lines{end+1,1} = line; %#ok<SAGROW>
    end
end
fclose(fid);

idx = find(startsWith(lines, '1 '), 1, 'first');

if isempty(idx) || idx < 2 || idx == numel(lines)
    error(['Downloaded data is not a valid three-line TLE. ', ...
           'The provider may have changed its response format.']);
end

tleName = lines{idx-1};
tleLine1 = lines{idx};
tleLine2 = lines{idx+1};

if ~startsWith(tleLine2, '2 ')
    error('TLE validation failed: orbital line 2 is missing.');
end

if ~contains(tleLine1, '53807') || ~contains(tleLine2, '53807')
    error('Downloaded TLE does not match NORAD ID 53807.');
end

% Write only the selected satellite's three TLE lines.
fid = fopen(tleFile, 'w');
fprintf(fid, '%s\n%s\n%s\n', tleName, tleLine1, tleLine2);
fclose(fid);

fprintf('Satellite: %s\n', tleName);
fprintf('NORAD ID: 53807\n');
fprintf('TLE downloaded and basic validation passed.\n\n');

%% 3. Create a 24-hour satellite scenario
startTime = datetime('now', 'TimeZone', 'UTC');
stopTime = startTime + hours(24);
sampleTime = 10;  % seconds

sc = satelliteScenario(startTime, stopTime, sampleTime);
sat = satellite(sc, tleFile);

%% 4. Add the Hyderabad receiver location
gs = groundStation(sc, 17.395, 78.471, ...
    'Name', 'Hyderabad Receiver');

%% 5. Find satellite passes
ac = access(sat, gs);
passTable = accessIntervals(ac);

fprintf('Hyderabad coordinates: 17.395 N, 78.471 E\n');
fprintf('Analysis period: next 24 hours (UTC)\n\n');

if isempty(passTable)
    fprintf('No passes found during this 24-hour interval.\n');
    fprintf('Try extending the analysis window in the next step.\n');
else
    disp(passTable(:, {'StartTime','EndTime','Duration'}));
    writetable(passTable, 'bluewalker3_hyderabad_passes.csv');
    fprintf('\nPass table saved to bluewalker3_hyderabad_passes.csv\n');
end

%% 6. Show the scenario
fprintf('\nSTEP 1B completed successfully.\n');
fprintf('The trajectory is propagated from public orbital elements;\n');
fprintf('it is not a direct live measurement of satellite position.\n');

try
    satelliteScenarioViewer(sc);
catch
    fprintf('3D viewer could not open; pass calculations are still available.\n');
end