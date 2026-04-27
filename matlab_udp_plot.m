% 1. Setup paths
baselinePath = '/Users/tahaziedelghazel/Desktop/CYBER SECURITY MASTER/WIRELESS AND DEVICE-TO-DEVICE COMMUNICATION SECURITY/WIFI_REPORT /udp_under_normal.txt';
attackPath   = '/Users/tahaziedelghazel/Desktop/CYBER SECURITY MASTER/WIRELESS AND DEVICE-TO-DEVICE COMMUNICATION SECURITY/WIFI_REPORT /udp_under_attack .txt';

% UPDATED: Robust Regex to handle varying spaces in UDP logs
extractData = @(str) regexp(str, '\[\s*\d+\]\s+(\d+\.\d+)-(\d+\.\d+)\s+sec\s+[\d\.]+\s+\w*Bytes\s+([\d\.]+)\s+(\w*)bits/sec', 'tokens');

% 2. Process Baseline File
rawBaseline = fileread(baselinePath);
tokensBase  = extractData(rawBaseline);
dataBase    = vertcat(tokensBase{:});
timeBaseFull = str2double(dataBase(:,2));
speedBaseFull = str2double(dataBase(:,3));
unitsBaseFull = dataBase(:,4);

% Filter summary and normalize
isIntervalB = (str2double(dataBase(:,2)) - str2double(dataBase(:,1))) < 2;
timeBase    = timeBaseFull(isIntervalB);
speedBase   = speedBaseFull(isIntervalB);
unitsBase   = unitsBaseFull(isIntervalB);
% Convert to Mbps (handles cases where iperf might drop to Kbits)
speedBase(strcmpi(unitsBase, 'K')) = speedBase(strcmpi(unitsBase, 'K')) / 1000;
speedBase(strcmpi(unitsBase, ''))  = speedBase(strcmpi(unitsBase, '')) / 1e6;

% 3. Process Attack File
rawAttack = fileread(attackPath);
tokensAtk = extractData(rawAttack);
dataAtk   = vertcat(tokensAtk{:});
timeAtkFull = str2double(dataAtk(:,2));
speedAtkFull = str2double(dataAtk(:,3));
unitsAtkFull = dataAtk(:,4);

% Filter summary
isIntervalA = (str2double(dataAtk(:,2)) - str2double(dataAtk(:,1))) < 2;
timeAtk     = timeAtkFull(isIntervalA);
speedAtk    = speedAtkFull(isIntervalA);
unitsAtk    = unitsAtk(isIntervalA);
% Convert to Mbps
speedAtk(strcmpi(unitsAtk, 'K')) = speedAtk(strcmpi(unitsAtk, 'K')) / 1000;
speedAtk(strcmpi(unitsAtk, ''))  = 0; % If unit is empty (bits/sec), it's 0 Mbps

% 4. Generate the Comparison Plot
figure('Color', 'w', 'Position', [100, 100, 1000, 500]);
hold on;

% Plot Baseline (Blue)
plot(timeBase, speedBase, '-o', 'Color', [0 0.4470 0.7410], 'LineWidth', 1, ...
    'MarkerSize', 4, 'DisplayName', 'UDP Baseline (Target: 50 Mbps)');

% Plot Attack (Orange)
plot(timeAtk, speedAtk, 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 1, ...
    'MarkerSize', 4, 'DisplayName', 'UDP Under Attack (Sender Side)');

% 5. Formatting
title('Network Analysis: Impact of UDP Flood (DOS attack) on UDP goodput', 'FontSize', 14);
xlabel('Time (seconds)', 'FontSize', 12);
ylabel('Goodput (Mbits/sec)', 'FontSize', 12);
grid on;
legend('Location', 'southeast');
ylim([0, 60]); 
xlim([0, 30]);

hold off;