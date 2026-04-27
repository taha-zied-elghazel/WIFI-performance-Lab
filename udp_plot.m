% 1. Setup - Read the UDP CSV file
filename = '/Users/tahaziedelghazel/Desktop/CYBER SECURITY MASTER/WIRELESS AND DEVICE-TO-DEVICE COMMUNICATION SECURITY/WIFI_REPORT /DATA_2/risultati_UDP_WIRELESS 2_corrected_version2.csv';

% FIX: Skip 2 lines to reach the header on Line 3
opts = detectImportOptions(filename, 'NumHeaderLines', 2, 'Delimiter', ';');
data = readtable(filename, opts);

% 2. Filter for UDP practical data
% This also removes the 'MEDIA' summary rows automatically
udpData = data(strcmp(data.proto, 'udp'), :);

% 3. Extract unique experiments (Dimensions)
uniqueDims = unique(udpData.direzione);
numExp = length(uniqueDims);
averages = zeros(numExp, 1);

% --- Theoretical Data (Recalculated for the 315 Mbps bottleneck) ---
% Using L_theo matching your file: [16, 500, 1000, 1472, 1473]
L_theo = [16, 500, 1000, 1472, 1473];
% Formula: 315 * L / (L + 80). For 1473, a ~5% fragmentation penalty is applied.
G_theo = [52.5, 271.6, 291.7, 298.8, 283.8]; 

% 4. Initialize the Figure
figure('Color', 'w', 'Position', [100, 100, 950, 650]);
hold on;
grid on;

% --- Plot Theoretical Capacity Curve (Dashed Orange) ---
hTheo = plot(L_theo, G_theo, '--s', 'LineWidth', 1.2, 'Color', [0.85 0.33 0.1], ...
    'MarkerSize', 5, 'MarkerFaceColor', 'none', 'DisplayName', 'Theoretical Capacity');

% 5. Process each experiment group for practical data
for i = 1:numExp
    currentDim = uniqueDims(i);
    groupRows = udpData(udpData.direzione == currentDim, :);
    mbpsValues = groupRows.mbps;
    
    avgVal = mean(mbpsValues);
    minVal = min(mbpsValues);
    maxVal = max(mbpsValues);
    averages(i) = avgVal;
    
    % Vertical dotted line connecting the 5 trials
    line([currentDim currentDim], [minVal maxVal], 'Color', [0.7 0.7 0.7], 'LineStyle', ':', 'HandleVisibility', 'off');
end

% 6. Average Practical Line (Solid Blue)
hAvg = plot(uniqueDims, averages, '-o', 'LineWidth', 1.2, 'Color', [0 0.447 0.741], ...
    'MarkerSize', 5, 'MarkerFaceColor', 'none', 'DisplayName', 'Average Goodput (Practical)');

% 7. Formatting
title('GOODPUT ANALYSIS: UDP over WIFI-WIFI (Setup n°2)', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Packet Dimension [Bytes]', 'FontSize', 10);
ylabel('Goodput (Mbits/s)', 'FontSize', 10);

% --- Legend ---
legend([hAvg, hTheo], 'Location', 'southeast');

% Axis Limits and Ticks
xlim([0, 1600]);
ylim([0, 400]); % Adjusted for 315 Mbps capacity
set(gca, 'YTick', 0:50:400); 

% --- Labeling with Overlap Protection ---
for i = 1:numExp
    if uniqueDims(i) < 50
        text(uniqueDims(i) + 40, averages(i), sprintf('%.1f Mbps', averages(i)), ...
            'HorizontalAlignment', 'left', 'FontSize', 8, 'FontWeight', 'bold');
    else
        text(uniqueDims(i), averages(i) + 15, sprintf('%.1f Mbps', averages(i)), ...
            'HorizontalAlignment', 'center', 'FontSize', 8, 'FontWeight', 'bold');
    end
end

hold off;