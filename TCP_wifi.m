% 1. Setup - Read the Wireless TCP CSV file
filename = "/Users/tahaziedelghazel/Desktop/CYBER SECURITY MASTER/WIRELESS AND DEVICE-TO-DEVICE COMMUNICATION SECURITY/WIFI_REPORT /DATA/udp_mix_right_corrected.csv"
opts = detectImportOptions(filename, 'Delimiter', ',');
opts.VariableNamingRule = 'preserve';
opts.ExtraColumnsRule = 'ignore'; 

data = readtable(filename, opts);

% 2. Filter for raw TCP data (removes 'MEDIA' rows)
isTcp = strcmpi(data, 'udp');
tcpData = data(isTcp, :);

% 3. Extract unique experiments (Dimensions)
uniqueDims = unique(tcpData.direzione);
numExp = length(uniqueDims);

% Prepare arrays for the plot
averages = zeros(numExp, 1);
maxVals = zeros(numExp, 1);
minVals = zeros(numExp, 1);

% 4. Calculate statistics for each group
for i = 1:numExp
    currentDim = uniqueDims(i);
    groupRows = tcpData.mbps(tcpData.direzione == currentDim);
    
    averages(i) = mean(groupRows);
    maxVals(i)  = max(groupRows);
    minVals(i)  = min(groupRows);
end

% 5. Initialize the Figure
figure('Color', 'w', 'Position', [100, 100, 950, 650]);
hold on;
grid on;

yline(784, '-k', 'LineWidth', 1); 
text(10,784 , '\bf 784 \rightarrow', 'HorizontalAlignment', 'right', ...
    'FontSize', 9, 'Color', 'k', 'FontName', 'Arial', 'Clipping', 'off');



% --- Plot 1: Average Goodput (Blue Line + Circles) ---
hAvg = plot(uniqueDims, averages, '-o', 'LineWidth', 1, 'Color', [0 0.447 0.741], ...
    'MarkerFaceColor', [0 0.447 0.741], 'MarkerSize', 3, 'DisplayName', 'Average Goodput');

% --- Plot 2: Max Values (Red Upward Triangles) ---
hMax = plot(uniqueDims, maxVals, '^', 'MarkerSize', 4, 'LineWidth', 0.5, ...
    'Color', 'r', 'MarkerFaceColor', 'none', 'DisplayName', 'Max Mbps');

% --- Plot 3: Min Values (Red Downward Triangles) ---
hMin = plot(uniqueDims, minVals, 'v', 'MarkerSize', 4, 'LineWidth', 0.5, ...
    'Color', 'r', 'MarkerFaceColor', 'none', 'DisplayName', 'Min Mbps');

% 6. Formatting
title('GOODPUT : TCP - WIFI-Ethernert - 1280MTU', 'FontSize', 10, 'FontWeight', 'bold');
xlabel('Packet Dimension [Bytes]', 'FontSize', 8);
ylabel('Goodput (Mbits/s)', 'FontSize', 8);
legend([hAvg, hMax, hMin], 'Location', 'southeast');

% --- UPDATED: Axis Limits and Ticks set to 1000 ---
xlim([0, max(uniqueDims) + 100]);
ylim([0, 1000]); 
set(gca, 'YTick', 0:100:1000); 

% 7. Add text labels for averages
for i = 1:numExp
    text(uniqueDims(i), averages(i) - 40, sprintf('%.1f', averages(i)), ...
        'HorizontalAlignment', 'center', 'FontSize', 9, 'FontWeight', 'bold', 'Color', [0 0.447 0.741]);
end

hold off;