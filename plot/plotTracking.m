%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Copyright 2015-2026 Finnish Geospatial Research Institute FGI, National
%% Land Survey of Finland. This file is part of FGI-GSRx software-defined
%% receiver. FGI-GSRx is a free software: you can redistribute it and/or
%% modify it under the terms of the GNU General Public License as published
%% by the Free Software Foundation, either version 3 of the License, or any
%% later version. FGI-GSRx software receiver is distributed in the hope
%% that it will be useful, but WITHOUT ANY WARRANTY, without even the
%% implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. 
%% See the GNU General Public License for more details. You should have
%% received a copy of the GNU General Public License along with FGI-GSRx
%% software-defined receiver. If not, please visit the following website 
%% for further information: https://www.gnu.org/licenses/
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function plotTracking(tR, allSettings, utcStart)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% This function plots the tracking results.
%
% Inputs:
%   tR              - Results from signal tracking for one signals
%   allSettings     - Receiver settings
%   utcStart        - optional: UTC (datenum) of the first sample of the RF
%                     file (sys,plotTimeUTC); the x-axis is then in UTC
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if nargin < 3
    utcStart = [];
end

% Check if user has enabled functionality
if(allSettings.sys.plotTracking == false)
    return;
end

displayPattern=['b-d'; 'r-o'; 'g-x' ; 'm-s' ; 'y-+'; 'k->'; 'c-<'; 'b--';'g--';'r--';'m--'; 'c--';'y--';'k--';];

% Loop over all signals
for signalNr = 1:allSettings.sys.nrOfSignals
    
    % Extract signal acronym
    signal = allSettings.sys.enabledSignals{signalNr};

    % Loop over all channels
    for channelNr=1:tR.(signal).nrObs
        tC = tR.(signal).channel(channelNr);
        sampleSpacing = tR.(signal).PDIcarr*1000;
        timeAxisInMs = sampleSpacing:sampleSpacing:length(tC.I_P); % create the time vector for the x-axis        
        tX = trackPlotTime(timeAxisInMs, tC, utcStart, allSettings, signal); % seconds, or UTC (sys,plotTimeUTC)
        % The number 200 is added just for more convenient handling of the open
        % figure windows, when many figures are closed and reopened.
        % Figures drawn or opened by the user, will not be "overwritten" by
        % this function.

        figure(channelNr +signalNr*100);
        clf(channelNr +signalNr*100);
        set(channelNr +signalNr*100, 'Name', ['Channel ', num2str(channelNr), ...
                                     ' (PRN ', num2str(tC.SvId.satId), ' ', signal, ...
                                     ') results']);

%% Draw axes ==============================================================
        % Row 1
        handles(1, 1) = subplot(3, 3, 1);
        handles(1, 2) = subplot(3, 3, [2 3]);
        % Row 2
        handles(2, 1) = subplot(3, 3, 4);
        handles(2, 2) = subplot(3, 3, [5 6]);
        % Row 3
        handles(3, 1) = subplot(3, 3, 7);
        handles(3, 2) = subplot(3, 3, 8);
        handles(3, 3) = subplot(3, 3, 9);

%% Plot all figures =======================================================
        %----- Discrete-Time Scatter Plot ---------------------------------
        plot(handles(1, 1), tC.I_P(timeAxisInMs),...
                            tC.Q_P(timeAxisInMs), ...
                            '.');

        grid  (handles(1, 1));
        axis  (handles(1, 1), 'equal');
        title (handles(1, 1), 'Discrete-Time Scatter Plot');
        xlabel(handles(1, 1), 'I prompt');
        ylabel(handles(1, 1), 'Q prompt');

        %----- Nav bits ---------------------------------------------------
        plot  (handles(1, 2), tX, ...
                              tC.I_P(timeAxisInMs), ...
                              tX, ...
                              tC.Q_P(timeAxisInMs));

        grid  (handles(1, 2));
        title (handles(1, 2), 'In-phase (I_P) and Quad-phase (Q_P) component of the received signal');
        timeLabel(handles(1, 2), utcStart);
        axis  (handles(1, 2), 'tight');
        hLegend = legend(handles(1, 2), '${I_P}$','${Q_P}$');
        %set interpreter from tex to latex. This will draw \sqrt correctly
        set(hLegend, 'Interpreter', 'Latex');            
        %----- PLL discriminator unfiltered--------------------------------
        plot  (handles(2, 1), tX, ...
                              tC.doppler(timeAxisInMs), 'r');      

        grid  (handles(2, 1));
        axis  (handles(2, 1), 'tight');
        timeLabel(handles(2, 1), utcStart);
        ylabel(handles(2, 1), 'Doppler');
        title (handles(2, 1), 'Estimated Doppler');

        %----- Correlation ------------------------------------------------
        plot(handles(2, 2), tX, ...
                            sqrt(tC.I_P(timeAxisInMs).^2 + ...
                                  tC.Q_P(timeAxisInMs).^2)', '-*');

        grid  (handles(2, 2));
        title (handles(2, 2), 'Correlation results');
        timeLabel(handles(2, 2), utcStart);
        axis  (handles(2, 2), 'tight');
        
        hLegend = legend(handles(2, 2),'$\sqrt{I_{P}^2 + Q_{P}^2}$');
                          
        %set interpreter from tex to latex. This will draw \sqrt correctly
        set(hLegend, 'Interpreter', 'Latex');

        %----- PLL Lock Indicator----------------------------------
        plot  (handles(3, 1), tX, ...
                              tC.pllLockIndicator(timeAxisInMs), 'b');      

        grid  (handles(3, 1));
        axis  (handles(3, 1), 'tight');
        timeLabel(handles(3, 1), utcStart);
        ylabel(handles(3, 1), 'Amplitude');
        title (handles(3, 1), 'PLL Lock Indicator');

        %----- DLL discriminator unfiltered--------------------------------
        plot  (handles(3, 2), tX, ...
                              tC.dllDiscr(timeAxisInMs), 'r');      

        grid  (handles(3, 2));
        axis  (handles(3, 2), 'tight');
        timeLabel(handles(3, 2), utcStart);
        ylabel(handles(3, 2), 'Amplitude');
        title (handles(3, 2), 'Raw DLL discriminator');

        %----- DLL discriminator filtered----------------------------------
        plot  (handles(3, 3), tX, ...
                              tC.fllLockIndicator(timeAxisInMs), 'b');      
        grid  (handles(3, 3));
        axis  (handles(3, 3), 'tight');
        timeLabel(handles(3, 3), utcStart);
        ylabel(handles(3, 3), 'Amplitude');
        title (handles(3, 3), 'FLL Lock Indicator');
    end % for channelNr 
    
    figure; hold on; grid on;        
    visiblePRN = zeros(1, tR.(signal).nrObs);
    for channelNr = 1:tR.(signal).nrObs
        tC = tR.(signal).channel(channelNr);
        sampleSpacing = tR.(signal).PDIcarr*1000;
        timeAxisInMs = sampleSpacing:sampleSpacing:length(tC.I_P); % create the time vector for the x-axis
        tX = trackPlotTime(timeAxisInMs, tC, utcStart, allSettings, signal); % seconds, or UTC (sys,plotTimeUTC)
        plot(tX, round(tC.meanCN0fromSNR(timeAxisInMs)), displayPattern(channelNr, :));  
        visiblePRN(channelNr) = double(tC.SvId.satId);         
        title(['Carrier-to-Noise Density Ratio (C/N_0) for the tracked ', signal, ' satellites']);
        timeLabel(gca, utcStart);
        ylabel('C/N_0 (dB-Hz)');                
    end       
    legend(num2str(visiblePRN'));   

    figure; hold on; grid on;        
    visiblePRN = zeros(1, tR.(signal).nrObs);
    for channelNr = 1:tR.(signal).nrObs
        tC = tR.(signal).channel(channelNr);
        sampleSpacing = tR.(signal).PDIcarr*1000;
        timeAxisInMs = sampleSpacing:sampleSpacing:length(tC.I_P); % create the time vector for the x-axis
        tX = trackPlotTime(timeAxisInMs, tC, utcStart, allSettings, signal); % seconds, or UTC (sys,plotTimeUTC)
        plot(tX, round(tC.SNR(timeAxisInMs)), displayPattern(channelNr, :)); 
        visiblePRN(channelNr) = double(tC.SvId.satId);          
        title(['Signal-to-Noise Ratio (SNR) for the tracked ', signal, ' satellites']);
        timeLabel(gca, utcStart);
        ylabel('SNR (dB)');                
    end       
    legend(num2str(visiblePRN'));   

end %for signalNr

end

function x = trackPlotTime(ms, tC, utcStart, allSettings, signal)
% x-axis values for the tracking plots: seconds, or UTC from the sample
% position of each epoch in the RF file (absoluteSample)
if isempty(utcStart)
    x = ms/1000;
    return;
end
fs = allSettings.(signal).samplingFreq;
s = zeros(size(ms));
ok = ms <= numel(tC.absoluteSample);
s(ok) = double(tC.absoluteSample(ms(ok)));
bad = s <= 0;
s(bad) = (allSettings.sys.msToSkip + ms(bad))*fs/1000;
x = utcPlotTime(utcStart + s/fs/86400);
end

function timeLabel(ax, utcStart)
% x-axis label: 'Time (s)' or UTC (sys,plotTimeUTC)
if isempty(utcStart)
    xlabel(ax, 'Time (s)');
else
    utcTimeAxis(ax, utcStart);
end
end
