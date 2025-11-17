clear;
clc
load wind_power
load Output
Output.systemparam{1, 1}.network.miu  ;
Output.systemparam{1, 1}.network.sigma_low  
p1=gl;
[N1 M1]=size(p1);
%预测数据反归一化
y_test=p1(1006:end);
% layer1/1
% miu=(max(p1)-min(p1))*Output.systemparam{1, 1}.network.miu+min(p1);
% sigma_low=(max(p1)-min(p1))*Output.systemparam{1, 1}.network.sigma_low+min(p1);
% sigma_up=(max(p1)-min(p1))*Output.systemparam{1, 1}.network.sigma_up+min(p1);
% c_low=(max(p1)-min(p1))*Output.systemparam{1, 1}.network.c_low+min(p1);
% c_up=(max(p1)-min(p1))*Output.systemparam{1, 1}.network.c_up+min(p1);

miu=(max(p1)-min(p1))*Output.systemparam{1, 2}.network.miu+min(p1);
sigma_low=(max(p1)-min(p1))*Output.systemparam{1, 2}.network.sigma_low+min(p1);
sigma_up=(max(p1)-min(p1))*Output.systemparam{1, 2}.network.sigma_up+min(p1);
c_low=(max(p1)-min(p1))*Output.systemparam{1, 2}.network.c_low+min(p1);
c_up=(max(p1)-min(p1))*Output.systemparam{1, 2}.network.c_up+min(p1);

RMSE=sqrt(sum((y_test-y_predict).^2)/300);
MAE=sum(abs(y_test-y_predict))/300;
R_square=R_square(y_test,y_predict);