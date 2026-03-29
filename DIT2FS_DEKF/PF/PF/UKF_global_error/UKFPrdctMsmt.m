function [Pxz, Pvv, rsd] = UKFPrdctMsmt(X_priori,Xai_priori,msmt,msmtf,net,u)
% Computes deltaZ (residue), cross covariance matrix and measurement
% covariance matrix
% Author: Sanat K Biswas
% Australian Centre for Space Engineering Research
% UNSW Sydney
% December 2015: Last revision: 16-09-2017
% email: sanat@iiitd.ac.in

global n Wm0 Wm R alpha beta
%Wc0 =Wm0;
Wc0 = Wm0 + (1 - alpha^2 + beta);
Wc = Wm;
%% Measurement prediction
Chai = nan(length(msmt.Z),2*n+1);
    
for count = 1:2*n+1
    %Chai(:,count) = msmtf(Xai_priori(:,count),net,u);%measurement function
    Chai(:,count) = msmtf(net,u);%measurement function
end
Z = Wm0*Chai(:,1);
for count = 2:2*n+1
    Z = Z + Wm*Chai(:,count);
end

%% Cross covariance
Pzz = Wc0*(Chai(:,1) - Z)*(Chai(:,1) - Z)';
for count = 2:2*n+1
    Pzz = Pzz + Wc*(Chai(:,count) - Z)*(Chai(:,count) - Z)';
end
rsd = msmt.Z - Z;
Pvv = Pzz + R;

Pxz = Wc0*(Xai_priori(:,1) - X_priori)*(Chai(:,1) - Z)';
for count = 2:2*n+1
    Pxz = Pxz + Wc*(Xai_priori(:,count) - X_priori)*(Chai(:,count) - Z)';
end