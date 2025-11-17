clear all
clc
close all
%load solar_spring % load the example
load 'Norwhich_datasets/spring_train_data.mat'
load systemparam1%only used after the first training when changing the  parameters in EKF
%systemparam1={};%only used for the first training when changing the  parameters in EKF
%% Define the interconnections between different layers (this is only an example used in the paper).
L=length(xx(1,1:5));
seq=[1:1:L,1:1:L];
for tt=1:1:4%tt determines the layer1's nums of single fuzuzy system
    ii=(tt-1)*floor(L/4)+1;%L/4 is a sliding window step size in Layer1
    Layer{1}(tt,:)=seq(ii:1:ii+ceil(L/3)); %L/2 is a sliding window size in Layer1
end
seq2=[1:1:length(Layer{1}(:,1)),1:1:length(Layer{1}(:,1))];
numElems2=3;%numElems2 determines the layer2's nums of single fuzuzy system
for ii=1:1:numElems2
    Layer{2}(ii,:)=seq2(ii:1:ii+length(Layer{1}(:,1))-2);
end
Layer{3}=[1:1:length(Layer{1}(1,:))];
%for i=1:2
    %Layer{i}=sort(Layer{i},2,'descend');
%end
%% Define parameters.
Setting.Layer=Layer; % Layers.
Setting.Systm=systemparam1;%system parameters trained before
Setting.Epoch=20; % Number of training epochs.
%Setting.ForgettingFactor=0.1; % Forgettingfactor.
Dataset.training=xx(1:end-288,1:5);% Training data.16696
%Dataset.training=xx(31:1669,1:4);% Training data.
Dataset.traininglabels=xx(1:end-288,6);% Ground truth.
%Dataset.traininglabels=xx(31:1669,5);% Ground truth.
Dataset.testing=xx(end-288+1:end,1:5); % Testing data.
[Output]=MEEFIS(Dataset,Setting);  % Get the estimated output
systemparam1=Output.systemparam;
save systemparam1 systemparam1
for i=1:length(Output.Ye)
    if Output.Ye(i)<0
        Output.Ye(i)=0;
    end
end
rmse=sqrt(mean((Output.Ye-xx(end-288+1:end,6)).^2))
plot(Output.Ye)
hold on
plot(xx(end-288+1:end,6))
%solar_data_train=xx(1:16696,:);
%solar_data_test=xx(16697:end,:);
