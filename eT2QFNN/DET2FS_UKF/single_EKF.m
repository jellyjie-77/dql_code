clear;
clc
load solar_correction % load the example
Dataset.training=xx(1:16696,1:4);% Training data.16696
Dataset.traininglabels=xx(1:16696,5);% Ground truth.
Dataset.testing=xx(16697:end,1:4); % Testing data.
Systm{1,1}=[];
Output1{1,1}=[];
Input1{1,1}=[];
Output2{1,1}=[];
Input2{1,1}=[];
Input1{1,1}.datain=Dataset.training;
Input1{1,1}.dataout=Dataset.traininglabels;
Input2{1,1}.datain=Dataset.testing;
[Output1{1,1},Systm{1,1}]=EKF(Input1{1,1},Systm{1,1},'Learning');
[Output2{1,1},Systm{1,1}]=EKF(Input2{1,1},Systm{1,1},'Testing');
for i=1:length(Output2{1}.Ye)
    if Output2{1}.Ye(i)<0
        Output2{1}.Ye(i)=0;
    end
end
rmse=sqrt(mean((Output2{1}.Ye-xx(16697:end,5)).^2))
plot(Output2{1}.Ye)
hold on
plot(xx(16697:end,5))