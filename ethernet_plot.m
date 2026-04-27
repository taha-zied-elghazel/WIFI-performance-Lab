% 1. Setup - Read the CSV file
filename = "/Users/tahaziedelghazel/Desktop/CYBER SECURITY MASTER/WIRELESS AND DEVICE-TO-DEVICE COMMUNICATION SECURITY/WIFI_REPORT /DATA/risultati_ethernet_cleaned.csv";
opts = detectImportOptions(filename, 'NumHeaderLines', 1, 'Delimiter', ';');
data = readtable(filename, opts);

% 2. Filter for TCP data
tcpData = data(strcmp(data.proto, 'tcp'), :);

% 3. Extract unique experiments (Dimensions)
uniqueDims = unique(tcpData.direzione);
numExp = length(uniqueDims);
averages = zeros(numExp, 1);

% 4. Initialize the Figure
figure('Color', 'w', 'Position', [100, 100, 900, 600]);
hold on;
grid on;

% --- Black Theoretical Line (950 Mbps) ---
yline(950, '-k', 'LineWidth', 1); 

% --- 950 Label positioned OUTSIDE the plot ---
text(-20, 950, '\bf 950 \rightarrow', 'HorizontalAlignment', 'right', ...
    'FontSize', 9, 'Color', 'k', 'FontName', 'Arial', 'Clipping', 'off');





% 5. Process each experiment group
for i = 1:numExp
    currentDim = uniqueDims(i);
    groupRows = tcpData(tcpData.direzione == currentDim, :);
    mbpsValues = groupRows.mbps;
    
    avgVal = mean(mbpsValues);
    minVal = min(mbpsValues);
    maxVal = max(mbpsValues);
    averages(i) = avgVal;
    
    % Ensure individual plots don't show in legend
    plot(repmat(currentDim, 5, 1), mbpsValues, 'o', ...
        'MarkerEdgeColor', [0 0.447 0.741], ...
        'MarkerSize', 0.0001, 'HandleVisibility', 'off');
    
    % Vertical error-bar style line (Shows range)
    line([currentDim currentDim], [minVal maxVal], 'Color', [0.7 0.7 0.7], 'LineStyle', ':', 'HandleVisibility', 'off');
end

% 6. UPDATED: Capture the handle (hAvg) for the legend
hAvg = plot(uniqueDims, averages, '-o', 'LineWidth', 1.2, 'Color', [0 0.447 0.741], ...
    'MarkerSize', 5, 'MarkerFaceColor', 'none', 'DisplayName', 'Average Goodput');

% 7. Formatting
title('GOODPUT ANALYSIS: TCP over Ethernet Half-duplex', 'FontSize', 10, 'FontWeight', 'bold');
xlabel('Packet Dimension [Bytes]', 'FontSize', 11);
ylabel('Goodput (Mbits/s)', 'FontSize', 11);

% --- UPDATED LEGEND: Show ONLY the Average Goodput ---
legend(hAvg, 'Location', 'southeast');

% Axis Limits
xlim([0, 1600]);
ylim([0, 1100]); 
set(gca, 'YTick', 0:100:1100); 

% Add text labels for the exact average values
for i = 1:numExp
    text(uniqueDims(i), averages(i)+35, sprintf('%.1f Mbps', averages(i)), ...
        'HorizontalAlignment', 'center', 'FontSize', 8, 'FontWeight', 'bold');
end

hold off;