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
function utcTimeAxis(ax, utcDatenum)
% Labels the x-axis of a plot drawn with utcPlotTime: HH:MM:SS ticks and
% "UTC (yyyy-mm-dd)" as the label (sys,plotTimeUTC). The x-axis limits are
% set to the first and last plotted point: a time axis otherwise starts
% and ends at "round" times (e.g. a whole minute), which leaves empty
% space before the first point.
%
% Inputs:
%   ax          - axes handle
%   utcDatenum  - UTC times of the plotted data (datenum), for the date
if isempty(utcDatenum)
    day = '';
else
    day = [' (', datestr(utcDatenum(1), 'yyyy-mm-dd'), ')'];
end
tightX(ax);
if exist('datetime', 'class') == 8 || exist('datetime', 'builtin') || exist('datetime', 'file') == 2
    try
        xtickformat(ax, 'HH:mm:ss');
    catch
    end
else
    datetick(ax, 'x', 'HH:MM:SS', 'keeplimits');
end
xlabel(ax, ['UTC', day]);
end

function tightX(ax)
% x-limits from the first to the last point of all plotted data in the axes
% (called again after every new line, so later lines are included)
try
    h = findobj(ax, '-property', 'XData');
    lo = {}; hi = {};
    for k = 1:numel(h)
        x = get(h(k), 'XData');
        if isempty(x), continue; end
        if isnumeric(x)
            x = x(isfinite(x));
        else
            x = x(~isnat(x));
        end
        if isempty(x), continue; end
        lo{end+1} = min(x(:)); %#ok<AGROW>
        hi{end+1} = max(x(:)); %#ok<AGROW>
    end
    if isempty(lo), return; end
    a = min([lo{:}]); b = max([hi{:}]);
    if b > a
        xlim(ax, [a b]);
    end
catch
    % leave the automatic limits
end
end
