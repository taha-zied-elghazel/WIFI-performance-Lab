% =========================================================================
% PLOT RETRANSMISSIONS: With Attack vs. Without Attack
% =========================================================================

% 1. Define file names
file1 = '/Users/tahaziedelghazel/Desktop/CYBER SECURITY MASTER/WIRELESS AND DEVICE-TO-DEVICE COMMUNICATION SECURITY/WIFI_REPORT /Without_attack.txt';
file2 = '/Users/tahaziedelghazel/Desktop/CYBER SECURITY MASTER/WIRELESS AND DEVICE-TO-DEVICE COMMUNICATION SECURITY/WIFI_REPORT /With_attack.txt';

% 2. Extract Retransmission data
[time1, retr1] = parseIperfRetr(file1);
[time2, retr2] = parseIperfRetr(file2);

% 3. Initialize the Figure
figure('Color', 'w', 'Position', [100, 100, 900, 500]);
hold on;
grid on;

% 4. Plot the data
% Line 1: Without Attack (Blue)
p1 = stem(time1, retr1, 'LineWidth', 1.2, ...
    'Color', [0 0.447 0.741], 'MarkerFaceColor', [0 0.447 0.741], ...
    'DisplayName', 'Without Attack');

% Line 2: With Attack (Red)
p2 = stem(time2, retr2, 'LineWidth', 1.2, ...
    'Color', [0.850 0.325 0.098], 'MarkerFaceColor', [0.850 0.325 0.098], ...
    'DisplayName', 'With Attack');

% 5. Formatting
title('TCP Retransmissions: Normal vs. Under Attack', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('Time (seconds)', 'FontSize', 12);
ylabel('Number of Retransmitted Packets', 'FontSize', 12);

% Add a legend
legend([p1, p2], 'Location', 'best', 'FontSize', 11);

% Formatting axes
xlim([0, max([max(time1), max(time2)]) + 1]);
% Using a log scale for the Y-axis is often better if the attack retransmissions 
% are significantly higher than the baseline (Optional)
% set(gca, 'YScale', 'log'); 

hold off;

% =========================================================================
% HELPER FUNCTION TO PARSE RETRANSMISSIONS
% =========================================================================
function [timeEnd, retrNum] = parseIperfRetr(filename)
    fileText = fileread(filename);
    
    % Regex to find interval and Retr value
    % Pattern extracts: [End Time] and [Retransmissions]
    pattern = '\[\s*\d+\]\s+\d+\.\d+-(\d+\.\d+)\s+sec.*?[\d\.]+\s+[KMG]?bits/sec\s+(\d+)';
    
    tokens = regexp(fileText, pattern, 'tokens');
    
    numEntries = length(tokens);
    timeEnd = zeros(numEntries, 1);
    retrNum = zeros(numEntries, 1);
    
    for i = 1:numEntries
        timeEnd(i) = str2double(tokens{i}{1});
        retrNum(i) = str2double(tokens{i}{2});
    end
end