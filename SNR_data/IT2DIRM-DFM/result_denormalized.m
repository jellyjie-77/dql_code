clear;
clc
load mg_data_noise
load IT2DIRM_DFM_predict
y_predict=IT2DIRM_DFM;
p1=data_noise(:,12);
[N1 M1]=size(p1);
%预测数据反归一化
y_test=p1(2001:end);
y_predict=(max(p1)-min(p1))*y_predict+min(p1);
RMSE=sqrt(sum((y_test-y_predict).^2)/1000);
MAE=sum(abs(y_test-y_predict))/1000;
R_square=R_square(y_test,y_predict);
mape=MAPE(y_test,y_predict);