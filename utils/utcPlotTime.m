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
function x = utcPlotTime(utcDatenum)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% x-axis values for UTC plots (sys,plotTimeUTC): a datetime in MATLAB, the
% datenum itself where datetime does not exist (Octave). Label the axis
% with utcTimeAxis after plotting.
%
% Input:
%   utcDatenum  - UTC times as datenum
% Output:
%   x           - values to pass to plot as the x-axis
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if exist('datetime', 'class') == 8 || exist('datetime', 'builtin') || exist('datetime', 'file') == 2
    x = datetime(utcDatenum, 'ConvertFrom', 'datenum', 'TimeZone', 'UTC');
else
    x = utcDatenum;
end
end
