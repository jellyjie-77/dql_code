x=[-1000:1:1500];
% P_orignal=[441.900 541.9200 677.4000];
% P_train=[206.9729 1.0320*1e3 650.2028];

% P_orignal=[458.4000 541.9200 677.4000];
% P_train=[502.1759 2.1110*1e3 220.4267];

%  P_orignal=[441.900 541.9200 677.4000];
%  P_train=[216.8293 331.7333 356.3980];

%  P_orignal=[458.4000 541.9200 677.4000];
%  P_train=[-227.1104 688.224 657.2171];

%   P_orignal=[441.900 541.9200 677.4000];
%   P_train=[24.5286 41.5323 2.0955*103];
  
%   P_orignal=[458.4000 541.9200 677.4000];
%   P_train=[12.4025 669.4844 2.4577*103];

%    P_orignal=[441.900 541.9200 677.4000];
%    P_train=[-256.3397 676.0020 302.0577];

%    P_orignal=[458.4000 541.9200 677.4000];
%    P_train=[76.9271 628.2757 623.6751];

%     P_orignal=[441.900 541.9200 677.4000];
%     P_train=[739.9184 462.0936 481.5065];

    P_orignal=[458.4000 541.9200 677.4000];
    P_train=[622.2164 472.7389 175.3286];

[u_orignal,l_orignal,xx_orignal]=triangletype2(x,P_orignal);
[u_train,l_train,xx_train]=triangletype2(x,P_train);
plot2d1(u_orignal, l_orignal, x)
hold on
plot2d1(u_train, l_train, x)
u_orignal=u_orignal';
l_orignal=l_orignal';
l_train=l_train';
u_train=u_train';
x=x';