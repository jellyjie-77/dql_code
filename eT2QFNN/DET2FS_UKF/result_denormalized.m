clear;
clc
load wind_power
load DET2FS_UKF
p1=gl;
[N1 M1]=size(p1);
%预测数据反归一化
y_test=p1(1006:end);
y_predict=(max(p1)-min(p1))*y_predict+min(p1);
RMSE=sqrt(sum((y_test-y_predict).^2)/300);
MAE=sum(abs(y_test-y_predict))/300;
R_square=R_square(y_test,y_predict);