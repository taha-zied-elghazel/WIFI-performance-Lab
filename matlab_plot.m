% 1. Setup paths
baselinePath = '/Users/tahaziedelghazel/Desktop/CYBER SECURITY MASTER/WIRELESS AND DEVICE-TO-DEVICE COMMUNICATION SECURITY/WIFI_REPORT /Without_attack.txt';
attackPath   = '/Users/tahaziedelghazel/Desktop/CYBER SECURITY MASTER/WIRELESS AND DEVICE-TO-DEVICE COMMUNICATION SECURITY/WIFI_REPORT /With_attack.txt';

% UPDATED: Function captures (Start_Time)-(End_Time) Bitrate Unit
extractData = @(str) regexp(str, '\[\s*\d+\]\s+(\d+\.\d+)-(\d+\.\d+)\s+sec\s+[\d\.]+\s+\w+Bytes\s+([\d\.]+)\s+(\w*)bits/sec', 'tokens');

% 2. Process Baseline File
rawBaseline = fileread(baselinePath);
tokensBase  = extractData(rawBaseline);
dataBase    = vertcat(tokensBase{:});
startTimeB  = str2double(dataBase(:,1));
endTimeB    = str2double(dataBase(:,2));
speedBase   = str2double(dataBase(:,3));
unitsBase   = dataBase(:,4);

% FILTER: Keep only 1-second intervals
isIntervalB = (endTimeB - startTimeB) < 2;
timeBase    = endTimeB(isIntervalB);
speedBase   = speedBase(isIntervalB);
unitsBase   = unitsBase(isIntervalB);
speedBase(strcmp(unitsBase, 'M')) = speedBase(strcmp(unitsBase, 'M')); 
speedBase(strcmp(unitsBase, ''))  = speedBase(strcmp(unitsBase, '')) / 1e6; 

% 3. Process Attack File
rawAttack = fileread(attackPath);
tokensAtk = extractData(rawAttack);
dataAtk   = vertcat(tokensAtk{:});
startTimeA = str2double(dataAtk(:,1));
endTimeA   = str2double(dataAtk(:,2));
speedAtk   = str2double(dataAtk(:,3));
unitsAtk   = dataAtk(:,4);

isIntervalA = (endTimeA - startTimeA) < 2;
timeAtk     = endTimeA(isIntervalA);
speedAtk    = speedAtk(isIntervalA);
unitsAtk    = unitsAtk(isIntervalA);

% Handle the "bits/sec" cases (which are 0.00 in your log)
speedAtk(strcmp(unitsAtk, '')) = 0; 

% 4. Generate the Comparison Plot
figure('Color', 'w', 'Position', [100, 100, 1000, 500]);
hold on;

% Plot Baseline (Blue)
plot(timeBase, speedBase, '-o', 'Color', [0 0.4470 0.7410], 'LineWidth', 1, ...
    'MarkerSize', 3, 'DisplayName', 'TCP Baseline (No Attack)');

% Plot Attack (Orange/Red)
plot(timeAtk, speedAtk, '-s', 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 1, ...
    'MarkerSize', 3, 'DisplayName', 'TCP Under UDP Flood Attack');

% --- NEW: HIGHLIGHT THE 0 BITS/SEC OUTAGES ---
% Find all points where the speed is exactly 0
zerosIdx = find(speedAtk == 0);
plot(timeAtk(zerosIdx), speedAtk(zerosIdx), 'ro', 'MarkerSize', 8, 'LineWidth',0.5, ...
    'DisplayName', 'Total Outage (0 Mbps)');


% 5. Formatting
title('Network Analysis: Impact of UDP Flood (DOS attack) on TCP goodput', 'FontSize', 12);
xlabel('Time (seconds)', 'FontSize', 10);
ylabel('Goodput (Mbits/sec)', 'FontSize', 10);
grid on;
legend('Location', 'northeast');
set(gca, 'FontSize', 11);

% Fix the axes so 0 is clearly visible at the bottom
ylim([0, max(speedBase)+20]); 
xlim([0, max(timeBase)]);

hold off;