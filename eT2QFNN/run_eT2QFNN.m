clear
close all

%% LOAD THE DATA
load solar               %The matrix format is as follows: data = [X,Y]
data=xx;
training_data =16696;   %the number of training data,.
I =4 ;                          %number of input

%% DETERMINE THE HYPERPARAMETER
lr = 0.01;                      %learning rate

%% RUN THE ALGORITHM
mode = 3;                       %1: BINARY classification, 3: REGRESSION
[y,rule,network,time] = eT2QFNN(data,I,lr,mode,training_data);
rmse=sqrt(mean((y(16697:end)-xx(16697:end,5)).^2))
plot(y(16697:end))
hold on
plot(xx(16697:end,5))