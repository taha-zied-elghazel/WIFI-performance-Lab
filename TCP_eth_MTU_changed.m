% 1. Setup - Read the CSV file
filename = '/Users/tahaziedelghazel/Desktop/CYBER SECURITY MASTER/WIRELESS AND DEVICE-TO-DEVICE COMMUNICATION SECURITY/WIFI_REPORT /DATA_2/risultati_tc_mtu_ethernet (1).csv';

% Use comma as delimiter and preserve variable names
opts = detectImportOptions(filename, 'Delimiter', ',');
opts.VariableNamingRule = 'preserve';
opts.ExtraColumnsRule = 'ignore'; 
data = readtable(filename, opts);

% 2. Filter for TCP data (Removes 'MEDIA' and empty rows)
isTcp = strcmpi(data.proto, 'tcp');
tcpData = data(isTcp, :);

% 3. Extract unique experiments (Dimensions)
uniqueDims = unique(tcpData.direzione);
numExp = length(uniqueDims);
averages = zeros(numExp, 1);

% 4. Initialize the Figure
figure('Color', 'w', 'Position', [100, 100, 950, 650]);
hold on;
grid on;

% --- Black Theoretical Line (940 Mbps for MTU 1280) ---
yline(940, '-k', 'LineWidth', 1, 'HandleVisibility', 'off'); 
text(-20, 940, '\bf 940 \rightarrow', 'HorizontalAlignment', 'right', ...
    'FontSize', 9, 'Color', 'k', 'FontName', 'Arial', 'Clipping', 'off');

% 5. Process each experiment group
for i = 1:numExp
    currentDim = uniqueDims(i);
    % Filter Mbps for the specific packet dimension
    mbpsValues = tcpData.mbps(tcpData.direzione == currentDim);
    
    avgVal = mean(mbpsValues);
    minVal = min(mbpsValues);
    maxVal = max(mbpsValues);
    averages(i) = avgVal;
    
    % Vertical dotted line (Shows the range between trials)
    line([currentDim currentDim], [minVal maxVal], 'Color', [0.7 0.7 0.7], 'LineStyle', ':', 'HandleVisibility', 'off');
end

% 6. Average Goodput Line (Solid Blue)
hAvg = plot(uniqueDims, averages, '-o', 'LineWidth', 1.2, 'Color', [0 0.447 0.741], ...
    'MarkerSize', 5, 'MarkerFaceColor', [0 0.447 0.741], 'DisplayName', 'Average Goodput');

% 7. Formatting
title('GOODPUT ANALYSIS: TCP over Ethernet (MTU 1280)', 'FontSize', 13, 'FontWeight', 'bold');
xlabel('Packet Dimension [Bytes]', 'FontSize', 11);
ylabel('Goodput (Mbits/s)', 'FontSize', 11);
legend(hAvg, 'Location', 'southeast');

% Axis Limits and Ticks
xlim([0, 1600]);
ylim([0, 1100]); 
set(gca, 'YTick', 0:100:1100); 

% 8. Add text labels for the exact average values
for i = 1:numExp
    if uniqueDims(i) < 50 % Prevent overlap with Y-axis for the first point
        text(uniqueDims(i) + 40, averages(i), sprintf('%.1f Mbps', averages(i)), ...
            'HorizontalAlignment', 'left', 'FontSize', 8, 'FontWeight', 'bold');
    else
        text(uniqueDims(i), averages(i) + 40, sprintf('%.1f Mbps', averages(i)), ...
            'HorizontalAlignment', 'center', 'FontSize', 8, 'FontWeight', 'bold');
    end
end

hold off;