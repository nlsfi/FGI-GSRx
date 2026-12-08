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
function ZWD = calcTropoSaastamoinenZWD(const, pos)
% This function calculates the tropospheric Zenith Wet Delay (Saastamoinen)
% using standard-atmosphere values for temperature and water vapour
% pressure (no meteorological data needed).
%
% Inputs:
%   const   - Constants
%   pos     - Position vector, i.e. X,Y,Z [m]
%
% Outputs:
%   ZWD     - Tropospheric wet zenith delay [m]
%
% Ref: Saastamoinen (1973), as formulated in Hofmann-Wellenhof et al.,
%      GPS Theory and Practice, eq. 6.37:
%      ZWD = 0.002277 * (1255/T + 0.05) * e,  T [K], e [hPa]

% Convert to lat, lon, alt
[~,~,dAlt] = wgsxyz2lla(const, pos(1:3)');

H = dAlt/1000;              % Height in km

% Standard atmosphere
T = 288.15 - 6.5*H;         % Temperature [K], lapse rate 6.5 K/km
e = 11.0*exp(-0.5*H);       % Water vapour partial pressure [hPa], 11 hPa at sea level, 2 km scale height

% Saastamoinen zenith wet delay
ZWD = 0.0022768*(1255/T + 0.05)*e;
