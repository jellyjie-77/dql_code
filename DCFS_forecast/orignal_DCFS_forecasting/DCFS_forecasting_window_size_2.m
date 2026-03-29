clear all;
clc;
load solar_correction; % xx is N¡Á12 matrix containing all the data, the first
% 11 columns are inputs and the last column is output.
[N,~]=size(xx);
M=956;
ntrain=N-M; % The first 2/3 are training data, and the 
% remaining 1/3 are testing data. 
mm=90; % mm is the q in Fig. 2: the number of fuzzy sets covering
% the input variables.
for i=1:ntrain
for j=1:2 % window size=3 with one-variable-at-a-time moving.
x11(i,j)=xx(i,j);
x13(i,j)=xx(i,j+1);
x12(i,j)=xx(i,j+2);


end; % x11,¡­,x19 are inputs to the 9 fuzzy systems in Level 1.
y(i,1)=xx(i,5); % y is the desired output.
end;

% The following 9 lines train the 9 fuzzy systems in Level 1, where
% wmdeepzb trains the fuzzy system to get zb (the in FS (7))
% and rg (the endpoints in (11)).
[zb11 rg11]=wmdeepzb(mm,x11,y);
[zb12 rg12]=wmdeepzb(mm,x12,y);
[zb13 rg13]=wmdeepzb(mm,x13,y);


%'Level 1 training done 

% The following computes x21,¡­,x27 which are inputs to the 7 fuzzy
% systems in Level 2, where wmdeepyy computes the output of the
% fuzzy system with parameters zb and rg.
x21(1:ntrain,1)=wmdeepyy(mm,zb11,rg11,x11);
x21(1:ntrain,2)=wmdeepyy(mm,zb12,rg12,x12);

x22(1:ntrain,1)=wmdeepyy(mm,zb12,rg12,x12);
x22(1:ntrain,2)=wmdeepyy(mm,zb13,rg13,x13);


% Train the fuzzy system in Level 5.
[zb21 rg21]=wmdeepzb(mm,x21,y);
[zb22 rg22]=wmdeepzb(mm,x22,y);

%'Level 5 training done '
x31(1:ntrain,1)=wmdeepyy(mm,zb21,rg21,x21);
x31(1:ntrain,2)=wmdeepyy(mm,zb22,rg22,x22);


%'Training done'
[zb31 rg31]=wmdeepzb(mm,x31,y);

%'Computing the training and testing errors¡¯

% The meanings of the variables are the same as in training.
for i=1:N
 for j=1:2
 x11(i,j)=xx(i,j);
 x13(i,j)=xx(i,j+1);
 x12(i,j)=xx(i,j+2);
 end;
 y(i,1)=xx(i,5);
end;

x21(1:N,1)=wmdeepyy(mm,zb11,rg11,x11);
x21(1:N,2)=wmdeepyy(mm,zb12,rg12,x12);

x22(1:N,1)=wmdeepyy(mm,zb12,rg12,x12);
x22(1:N,2)=wmdeepyy(mm,zb13,rg13,x13);
%'Level 1 computing done'
x31(1:N,1)=wmdeepyy(mm,zb21,rg21,x21);
x31(1:N,2)=wmdeepyy(mm,zb22,rg22,x22);

%'Level 2 computing done'
yy=wmdeepyy(mm,zb31,rg31,x31); % yy is output of DCFS.
%'Level 5 computing done'

% The following computes and plots the training and testing errors.
for i=1:N
e(i)=y(i)-yy(i);
end;
err_train_rmse=0;
err_train_mae=0;
for i=1:ntrain
err_train_rmse=err_train_rmse+e(i)^2;
err_train_mae=err_train_mae+abs(e(i));
end;
err_train_rmse=sqrt(err_train_rmse/ntrain);
err_test_rmse=0;
err_test_mae=0;
for i=ntrain+1:N
err_test_rmse=err_test_rmse+e(i)^2;
err_test_mae=err_test_mae+abs(e(i));
end;
err_test_rmse=sqrt(err_test_rmse/(N-ntrain))
mse_test_mae=err_test_mae/(N-ntrain)
figure(1)
plot(e); % Plot the DCFS error curve in Fig. 12.
title(['DCFS: Training error = ' num2str(err_train_rmse) ', Testing error = ' num2str(err_test_rmse)]);
% End of main program.
figure(2)
plot(y(N-M+1:end),'r','linewidth',1);
hold on
plot(yy(N-M+1:end),'b','linewidth',1)
y_predict_30min_ahead_DCFS=yy(N-M+1:end);

