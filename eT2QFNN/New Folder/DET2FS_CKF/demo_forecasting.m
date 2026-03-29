clear all
clc
close all

load solar % load the example

%% Define the interconnections between different layers (this is only an example used in the paper).
L=length(xx(1,1:4));
seq=[1:1:L,1:1:L];
for tt=1:1:4%tt determines the layer1's nums of single fuzuzy system
    ii=(tt-1)*floor(L/4)+1;%L/4 is a sliding window step size in Layer1
    Layer{1}(tt,:)=seq(ii:1:ii+ceil(L/2)-1); %L/2 is a sliding window size in Layer1
end
seq2=[1:1:length(Layer{1}(:,1)),1:1:length(Layer{1}(:,1))];
numElems2=4;%numElems2 determines the layer2's nums of single fuzuzy system
for ii=1:1:numElems2
    Layer{2}(ii,:)=seq2(ii:1:ii+length(Layer{1}(:,1))-2);
end
Layer{3}=[1:1:length(Layer{1}(:,1))];
%% Define parameters.
Setting.Layer=Layer; % Layers.
Setting.Epoch=1; % Number of training epochs.
%Setting.ForgettingFactor=0.1; % Forgettingfactor.
Dataset.training=xx(1:16696,1:4);% Training data.
Dataset.traininglabels=xx(1:16696,5);% Ground truth.

Dataset.testing=xx(16697:end,1:4); % Testing data.
Dataset.testinglabels=xx(16697:end,5);
Setting.lr = 0.01;
Setting.mode=3;% for REGRESSION
Setting.fix_themodel=length(Dataset.training);%nums of training samples

[Output]=MEEFIS(Dataset,Setting);  % Get the estimated output

rmse=sqrt(mean((Output.Ye(16697:end,:)-xx(16697:end,5)).^2))
plot(Output.Ye(16697:end,:))
hold on
plot(xx(16697:end,5))
%solar_data_train=xx(1:16696,:);
%solar_data_test=xx(16697:end,:);
