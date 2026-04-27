% =========================================================================
% COMBINED GOODPUT ANALYSIS: Half-duplex vs MTU 1280
% =========================================================================

% --- 1. Initialize Figure ---
figure('Color', 'w', 'Position', [100, 100, 950, 650]);
hold on;
grid on;

% Define standard MATLAB colors for differentiation
color1 = [0 0.447 0.741];     % Blue for Half-duplex
color2 = [0.850 0.325 0.098]; % Orange for MTU 1280

% =========================================================================
% DATASET 1: TCP over Ethernet Half-duplex
% =========================================================================
filename1 = '/Users/tahaziedelghazel/Desktop/CYBER SECURITY MASTER/WIRELESS AND DEVICE-TO-DEVICE COMMUNICATION SECURITY/WIFI_REPORT /DATA/risultati_ethernet_cleaned.csv';
opts1 = detectImportOptions(filename1, 'NumHeaderLines', 1, 'Delimiter', ';');
data1 = readtable(filename1, opts1);

% Filter and extract
tcpData1 = data1(strcmpi(data1.proto, 'tcp'), :);
uniqueDims1 = unique(tcpData1.direzione);
numExp1 = length(uniqueDims1);
averages1 = zeros(numExp1, 1);

% Process and Plot Dataset 1 Range Lines
for i = 1:numExp1
    currentDim = uniqueDims1(i);
    mbpsValues = tcpData1.mbps(tcpData1.direzione == currentDim);
    
    averages1(i) = mean(mbpsValues);
    minVal = min(mbpsValues);
    maxVal = max(mbpsValues);
    
    % Vertical dotted line (Range)
    line([currentDim currentDim], [minVal maxVal], 'Color', color1, 'LineStyle', ':', 'HandleVisibility', 'off', 'LineWidth', 1);
end

% Plot Dataset 1 Average Line
hAvg1 = plot(uniqueDims1, averages1, '-o', 'LineWidth', 1, 'Color', color1, ...
    'MarkerSize', 2, 'MarkerFaceColor', color1, 'DisplayName', 'MTU 1500');

% =========================================================================
% DATASET 2: TCP over Ethernet (MTU 1280)
% =========================================================================
filename2 = '/Users/tahaziedelghazel/Desktop/CYBER SECURITY MASTER/WIRELESS AND DEVICE-TO-DEVICE COMMUNICATION SECURITY/WIFI_REPORT /DATA_2/risultati_tc_mtu_ethernet (1).csv';
opts2 = detectImportOptions(filename2, 'Delimiter', ',');
opts2.VariableNamingRule = 'preserve';
opts2.ExtraColumnsRule = 'ignore'; 
data2 = readtable(filename2, opts2);

% Filter and extract (Removes 'MEDIA' rows)
tcpData2 = data2(strcmpi(data2.proto, 'tcp'), :);
uniqueDims2 = unique(tcpData2.direzione);
numExp2 = length(uniqueDims2);
averages2 = zeros(numExp2, 1);

% Process and Plot Dataset 2 Range Lines
for i = 1:numExp2
    currentDim = uniqueDims2(i);
    mbpsValues = tcpData2.mbps(tcpData2.direzione == currentDim);
    
    averages2(i) = mean(mbpsValues);
    minVal = min(mbpsValues);
    maxVal = max(mbpsValues);
    
    % Vertical dotted line (Range)
    line([currentDim currentDim], [minVal maxVal], 'Color', color2, 'LineStyle', ':', 'HandleVisibility', 'off', 'LineWidth', 1);
end

% Plot Dataset 2 Average Line
hAvg2 = plot(uniqueDims2, averages2, '-s', 'LineWidth', 1, 'Color', color2, ...
    'MarkerSize', 2, 'MarkerFaceColor', color2, 'DisplayName', 'MTU 1280');

% =========================================================================
% FORMATTING & ANNOTATIONS
% =========================================================================

% --- Theoretical Lines ---
% 950 Line for Half-duplex (Blue dashed)
yline(950, '--', 'Color', color1, 'LineWidth', 1, 'HandleVisibility', 'off'); 
text(-20, 950, '\bf 950 \rightarrow', 'HorizontalAlignment', 'right', ...
    'FontSize', 7, 'Color', color1, 'FontName', 'Arial', 'Clipping', 'off');

% 940 Line for MTU 1280 (Orange dashed)
yline(940, '--', 'Color', color2, 'LineWidth', 1, 'HandleVisibility', 'off'); 
text(-20, 940, '\bf 940 \rightarrow', 'HorizontalAlignment', 'right', ...
    'FontSize', 7, 'Color', color2, 'FontName', 'Arial', 'Clipping', 'off');

% --- Text Labels for Averages ---
% Labels for Dataset 1 (Shifted UP)
for i = 1:numExp1
    text(uniqueDims1(i), averages1(i) + 40, sprintf('%.1f', averages1(i)), ...
        'Color', color1, 'HorizontalAlignment', 'center', 'FontSize', 8, 'FontWeight', 'bold');
end

% Labels for Dataset 2 (Shifted DOWN)
for i = 1:numExp2
    text(uniqueDims2(i), averages2(i) - 40, sprintf('%.1f', averages2(i)), ...
        'Color', color2, 'HorizontalAlignment', 'center', 'FontSize', 6, 'FontWeight', 'bold');
end

% --- Axes and Legend ---
title('GOODPUT ANALYSIS:  TCP over Ethernet', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Packet Dimension [Bytes]', 'FontSize', 9);
ylabel('Goodput (Mbits/s)', 'FontSize', 9);

% Show legend for both lines
legend([hAvg1, hAvg2], 'Location', 'southeast');

% Axis Limits
xlim([0, 1600]);
ylim([0, 1100]); 
set(gca, 'YTick', 0:100:1100); 

hold off;