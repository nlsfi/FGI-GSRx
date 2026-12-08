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
function [utcStart, epochUtc, info] = getRunUtcTime(navData, obsData, trackData, settings, nEpochs)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% UTC time of the RF file from the navigation solution.
%
% Each navigation epoch is the receiver time (TOW) at a known sample of
% the RF file. With the clock bias of the solution removed, this is GPS
% time (Galileo time is steered to it), so
%   GPS time of sample 0 = TOW - dt - sampleCount / samplingFreq
% and UTC = GPS time - leap seconds (nav,gpsLeapSecond).
% Used by gsrx for the plots with UTC on the x-axis (sys,plotTimeUTC) and
% by utcStartOfRun.
%
% Inputs:
%   navData, obsData - per-epoch cell arrays from doNavigation
%   trackData        - tracking results
%   settings         - receiver settings
%   nEpochs          - number of valid epochs used (median), default 20
%
% Outputs:
%   utcStart  - datenum (UTC) of the first sample of the RF file
%   epochUtc  - datenum (UTC) of every navigation epoch (1 x numel(navData))
%   info      - GPS week, TOW of sample 0, spread of the estimates [s], ...
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if nargin < 5 || isempty(nEpochs), nEpochs = 20; end
if ~iscell(navData) || ~iscell(obsData)
    error('getRunUtcTime: navData and obsData must be the per-epoch cell arrays of doNavigation.');
end
signal = settings.sys.enabledSignals{1};
fs = settings.(signal).samplingFreq;
periodMs = settings.nav.navSolPeriod;
if isfield(settings.nav, 'gpsLeapSecond'), leap = settings.nav.gpsLeapSecond; else, leap = 18; end
samplesPerMs = fs/1000;

% Start sample of the navigation, as in initNavigation: the latest first
% subframe of the channels with ephemeris
o1 = obsData{1}.(signal);
tr = trackData.(signal);
startSampleCount = 0;
for ch = 1:o1.nrObs
    c = o1.channel(ch);
    if isfield(c, 'bEphOk') && c.bEphOk && isfinite(c.firstSubFrame) && c.firstSubFrame >= 1 ...
            && c.firstSubFrame <= numel(tr.channel(ch).absoluteSample)
        startSampleCount = max(startSampleCount, tr.channel(ch).absoluteSample(c.firstSubFrame));
    end
end
if startSampleCount == 0
    error('getRunUtcTime: no channel with ephemeris.');
end

% GPS time of sample 0 from each valid epoch
nNav = numel(navData);
t0 = []; wk = []; kUsed = [];
for k = 1:nNav
    p = navData{k}.Pos;
    o = obsData{k}.(signal);
    if ~(p.bValid == 1 && isfinite(p.dt(1)) && isfield(o, 'receiverTow') && isfinite(o.receiverTow)), continue; end
    w = [o.channel.week];
    w = w(isfinite(w));
    if isempty(w), continue; end
    sampleCount = startSampleCount + samplesPerMs*periodMs*(k-1);
    t0(end+1) = o.receiverTow - p.dt(1) - sampleCount/fs;   %#ok<AGROW> TOW of sample 0 [s]
    wk(end+1) = mode(w);                                    %#ok<AGROW>
    kUsed(end+1) = k;                                       %#ok<AGROW>
    if numel(t0) >= nEpochs, break; end
end
if isempty(t0)
    error('getRunUtcTime: no valid position with a week number.');
end

% Week number -> full GPS week. Galileo broadcasts GST weeks (GPS week - 1024);
% GPS L1 C/A broadcasts the week modulo 1024: take the roll-over closest to
% today (the recording is assumed to be less than ~10 years old).
week = mode(wk);
if strncmp(signal, 'gal', 3)
    week = week + 1024;
end
gpsEpoch = datenum(1980, 1, 6);
if week < 1024 || strncmp(signal, 'gps', 3)
    cand = mod(week, 1024) + 1024*(0:4);
    [~, i] = min(abs(gpsEpoch + 7*cand - now));
    week = cand(i);
end

tow0 = median(t0);
utcStart = gpsEpoch + 7*week + (tow0 - leap)/86400;
epochUtc = utcStart + (startSampleCount + samplesPerMs*periodMs*(0:nNav-1))/fs/86400;

info.gpsWeek = week;
info.gpsTowAtSample0 = tow0;
info.spreadS = max(t0) - min(t0);
info.nEpochsUsed = numel(t0);
info.leapSeconds = leap;
info.utcFirstProcessedSample = utcStart + settings.sys.msToSkip/1000/86400;
info.utcFirstFix = epochUtc(kUsed(1));
end
