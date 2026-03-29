clear all
clc
close all

load wind_power_samples % load the example
systemparam1={};

%% Define the interconnections between different layers (this is only an example used in the paper).
L=length(xx(1,1:4));
seq=[1:1:L,1:1:L];
for tt=1:1:3%tt determines the layer1's nums of single fuzuzy system
    ii=(tt-1)*floor(L/4)+1;%L/4 is a sliding window step size in Layer1
    Layer{1}(tt,:)=seq(ii:1:ii+ceil(L/2)-1); %L/2 is a sliding window size in Layer1
end
seq2=[1:1:length(Layer{1}(:,1)),1:1:length(Layer{1}(:,1))];
numElems2=2;%numElems2 determines the layer2's nums of single fuzuzy system
for ii=1:1:numElems2
    Layer{2}(ii,:)=seq2(ii:1:ii+length(Layer{1}(:,1))-2);
end
%Layer{3}=[1:1:length(Layer{1}(:,1))];
Layer{3}=[1:1:length(Layer{1}(1,:))];
%% Define parameters.
Setting.Layer=Layer; % Layers.
%Setting.Systm=systemparam1;%system parameters trained before
Setting.Epoch=1; % Number of training epochs.
%Setting.mm=3; % nums of fuzzy rules
Dataset.training=xx(1:1001,1:4);% Training data.
Dataset.traininglabels=xx(1:1001,5);% Ground truth.
Dataset.testinglabels=xx(1002:end,5);
Setting.lr =0.001;
Setting.mode=3;% for REGRESSION
Dataset.testing=xx(1002:end,1:4); % Testing data.
Setting.fix_themodel=length(Dataset.training);%nums of training samples
[Output]=MEEFIS(Dataset,Setting);  % Get the estimated output

rmse=sqrt(mean((Output.Ye(1002:end,:)-xx(1002:end,5)).^2))
plot(Output.Ye(1002:end,:))
hold on
plot(xx(1002:end,5))
%solar_data_train=xx(1:16696,:);
%solar_data_test=xx(16697:end,:);
y_predict=Output.Ye(1002:end,:);
% save('DET2FS_EKF','y_predict')
% save('network_Output','Output')