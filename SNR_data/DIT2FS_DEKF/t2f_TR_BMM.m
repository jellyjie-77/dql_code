%  IT2-FLS Toolbox is free software: you can redistribute it and/or modify
%     it under the terms of the GNU General Public License as published by
%     the Free Software Foundation, either version 3 of the License, or
%     (at your option) any later version.
% 
%     IT2-FLS Toolbox is distributed in the hope that it will be useful,
%     but WITHOUT ANY WARRANTY; without even the implied warranty of
%     MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
%     GNU General Public License for more details.
% 
%     You should have received a copy of the GNU General Public License
%     along with IT2-FLS Toolbox.  If not, see <http://www.gnu.org/licenses/>.
function [yLeft,yRight,L,R]=t2f_TR_BMM(F_L,F_U,Y_L,Y_U)
%% BMM Algorithm for Computing Y Left
if nargin==4
    alfa=0.5;
    beta=0.5;
end
yLeft=alfa*(F_L*Y_L)/sum(F_L)+beta*(F_U*Y_U)/sum(F_U);
yRight=yLeft;
L='no';
R='no';