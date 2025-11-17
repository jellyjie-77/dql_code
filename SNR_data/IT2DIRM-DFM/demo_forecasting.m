clear all
clc
close all

load mg_data_noise % load the example
xx=data_noise;
%%%----------------数据归一化,按列的方向
[datan,dataps]=mapminmax(xx',0,1);%训练数据
xx=datan';
[N,~]=size(xx);
ntrain=round(N*2/3); % The first 2/3 are training data, and the 
%load systemparam1%only used after the first training when changing the  parameters in EKF
systemparam1={};%only used for the first training when changing the  parameters in EKF
%% Define the interconnections between different layers (this is only an example used in the paper).
L=length(xx(1,1:11));
seq=[1:1:L,1:1:L];
for tt=1:9%tt determines the layer1's nums of single fuzuzy system
    ii=(tt-1)*floor(L/11)+1;%L/4 is a sliding window step size in Layer1
    Layer{1}(tt,:)=seq(ii:1:ii+ceil(L/4)-1); %L/2 is a sliding window size in Layer1
end
seq2=[1:1:length(Layer{1}(:,1)),1:1:length(Layer{1}(:,1))];
numElems2=7;%numElems2 determines the layer2's nums of single fuzuzy system
for ii=1:1:numElems2
    Layer{2}(ii,:)=seq2(ii:1:ii+length(Layer{1}(:,1))-numElems2);
end

numElems3=5;%numElems3 determines the layer3's nums of single fuzuzy system
for ii=1:1:numElems3
    Layer{3}(ii,:)=seq2(ii:1:ii+length(Layer{2}(:,1))-numElems3);
end
numElems4=3;%numElems4 determines the layer4's nums of single fuzuzy system
for ii=1:1:numElems4
    Layer{4}(ii,:)=seq2(ii:1:ii+length(Layer{3}(:,1))-numElems4);
end
Layer{5}=[1:1:length(Layer{4}(:,1))];
%for i=1:2
    %Layer{i}=sort(Layer{i},2,'descend');
%end
%% Define parameters.
Setting.Layer=Layer; % Layers.
Setting.Systm=systemparam1;%system parameters trained before
Setting.mm=5; % nums of fuzzy rules
Setting.Epoch=1; % Number of training epochs.
%Setting.ForgettingFactor=0.1; % Forgettingfactor.
Dataset.training=xx(1:ntrain,1:11);% Training data.16696
%Dataset.training=xx(31:1669,1:4);% Training data.
Dataset.traininglabels=xx(1:ntrain,12);% Ground truth.
%Dataset.traininglabels=xx(31:1669,5);% Ground truth.
Dataset.testing=xx(ntrain+1:end,1:11); % Testing data.
[Output]=MEEFIS(Dataset,Setting);  % Get the estimated output
systemparam1=Output.systemparam;
save systemparam1 systemparam1
% for i=1:length(Output.Ye)
%     if Output.Ye(i)<0
%         Output.Ye(i)=0;
%     end
% end
rmse=sqrt(mean((Output.Ye-xx(ntrain+1:end,12)).^2))
IT2DIRM_DFM=Output.Ye;
plot(Output.Ye)
hold on
plot(xx(ntrain+1:end,12))
%solar_data_train=xx(1:16696,:);
%solar_data_test=xx(16697:end,:);
save ('IT2DIRM_DFM_predict','IT2DIRM_DFM')
