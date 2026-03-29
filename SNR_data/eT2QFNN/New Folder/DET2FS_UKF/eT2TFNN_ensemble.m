% LicenseCC BY-NC-SA 4.0
% 
% Copyright (c) 2018 Andri Ashfahani Mahardhika Pratama

% eT2QFNN DESCRIPTION
% 
% This is the code of evolving fuzzy neural network, namely evolving Type-2
% Quantum Fuzzy Neural Network (eT2QFNN), which features an interval type-2 
% quantum fuzzy set with uncertain jump positions. The quantum fuzzy set 
% possesses a graded membership degree which enables better identification
% of overlaps between classes. The eT2QFNN works fully in the online mode 
% where all parameters including the number of rules are automatically 
% adjusted and generated on the fly. The parameter adjustment scenario
% relies on decoupled extended Kalman filter method.

% CITATION REQUEST
% 
% Please if you use the code for any purpose,  include the provided references and acknowledge the corresponding author.
% @article{DBLP:journals/corr/abs-1805-07715,
%   author    = {Andri Ashfahani and
%                Mahardhika Pratama and
%                Edwin Lughofer and
%                Qing Cai and
%                Huang Sheng},
%   title     = {An Online {RFID} Localization in the Manufacturing Shopfloor},
%   journal   = {CoRR},
%   volume    = {abs/1805.07715},
%   year      = {2018},
%   url       = {http://arxiv.org/abs/1805.07715},
%   archivePrefix = {arXiv},
%   eprint    = {1805.07715},
%   timestamp = {Mon, 13 Aug 2018 16:47:53 +0200},
%   biburl    = {https://dblp.org/rec/bib/journals/corr/abs-1805-07715},
%   bibsource = {dblp computer science bibliography, https://dblp.org}
% }

function [y,system] = eT2TFNN_ensemble(data,I,lr,mode,fix_themodel)
%mode:1-single class\2-multi class\3-regressiom 
%state:'learning'、'Testing'
%data: training+testing data
%I: nums of input variables
tic
disp('eT2TFNN: running ...');
Epoch=1;
for epoch=1:Epoch
if epoch==1
[N,mn] = size(data);                            %number of input
M = mn-I;                                       %number of output
K = 1;                                          %number of rule
nrule = zeros(N,1);
nrule(1,1) = K;
x=data(:,1:I);
z=data(:,(I+1):mn);
%ns=round(0.5*I);                                %number of quantum interval, it is user-defined parameter
%ns=2*I;
%if ns == 1
%    ns = 2;
%end
%kk=randperm(fix_themodel,30);%Random permutation(1:inclusive)
%gmixture = fitgmdist(data(kk,1:I),2,'CovarianceType','diagonal','RegularizationValue',1e-10);    %this is matlab function of gaussian mixture model,returns a Gaussian mixture distribution model (GMModel)
%gmixture = fitgmdist(data(:,1:I),2,'CovarianceType','diagonal','Start','plus','RegularizationValue',1e-20);    %this is matlab function of gaussian mixture model,returns a Gaussian mixture distribution model (GMModel)
%% Matrix initialization
%yi = zeros(1,ns);
%yu = zeros(1,ns);
Ql = zeros(I,K);
Qu = zeros(I,K);
Ru = zeros(1,K);
Rl = zeros(1,K);
wr = zeros(1,N);
%phi_low = zeros(M,K);
%phi_up = zeros(M,K);
y  = zeros(N,M);
out = y;
e  = zeros(N,M);
%dRlm   = zeros(1,ns);
%dRum   = zeros(1,ns);
%dRldtl = zeros(I,ns);
%dRudtu = zeros(I,ns);
dRldm  = zeros(1,I);
dRudm  = zeros(1,I);
dydw_low = zeros(I+1,M);
dydw_up  = zeros(I+1,M);
dydql  = zeros(1,M);
dydqr  = zeros(1,M);
dyldRl = zeros(1,M);
dyldRu = zeros(1,M);
dyrdRl = zeros(1,M);
dyrdRu = zeros(1,M);
dymdm  = zeros(I,1);
%dymdtl = zeros(I,ns);
%dymdtu = zeros(I,ns);

%% initial DEKF parameter
Z = 2*M+M+I*(2+1);
P(:,:,K) =eye(Z);                      %initial covariance matrix for each rule
Qk =0.0001*eye(Z);                        %Process noise
R = lr*eye(M);                       %learning rate

% %% GMM Parameter Estimation
% gmm.k = gmixture.NumComponents;
% gmm.weight = gmixture.ComponentProportion;
% gmm.miu = gmixture.mu';
% for model = 1:gmm.k
%     gmm.var(:,:,model) = diag(gmixture.Sigma(:,:,model));
% end
% 
% %% Network parameter
% [~,gmm.index] = max(gmm.weight,[],2);
% center = zeros(I,1);
% var = zeros(I);
% for model = 1:gmm.k
%     center = center + gmm.weight(model)*gmm.miu(:,model);
%     var = var + gmm.weight(model)*gmm.var(:,:,model);
% end
if mode == 1
    b = 10;                                                      %slope coefficient
elseif mode == 2
    b = 5;
elseif mode == 3
    b = 1;
end
% sigma_up(:,:,K) = var;
% sigma_low(:,:,K) = 0.7*sigma_up(:,:,K); %0.49
% D_up  = diag(sqrt(sigma_up));
% D_low = 0.7*D_up;
% nr = 1:ns;
% theta_up  = zeros(I,ns,K);
% theta_low = zeros(I,ns,K);
% for i = 1:I
%     theta_up (i,:,K) = nr*D_up (i,K)/((ns+1)/2);        %initial quantum interval lower K x ns matrix
%     theta_low(i,:,K) = nr*D_low(i,K)/((ns+1)/2);
% end
%c_up  = 0.6*ones(M,1,K);                                        %initial omega up value K x I+1 x M vector
%c_low = 0.4*ones(M,1,K);                                        %initial omega low value K x I+1 x M vector
%nc_up(K) = norm(c_up (:,:,K));
%nc_low(K)= norm(c_low(:,:,K));
% qleft  = 0.4*ones(1,M)';                                              %initial design factor ql 1 x K vector
% qright = 0.7*ones(1,M)';                                              %initial design factor qr 1 x K vector
q0= 0.5*ones(1,M)';
phi_th=0.3;%生成新规则的阈值，越小，生成的规则越少
puse_th=0.9;%生成新模糊集的阈值，越小，生成的模糊集越少
index = 1;
else
%可设置上一个epoch训练后的参数，此处无需，因此省略
end
if epoch==1
%% feedforward data iteration
for k = 1:N
    %% create rule 
    if k==1
    m(:,:,K) = x(k,:)';
    %sigma_up(:,:,K) =0.6*x(k,:)';
    sigma_up(:,:,K) =1*ones(1,I)';
    %sigma_low(:,:,K)=0.4*x(k,:)';
    sigma_low(:,:,K)=0.8*ones(1,I)';
    c_low(:,:,K)=0.1;
    c_up(:,:,K)=0.9;
    nc_up(K) = norm(c_up (:,:,K));
    nc_low(K)= norm(c_low(:,:,K));
    grow = 1;
%     for j = 1:K
%         for i=1:I
% %             for r = 1 : ns
%                 if m(i,j)-sigma_low(i,j)<= x(k,i) <= m(i,j)+sigma_low(i,j)
% %                     yi(r) = 1/(1+exp(-b*(x(k,i)-m(i,j)+abs(theta_low(i,r,j)))));
% %                     yu(r) = 1/(1+exp(-b*(x(k,i)-m(i,j)+abs(theta_up (i,r,j)))));
%                    Ql(i,j) = (sigma_low(i,j)-abs(x(k,i)-m(i,j)))/(sigma_low(i,j)+0.000001);
%                 else
%                    Ql(i,j)=0;
%                 end
%                 if m(i,j)-sigma_up(i,j)<= x(k,i) <= m(i,j)+sigma_up(i,j)
%                    Qu(i,j) =(sigma_up(i,j)-abs(x(k,i)-m(i,j)))/(sigma_up(i,j)+0.000001);
%                 else
%                     Qu(i,j)=0;
%                 end
% 
%         end
%         Ru(j) = prod(Qu(:,j));
%         Rl(j) = prod(Ql(:,j));
%         W(j)=Ru(j)+Rl(j)/2;
%     end
    fprintf('The new rule no 1 is FORMED around sample 1\n')
    else
            %% second layer: QMF layer
    for j = 1:K
        for i=1:I
%             for r = 1 : ns
                if x(k,i)>=(m(i,:,j)-sigma_low(i,:,j))&& x(k,i)<= (m(i,:,j)+sigma_low(i,:,j))
%                     yi(r) = 1/(1+exp(-b*(x(k,i)-m(i,j)+abs(theta_low(i,r,j)))));
%                     yu(r) = 1/(1+exp(-b*(x(k,i)-m(i,j)+abs(theta_up (i,r,j)))));
                   Ql(i,j) = (sigma_low(i,:,j)-abs(x(k,i)-m(i,:,j)))/(sigma_low(i,:,j)+0.000001);
                else
                   Ql(i,j)=0;
                end
                if x(k,i)>=(m(i,:,j)-sigma_up(i,:,j))&& x(k,i) <= (m(i,:,j)+sigma_up(i,:,j))
                   Qu(i,j) =(sigma_up(i,:,j)-abs(x(k,i)-m(i,:,j)))/(sigma_up(i,:,j)+0.000001);
                else
                   Qu(i,j)=0;
                end
%                 if x(k,i)>=m(i,:,j)
% %                     yi(r) = 1/(1+exp(-b*(x(k,i)-m(i,j)+abs(theta_low(i,r,j)))));
% %                     yu(r) = 1/(1+exp(-b*(x(k,i)-m(i,j)+abs(theta_up (i,r,j)))));
%                    Ql(i,j) = (sigma_low(i,:,j)-(x(k,i)-m(i,:,j)))/(sigma_low(i,:,j)+0.000001);
%                    Qu(i,j) =(sigma_up(i,:,j)-(x(k,i)-m(i,:,j)))/(sigma_up(i,:,j)+0.000001);
%                 else
%                    Ql(i,j) = (sigma_low(i,:,j)-(m(i,:,j)-x(k,i)))/(sigma_low(i,:,j)+0.000001);
%                    Qu(i,j) =(sigma_up(i,:,j)-(m(i,:,j)-x(k,i)))/(sigma_up(i,:,j)+0.000001);
%                 end
                

%                     if isnan(exp(-b*(x(k,i)-m(i,j)-abs(theta_low(i,r,j))))) || isinf(exp(-b*(x(k,i)-m(i,j)-abs(theta_low(i,r,j)))))
%                         yi(j)=1;
%                     else
%                         yi(r) = exp(-b*(x(k,i)-m(i,j)-abs(theta_low(i,r,j))))/(1+exp(-b*(x(k,i)-m(i,j)-abs(theta_low(i,r,j)))));
%                     end
%                     if isnan(exp(-b*(x(k,i)-m(i,j)-abs(theta_up (i,r,j))))) || isinf(exp(-b*(x(k,i)-m(i,j)-abs(theta_low(i,r,j)))))
%                         yu(j)=1;
%                     else
%                         yu(r) = exp(-b*(x(k,i)-m(i,j)-abs(theta_up (i,r,j))))/(1+exp(-b*(x(k,i)-m(i,j)-abs(theta_up (i,r,j)))));
%                     end
              
            end
%             Ql(i,j) = (1/ns)*sum(yi);
%             Qu(i,j) = (1/ns)*sum(yu);
             Ru(j) = prod(Qu(:,j));
             Rl(j) = prod(Ql(:,j));
             W(j)=Ru(j)+Rl(j)/2;
    end
     %% determine the winning rule
    if k <= fix_themodel && grow == 0
        Ra = 0.5*(Ru+Rl);
        [~,index] = max(Ra(1:K),[],2);
        wr(k) = index;
        c_low_winner = c_low(:,:,index);
        c_winner  = c_up (:,:,index);
        theta = [reshape(c_low_winner,[1 1]);reshape(c_winner,[1 1]);m(:,index);reshape(sigma_low(:,:,index),[I 1]);reshape(sigma_up(:,:,index),[I 1]);q0];        %% parameter to be updated
    end
     for o  = 1:M
%         yl = ((((1-qleft (o))*Rl*phi_low(o,:)')) + (qleft (o)*Ru*phi_low(o,:)'))/sumrurl;
%         yr = ((((1-qright(o))*Rl*phi_up (o,:)')) + (qright(o)*Ru*phi_up (o,:)'))/sumrurl;
         y(k,o)= q0(o)*Rl*c_low(o,:)'/(sum(Rl)+0.000001) + (1-q0(o))*Ru*c_up(o,:)'/(sum(Ru)+0.000001);%% REGRESSION OUTPUT
%        y(k,o)= yl + yr;                           %% REGRESSION OUTPUT
        
        %% Classification Output
        if mode == 1                %% Binary Classification
            if y(k,o) > 0.5
                out(k,o) = 1;
            else
                out(k,o) = 0;
            end
        elseif mode == 2            %% Multiclass Classification
            [~,ww] = max(y(k,:));
            out(k,:) = 0;
            out(k,ww) = 1;
        end
    end
    
    %% calculate error
    e(k,:) = z(k,:) - y(k,:);
    
    %% DEKF
    if k <= fix_themodel && grow ==0 %adjust parameters only using training data for no newly fomred rule
%         for i=1:I
%             Qlw = Ql(:,index);
%             Qlw(i) = [];
%             Quw = Qu(:,index);
%             Quw(i) = [];
%             if x(k,i) < m(i,index)
% %                     drlm=-1/(sigma_low(i,:,index)+0.000001);
% %                     drlsigma=(1/(sigma_low(i,:,index)+0.000001))^2*(m(i,index)-x(k,i));
% %                     drum=-1/sigma_up(i,:,index);
% %                     drusigma=(1/(sigma_up(i,:,index)+0.000001))^2*(m(i,index)-x(k,i));
%                     
%                 if x(k,i)>=(m(i,index)-sigma_low(i,:,index))
%                     drlm=-1/(sigma_low(i,:,index)+0.000001);
%                     drlsigma=(1/(sigma_low(i,:,index)+0.000001))^2*(m(i,index)-x(k,i));
%                 else
%                     drlm=0;
%                     drlsigma=0;
%                 end
%                 if x(k,i)>=(m(i,index)-sigma_up(i,:,index))
%                     drum=-1/(sigma_up(i,:,index)+0.000001);
%                    drusigma=(1/(sigma_up(i,:,index)+0.000001))^2*(m(i,index)-x(k,i));
%                 else
%                     drum=0;
%                     drusigma=0;
%                 end
%             else
% %                     drlm=1/sigma_low(i,:,index);
% %                     drlsigma=(1/(sigma_low(i,:,index)+0.000001))^2*(x(k,i)-m(i,index));
% %                     drum=1/sigma_up(i,:,index);
% %                     drusigma=(1/(sigma_up(i,:,index)+0.000001))^2*(x(k,i)-m(i,index));
% 
% %             end
%                 if x(k,i)<(m(i,index)+sigma_low(i,:,index))
%                     drlm=1/sigma_low(i,:,index);
%                     drlsigma=(1/(sigma_low(i,:,index)+0.000001))^2*(x(k,i)-m(i,index));
%                 else
%                     drlm=0;
%                     drlsigma=0;
%                 end
%                 if x(k,i)<(m(i,index)+sigma_up(i,:,index))
%                     drum=1/sigma_up(i,:,index);
%                     drusigma=(1/(sigma_up(i,:,index)+0.000001))^2*(x(k,i)-m(i,index));
%                 else
%                     drum=0;
%                     drusigma=0;
%                 end
%             end 
% %             for r = 1 : ns
% %                 drlm = (b*exp(-b*(x(k,i)-m(i,index)+abs(theta_low(i,r,index)))))/(1+exp(-b*(x(k,i)-m(i,index)+abs(theta_low(i,r,index)))))^2;
% %                 drum = (b*exp(-b*(x(k,i)-m(i,index)+abs(theta_up (i,r,index)))))/(1+exp(-b*(x(k,i)-m(i,index)+abs(theta_up (i,r,index)))))^2;
% %                 if x(k,i) <= m(i,index)
% %                     if isnan(exp(-b*(x(k,i)-m(i,index)+abs(theta_low(i,r,index))))) || isinf(exp(-b*(x(k,i)-m(i,index)+abs(theta_low(i,r,index)))))
% %                         dRlm(r) = 0;
% %                     else
% %                         dRlm(r) = -drlm;
% %                     end
% %                     if isnan(exp(-b*(x(k,i)-m(i,index)+abs(theta_up (i,r,index))))) || isinf(exp(-b*(x(k,i)-m(i,index)+abs(theta_up (i,r,index)))))
% %                         dRum(r) = 0;
% %                     else
% %                         dRum(r) = -drum;
% %                     end
% %                     if theta_low(i,r,index) >= 0
% %                         C = (1/ns)*( b*exp(-b*(x(k,i)-m(i,index)+theta_low(i,r,index))))/(1+exp(-b*(x(k,i)-m(i,index)+theta_low(i,r,index))))^2;
% %                     else
% %                         C = (1/ns)*(-b*exp(-b*(x(k,i)-m(i,index)-theta_low(i,r,index))))/(1+exp(-b*(x(k,i)-m(i,index)-theta_low(i,r,index))))^2;
% %                     end
% %                     if theta_up(i,r,index) >= 0
% %                         D = (1/ns)*( b*exp(-b*(x(k,i)-m(i,index)+theta_up (i,r,index))))/(1+exp(-b*(x(k,i)-m(i,index)+theta_up(i,r,index))))^2;
% %                     else
% %                         D = (1/ns)*(-b*exp(-b*(x(k,i)-m(i,index)-theta_up (i,r,index))))/(1+exp(-b*(x(k,i)-m(i,index)-theta_up(i,r,index))))^2;
% %                     end
% %                 else
% %                     if isnan(exp(-b*(x(k,i)-m(i,index)+abs(theta_low(i,r,index))))) || isinf(exp(-b*(x(k,i)-m(i,index)+abs(theta_low(i,r,index)))))
% %                         dRlm(r) = 0;
% %                     else
% %                         dRlm(r) = drlm;
% %                     end
% %                     if isnan(exp(-b*(x(k,i)-m(i,index)+abs(theta_up (i,r,index))))) || isinf(exp(-b*(x(k,i)-m(i,index)+abs(theta_up (i,r,index)))))
% %                         dRum(r) = 0;
% %                     else
% %                         dRum(r) = drum;
% %                     end
% %                     if theta_low(i,r,index) >= 0
% %                         C = (1/ns)*(-b*exp(-b*(x(k,i)-m(i,index)+theta_low(i,r,index))))/((1+exp(-b*(x(k,i)-m(i,index)+theta_low(i,r,index))))^2);
% %                     else
% %                         C = (1/ns)*( b*exp(-b*(x(k,i)-m(i,index)-theta_low(i,r,index))))/((1+exp(-b*(x(k,i)-m(i,index)-theta_low(i,r,index))))^2);
% %                     end
% %                     if theta_up(i,r,index) >= 0
% %                         D = (1/ns)*(-b*exp(-b*(x(k,i)-m(i,index)+theta_up(i,r,index))))/((1+exp(-b*(x(k,i)-m(i,index)+theta_up(i,r,index))))^2);
% %                     else
% %                         D = (1/ns)*( b*exp(-b*(x(k,i)-m(i,index)-theta_up(i,r,index))))/((1+exp(-b*(x(k,i)-m(i,index)-theta_up(i,r,index))))^2);
% %                     end
% %                 end
% %                 dRldtl(i,r) = prod(Qlw)*C;
% %                 dRudtu(i,r) = prod(Quw)*D;
% %             end
% %             A = (1/ns)*sum(dRlm);
% %             B = (1/ns)*sum(dRum);
%             A=drlm;
%             B=drum;
%             C=drlsigma;
%             D=drusigma;
%             dRldm(i) = prod(Qlw)*A;
%             dRudm(i) = prod(Quw)*B;
%             dRldsigma(i) = prod(Qlw)*C;
%             dRudsigma(i) = prod(Quw)*D;
%         end
%         
%         h1 = [];
%         h2 = [];
%         h3 = [];
% %        h4 = [];
% %        h6 = zeros(I*ns,M);
%         %h7 = zeros(I*ns,M);
%         for o = 1:M
%             % partial derivative of y w.r.t. the weight of winning rule
% %             dydw_low(:,o) = (((((1-qleft (o))*Rl(index))) + (qleft (o)*Ru(index)))/sumrurl)*Xe';            %% DYDWL
% %             dydw_up (:,o) = (((((1-qright(o))*Rl(index))) + (qright(o)*Ru(index)))/sumrurl)*Xe';            %% DYDWU
%               dydc_low(:,o) = q0(o)*Rl(index)/(sum(Rl)+0.000001);
%               dydc_up (:,o) = (1-q0(o))*Ru(index)/(sum(Ru)+0.000001); 
%             % partial derivative of y w.r.t. design factor
% %             dydql(o) = (((-Rl*phi_low(o,:)')) + (Ru*phi_low(o,:)'))/sumrurl;                    %% DYDQL
% %             dydqr(o) = (((-Rl*phi_up (o,:)')) + (Ru*phi_up (o,:)'))/sumrurl;                    %% DYDQR
%              dydq(o) = (Rl*c_low(o,:)')/(sum(Rl)+0.000001)-(Ru*c_up(o,:)')/(sum(Ru)+0.000001);  
%             % partial derivative of yl and yr w.r.t. center, theta_low, and theta_up
%             % the left term
% %             dyldRl(o) = ((((1-qleft(o)) *phi_low(o,index))))/sumrurl - ((((1-qleft (o))*Rl*phi_low(o,:)')) + (qleft (o)*Ru*phi_low(o,:)'))/sumrurl^2;
% %             dyldRu(o) = ((((qleft  (o)) *phi_low(o,index))))/sumrurl - ((((1-qleft (o))*Rl*phi_low(o,:)')) + (qleft (o)*Ru*phi_low(o,:)'))/sumrurl^2;
%               dydRl(o) = q0(o)*((c_low(o,index))/(sum(Rl)+0.000001) - (Rl*(c_low(o,:)')/(sum(Rl)^2+0.000001))) ;
%               dydRu(o) = (1-q0(o))*((c_up(o,index))/(sum(Ru)+0.000001) - (Ru*(c_up(o,:)')/(sum(Ru)^2+0.000001))) ;
%             % the right term
% %             dyrdRl(o) = ((((1-qright(o))*phi_up (o,index))))/sumrurl - ((((1-qright(o))*Rl*phi_up (o,:)')) + (qright(o)*Ru*phi_up (o,:)'))/sumrurl^2;
% %             dyrdRu(o) = ((((qright  (o))*phi_up (o,index))))/sumrurl - ((((1-qright(o))*Rl*phi_up (o,:)')) + (qright(o)*Ru*phi_up (o,:)'))/sumrurl^2;
%             
%             % partial derivative of y w.r.t. center/distance
%             dymdm(:,o) = dydRl(o)*dRldm' + dydRu(o)*dRudm' ;             %% DYDM
%             dydsigma_low(:,o)=dydRl(o)*dRldsigma';
%             dydsigma_up(:,o)=dydRu(o)*dRudsigma';
%             % partial derivative of y w.r.t. lower and upper quantum interval
% %             dymdtl(:,:,o) = (dyldRl(o)*dRldtl) + (dyrdRl(o)*dRldtl);                                                %% DYDTL
% %             dymdtu(:,:,o) = (dyldRu(o)*dRudtu) + (dyrdRu(o)*dRudtu);                                                %% DYDTU
%             
%             h1 = blkdiag(h1,dydc_low(:,o));
%             h2 = blkdiag(h2,dydc_up(:,o));
%              h3 = blkdiag(h3,dydq(:,o));
% %             h4 = blkdiag(h4,dydqr(:,o));
% %             h6(:,o) = reshape(dymdtl(:,:,o),[I*ns 1]);
% %             h7(:,o) = reshape(dymdtu(:,:,o),[I*ns 1]);
%         end
% %         H=[h1;h2;h3;h4;dymdm;h6;h7];
%           H=[h1;h2;dymdm;dydsigma_low;dydsigma_up;h3];
%         
%         %% DEKF updating procedure
%         G            = P(:,:,index)*H/(R+H'*P(:,:,index)*H);
%         P(:,:,index) = (eye(Z)-G*H')*P(:,:,index);
%         theta        = theta + G*e(k,:)';
         %% DUKF updating procedure
        net.K=K;
        net.I=I;
%         net.ns=ns;
        net.m=m;
        net.sigma_low=sigma_low;
        net.sigma_up=sigma_up;
        net.b=b;
        net.omega_low=c_low;
        net.omega_up=c_up;
        net.q0=q0;
%         net.qright=qright;
        net.M=M;
        net.index=index;
        state.X=theta;
        state.P=P(:,:,index);
        state.Qk=Qk;
        state.R=R;
        msmt.Z=z(k,:);
        model1.net=net;
        model1.u=x(k,:);
        model1.msmtf=@(x,net,u)measurement_function(x,net,u);
        [state_C,~]=UKF(state,msmt,model1);
        theta=state_C.X;
        P(:,:,index)=state_C.P;
        
        %% Substitute back the updated parameters
        c_low(:,:,index)=reshape(theta(1:M),[M 1]);
        c_up (:,:,index)= reshape(theta(M+1:2*M),[M 1]);
        nc_up (index)= norm(c_up (:,:,index));
        nc_low(index)= norm(c_low(:,:,index));
%         qleft                = theta(2*M*(I+1)+1:2*M*(I+1)+1+(M-1));
%         qright               = theta(2*M*(I+1)+1+(M-1)+1:2*M*(I+1)+1+2*(M-1)+1);
        m(:,:,index)=theta(2*M+1:2*M+I);
%         theta_low(:,:,index) = reshape(theta(2*M*(I+1)+1+2*(M-1)+1+(I-1)+1+1:2*M*(I+1)+1+2*(M-1)+1+(I-1)+1+1+(I*ns-1)),[I ns]);
%         theta_up(:,:,index)  = reshape(theta(2*M*(I+1)+1+2*(M-1)+1+(I-1)+1+1+(I*ns-1)+1:2*M*(I+1)+1+2*(M-1)+1+(I-1)+1+1+2*(I*ns-1)+1),[I ns]);
%         sigma_low(:,:,index) = diag(min(abs(theta_low(:,:,index)),[],2).*((ns+1)/2)).^2;
%         sigma_up (:,:,index) = diag(min(abs(theta_up (:,:,index)),[],2).*((ns+1)/2)).^2;
         sigma_low(:,:,index)=theta(2*M+I+1:2*M+2*I);
         sigma_up(:,:,index)=theta(2*M+2*I+1:2*M+3*I);
         q0= theta(2*M+3*I+1:end);
        fprintf('The rule no %d is UPDATED around sample %d\n', index, k)
    end

%y(1,:) = z(1,:);
%e(1,:) = 0;

   %% rule growings
        if max(W)<=phi_th && k > 1  %E(K+1) > 0.7*sum(E(1:K)) && k > 1% phi_th 规则增长阈值
            K = K + 1;
            P(:,:,K)  = eye(Z);
            for j = 1:K-1
                P(:,:,j)= P(:,:,j)*(K^2+1)/K^2;%重新调整其他规则的协方差矩阵
            end
            for i=1:I
                Q=(Ql(i,:)+Qu(i,:))/2;
                if max(Q)>puse_th
                    [~,index1]=max(Q,[],2);
                    m(i,:,K)=m(i,index1);
                    sigma_low(i,:,K)=sigma_low(i,index1);
                    sigma_up(i,:,K)=sigma_up(i,index1);
                else
                    m(:,:,K) = x(k,:)';
                    %sigma_up(:,:,K) =0.6*x(k,:)';
                    sigma_up(:,:,K) =1*ones(1,I)';
                    %sigma_low(:,:,K)=0.4*x(k,:)';
                    sigma_low(:,:,K)=0.8*ones(1,I)';
                end
            end
            c_low(:,:,K)=0.1;
            c_up(:,:,K)=0.9;
            grow = 1;
            fprintf('The new rule no %d is FORMED around sample %d\n', K, k)
        else
            grow = 0;
        end
        nrule(k) = K;
    end

    
    
%     if k <= fix_themodel
%         m(:,K+1) = x(k,:)';
%         sigma_up (:,:,K+1) = diag(diag((x(k,:)-center')'*(x(k,:)-center')));
%         sigma_low(:,:,K+1) = 0.7*sigma_up (:,:,K+1);
%         for o = 1:M
%             omega_up (o,:,K+1) = omega_up (o,:,index);
%             omega_low(o,:,K+1) = omega_low(o,:,index);
%         end
%         D_up  = diag(sqrt(sigma_up(:,:,K+1)));
%         D_low = 0.7*D_up;
%         for i = 1:I
%             theta_up (i,:,K+1) = nr*D_up (i)/((ns+1)/2);        %initial quantum interval lower K x ns matrix
%             theta_low(i,:,K+1) = nr*D_low(i)/((ns+1)/2);
%         end
%         nomega_up (K+1)= norm(omega_up (:,:,K+1));
%         nomega_low(K+1)= norm(omega_low(:,:,K+1));
%         nqleft = norm(qleft);
%         nqright = norm(qright);
%         N_up  = zeros(gmm.k,K);
%         N_low = zeros(gmm.k,K);
%         E = zeros(1,K);
        
%         %% calculate the statistical contribution
%         for i=1:K+1
%             n_up  = zeros(1,gmm.k);
%             n_low = zeros(1,gmm.k);
%             for j=1:gmm.k
%                 n_up (j) = exp(-0.5*(m(:,i) - gmm.miu(:,j))'/((sigma_up (:,:,i))/2 + gmm.var(:,:,j))*(m(:,i) - gmm.miu(:,j)));
%                 n_low(j) = exp(-0.5*(m(:,i) - gmm.miu(:,j))'/((sigma_low(:,:,i))/2 + gmm.var(:,:,j))*(m(:,i) - gmm.miu(:,j)));
%             end
%             N_up (:,i) = n_up';
%             N_low(:,i) = n_low';
%             Er = nqright    *nomega_up (i)*((pi)^(I/2)*det(sigma_up (:,:,i))^0.5*N_up (:,i)'*gmm.weight')^(0.5) + ...
%                 (1-nqright)*nomega_low(i)*((pi)^(I/2)*det(sigma_low(:,:,i))^0.5*N_low(:,i)'*gmm.weight')^(0.5);
%             El = nqleft     *nomega_up (i)*((pi)^(I/2)*det(sigma_up (:,:,i))^0.5*N_up (:,i)'*gmm.weight')^(0.5) + ...
%                 (1-nqleft) *nomega_low(i)*((pi)^(I/2)*det(sigma_low(:,:,i))^0.5*N_low(:,i)'*gmm.weight')^(0.5);
%             E(i) = (abs(Er) + abs(El));
%         end
        

    
   
        
%         %% third layer: rule layer
%         Ru(j) = prod(Qu(:,j));
%         Rl(j) = prod(Ql(:,j));
%     end
%     sumrurl = (sum(Ru) + sum(Rl));
    
   
    
    %% fourth layer: output layer
%     Xe = [1,x(k,:)]';
%     for o = 1:M
%         for j = 1:K
%             phi_low(o,j) = omega_low(o,:,j)*Xe;
%             phi_up (o,j) = omega_up (o,:,j)*Xe;
%         end
%     end
   
end
else
%     P(:,:,K) =eye(Z);
    for k=1:N
      for j = 1:K
        for i=1:I
%             for r = 1 : ns
                if x(k,i)>=(m(i,:,j)-sigma_low(i,:,j))&& x(k,i)<= (m(i,:,j)+sigma_low(i,:,j))
%                     yi(r) = 1/(1+exp(-b*(x(k,i)-m(i,j)+abs(theta_low(i,r,j)))));
%                     yu(r) = 1/(1+exp(-b*(x(k,i)-m(i,j)+abs(theta_up (i,r,j)))));
                   Ql(i,j) = (sigma_low(i,:,j)-abs(x(k,i)-m(i,:,j)))/(sigma_low(i,:,j)+0.000001);
                else
                   Ql(i,j)=0;
                end
                if x(k,i)>=(m(i,:,j)-sigma_up(i,:,j))&& x(k,i) <= (m(i,:,j)+sigma_up(i,:,j))
                   Qu(i,j) =(sigma_up(i,:,j)-abs(x(k,i)-m(i,:,j)))/(sigma_up(i,:,j)+0.000001);
                else
                   Qu(i,j)=0;
                end
%                 if x(k,i)>=m(i,:,j)
% %                     yi(r) = 1/(1+exp(-b*(x(k,i)-m(i,j)+abs(theta_low(i,r,j)))));
% %                     yu(r) = 1/(1+exp(-b*(x(k,i)-m(i,j)+abs(theta_up (i,r,j)))));
%                    Ql(i,j) = (sigma_low(i,:,j)-(x(k,i)-m(i,:,j)))/(sigma_low(i,:,j)+0.000001);
%                    Qu(i,j) =(sigma_up(i,:,j)-(x(k,i)-m(i,:,j)))/(sigma_up(i,:,j)+0.000001);
%                 else
%                    Ql(i,j) = (sigma_low(i,:,j)-(m(i,:,j)-x(k,i)))/(sigma_low(i,:,j)+0.000001);
%                    Qu(i,j) =(sigma_up(i,:,j)-(m(i,:,j)-x(k,i)))/(sigma_up(i,:,j)+0.000001);
%                 end
                

%                     if isnan(exp(-b*(x(k,i)-m(i,j)-abs(theta_low(i,r,j))))) || isinf(exp(-b*(x(k,i)-m(i,j)-abs(theta_low(i,r,j)))))
%                         yi(j)=1;
%                     else
%                         yi(r) = exp(-b*(x(k,i)-m(i,j)-abs(theta_low(i,r,j))))/(1+exp(-b*(x(k,i)-m(i,j)-abs(theta_low(i,r,j)))));
%                     end
%                     if isnan(exp(-b*(x(k,i)-m(i,j)-abs(theta_up (i,r,j))))) || isinf(exp(-b*(x(k,i)-m(i,j)-abs(theta_low(i,r,j)))))
%                         yu(j)=1;
%                     else
%                         yu(r) = exp(-b*(x(k,i)-m(i,j)-abs(theta_up (i,r,j))))/(1+exp(-b*(x(k,i)-m(i,j)-abs(theta_up (i,r,j)))));
%                     end
              
            end
%             Ql(i,j) = (1/ns)*sum(yi);
%             Qu(i,j) = (1/ns)*sum(yu);
             Ru(j) = prod(Qu(:,j));
             Rl(j) = prod(Ql(:,j));
             W(j)=Ru(j)+Rl(j)/2;
    end
     %% determine the winning rule
    if k <= fix_themodel
        Ra = 0.5*(Ru+Rl);
        [~,index] = max(Ra(1:K),[],2);
        wr(k) = index;
        c_low_winner = c_low(:,:,index);
        c_winner  = c_up (:,:,index);
        theta = [reshape(c_low_winner,[1 1]);reshape(c_winner,[1 1]);m(:,index);reshape(sigma_low(:,:,index),[I 1]);reshape(sigma_up(:,:,index),[I 1]);q0];        %% parameter to be updated
    end
     for o  = 1:M
%         yl = ((((1-qleft (o))*Rl*phi_low(o,:)')) + (qleft (o)*Ru*phi_low(o,:)'))/sumrurl;
%         yr = ((((1-qright(o))*Rl*phi_up (o,:)')) + (qright(o)*Ru*phi_up (o,:)'))/sumrurl;
         y(k,o)= q0(o)*Rl*c_low(o,:)'/(sum(Rl)+0.000001) + (1-q0(o))*Ru*c_up(o,:)'/(sum(Ru)+0.000001);%% REGRESSION OUTPUT
%        y(k,o)= yl + yr;                           %% REGRESSION OUTPUT
        
        %% Classification Output
        if mode == 1                %% Binary Classification
            if y(k,o) > 0.5
                out(k,o) = 1;
            else
                out(k,o) = 0;
            end
        elseif mode == 2            %% Multiclass Classification
            [~,ww] = max(y(k,:));
            out(k,:) = 0;
            out(k,ww) = 1;
        end
     end
    
    %% calculate error
    e(k,:) = z(k,:) - y(k,:);
    
    %% DEKF
    if k <= fix_themodel %adjust parameters only using training data for no newly fomred rule
%         for i=1:I
%             Qlw = Ql(:,index);
%             Qlw(i) = [];
%             Quw = Qu(:,index);
%             Quw(i) = [];
%             if x(k,i) < m(i,index)
% %                     drlm=-1/(sigma_low(i,:,index)+0.000001);
% %                     drlsigma=(1/(sigma_low(i,:,index)+0.000001))^2*(m(i,index)-x(k,i));
% %                     drum=-1/sigma_up(i,:,index);
% %                     drusigma=(1/(sigma_up(i,:,index)+0.000001))^2*(m(i,index)-x(k,i));
%                     
%                 if x(k,i)>=(m(i,index)-sigma_low(i,:,index))
%                     drlm=-1/(sigma_low(i,:,index)+0.000001);
%                     drlsigma=(1/(sigma_low(i,:,index)+0.000001))^2*(m(i,index)-x(k,i));
%                 else
%                     drlm=0;
%                     drlsigma=0;
%                 end
%                 if x(k,i)>=(m(i,index)-sigma_up(i,:,index))
%                     drum=-1/(sigma_up(i,:,index)+0.000001);
%                    drusigma=(1/(sigma_up(i,:,index)+0.000001))^2*(m(i,index)-x(k,i));
%                 else
%                     drum=0;
%                     drusigma=0;
%                 end
%             else
% %                     drlm=1/sigma_low(i,:,index);
% %                     drlsigma=(1/(sigma_low(i,:,index)+0.000001))^2*(x(k,i)-m(i,index));
% %                     drum=1/sigma_up(i,:,index);
% %                     drusigma=(1/(sigma_up(i,:,index)+0.000001))^2*(x(k,i)-m(i,index));
% 
% %             end
%                 if x(k,i)<(m(i,index)+sigma_low(i,:,index))
%                     drlm=1/sigma_low(i,:,index);
%                     drlsigma=(1/(sigma_low(i,:,index)+0.000001))^2*(x(k,i)-m(i,index));
%                 else
%                     drlm=0;
%                     drlsigma=0;
%                 end
%                 if x(k,i)<(m(i,index)+sigma_up(i,:,index))
%                     drum=1/sigma_up(i,:,index);
%                     drusigma=(1/(sigma_up(i,:,index)+0.000001))^2*(x(k,i)-m(i,index));
%                 else
%                     drum=0;
%                     drusigma=0;
%                 end
%             end 
% %             for r = 1 : ns
% %                 drlm = (b*exp(-b*(x(k,i)-m(i,index)+abs(theta_low(i,r,index)))))/(1+exp(-b*(x(k,i)-m(i,index)+abs(theta_low(i,r,index)))))^2;
% %                 drum = (b*exp(-b*(x(k,i)-m(i,index)+abs(theta_up (i,r,index)))))/(1+exp(-b*(x(k,i)-m(i,index)+abs(theta_up (i,r,index)))))^2;
% %                 if x(k,i) <= m(i,index)
% %                     if isnan(exp(-b*(x(k,i)-m(i,index)+abs(theta_low(i,r,index))))) || isinf(exp(-b*(x(k,i)-m(i,index)+abs(theta_low(i,r,index)))))
% %                         dRlm(r) = 0;
% %                     else
% %                         dRlm(r) = -drlm;
% %                     end
% %                     if isnan(exp(-b*(x(k,i)-m(i,index)+abs(theta_up (i,r,index))))) || isinf(exp(-b*(x(k,i)-m(i,index)+abs(theta_up (i,r,index)))))
% %                         dRum(r) = 0;
% %                     else
% %                         dRum(r) = -drum;
% %                     end
% %                     if theta_low(i,r,index) >= 0
% %                         C = (1/ns)*( b*exp(-b*(x(k,i)-m(i,index)+theta_low(i,r,index))))/(1+exp(-b*(x(k,i)-m(i,index)+theta_low(i,r,index))))^2;
% %                     else
% %                         C = (1/ns)*(-b*exp(-b*(x(k,i)-m(i,index)-theta_low(i,r,index))))/(1+exp(-b*(x(k,i)-m(i,index)-theta_low(i,r,index))))^2;
% %                     end
% %                     if theta_up(i,r,index) >= 0
% %                         D = (1/ns)*( b*exp(-b*(x(k,i)-m(i,index)+theta_up (i,r,index))))/(1+exp(-b*(x(k,i)-m(i,index)+theta_up(i,r,index))))^2;
% %                     else
% %                         D = (1/ns)*(-b*exp(-b*(x(k,i)-m(i,index)-theta_up (i,r,index))))/(1+exp(-b*(x(k,i)-m(i,index)-theta_up(i,r,index))))^2;
% %                     end
% %                 else
% %                     if isnan(exp(-b*(x(k,i)-m(i,index)+abs(theta_low(i,r,index))))) || isinf(exp(-b*(x(k,i)-m(i,index)+abs(theta_low(i,r,index)))))
% %                         dRlm(r) = 0;
% %                     else
% %                         dRlm(r) = drlm;
% %                     end
% %                     if isnan(exp(-b*(x(k,i)-m(i,index)+abs(theta_up (i,r,index))))) || isinf(exp(-b*(x(k,i)-m(i,index)+abs(theta_up (i,r,index)))))
% %                         dRum(r) = 0;
% %                     else
% %                         dRum(r) = drum;
% %                     end
% %                     if theta_low(i,r,index) >= 0
% %                         C = (1/ns)*(-b*exp(-b*(x(k,i)-m(i,index)+theta_low(i,r,index))))/((1+exp(-b*(x(k,i)-m(i,index)+theta_low(i,r,index))))^2);
% %                     else
% %                         C = (1/ns)*( b*exp(-b*(x(k,i)-m(i,index)-theta_low(i,r,index))))/((1+exp(-b*(x(k,i)-m(i,index)-theta_low(i,r,index))))^2);
% %                     end
% %                     if theta_up(i,r,index) >= 0
% %                         D = (1/ns)*(-b*exp(-b*(x(k,i)-m(i,index)+theta_up(i,r,index))))/((1+exp(-b*(x(k,i)-m(i,index)+theta_up(i,r,index))))^2);
% %                     else
% %                         D = (1/ns)*( b*exp(-b*(x(k,i)-m(i,index)-theta_up(i,r,index))))/((1+exp(-b*(x(k,i)-m(i,index)-theta_up(i,r,index))))^2);
% %                     end
% %                 end
% %                 dRldtl(i,r) = prod(Qlw)*C;
% %                 dRudtu(i,r) = prod(Quw)*D;
% %             end
% %             A = (1/ns)*sum(dRlm);
% %             B = (1/ns)*sum(dRum);
%             A=drlm;
%             B=drum;
%             C=drlsigma;
%             D=drusigma;
%             dRldm(i) = prod(Qlw)*A;
%             dRudm(i) = prod(Quw)*B;
%             dRldsigma(i) = prod(Qlw)*C;
%             dRudsigma(i) = prod(Quw)*D;
%         end
%         
%         h1 = [];
%         h2 = [];
%         h3 = [];
% %        h4 = [];
% %        h6 = zeros(I*ns,M);
%         %h7 = zeros(I*ns,M);
%         for o = 1:M
%             % partial derivative of y w.r.t. the weight of winning rule
% %             dydw_low(:,o) = (((((1-qleft (o))*Rl(index))) + (qleft (o)*Ru(index)))/sumrurl)*Xe';            %% DYDWL
% %             dydw_up (:,o) = (((((1-qright(o))*Rl(index))) + (qright(o)*Ru(index)))/sumrurl)*Xe';            %% DYDWU
%               dydc_low(:,o) = q0(o)*Rl(index)/(sum(Rl)+0.000001);
%               dydc_up (:,o) = (1-q0(o))*Ru(index)/(sum(Ru)+0.000001); 
%             % partial derivative of y w.r.t. design factor
% %             dydql(o) = (((-Rl*phi_low(o,:)')) + (Ru*phi_low(o,:)'))/sumrurl;                    %% DYDQL
% %             dydqr(o) = (((-Rl*phi_up (o,:)')) + (Ru*phi_up (o,:)'))/sumrurl;                    %% DYDQR
%              dydq(o) = (Rl*c_low(o,:)')/(sum(Rl)+0.000001)-(Ru*c_up(o,:)')/(sum(Ru)+0.000001);  
%             % partial derivative of yl and yr w.r.t. center, theta_low, and theta_up
%             % the left term
% %             dyldRl(o) = ((((1-qleft(o)) *phi_low(o,index))))/sumrurl - ((((1-qleft (o))*Rl*phi_low(o,:)')) + (qleft (o)*Ru*phi_low(o,:)'))/sumrurl^2;
% %             dyldRu(o) = ((((qleft  (o)) *phi_low(o,index))))/sumrurl - ((((1-qleft (o))*Rl*phi_low(o,:)')) + (qleft (o)*Ru*phi_low(o,:)'))/sumrurl^2;
%               dydRl(o) = q0(o)*((c_low(o,index))/(sum(Rl)+0.000001) - (Rl*(c_low(o,:)')/(sum(Rl)^2+0.000001))) ;
%               dydRu(o) = (1-q0(o))*((c_up(o,index))/(sum(Ru)+0.000001) - (Ru*(c_up(o,:)')/(sum(Ru)^2+0.000001))) ;
%             % the right term
% %             dyrdRl(o) = ((((1-qright(o))*phi_up (o,index))))/sumrurl - ((((1-qright(o))*Rl*phi_up (o,:)')) + (qright(o)*Ru*phi_up (o,:)'))/sumrurl^2;
% %             dyrdRu(o) = ((((qright  (o))*phi_up (o,index))))/sumrurl - ((((1-qright(o))*Rl*phi_up (o,:)')) + (qright(o)*Ru*phi_up (o,:)'))/sumrurl^2;
%             
%             % partial derivative of y w.r.t. center/distance
%             dymdm(:,o) = dydRl(o)*dRldm' + dydRu(o)*dRudm' ;             %% DYDM
%             dydsigma_low(:,o)=dydRl(o)*dRldsigma';
%             dydsigma_up(:,o)=dydRu(o)*dRudsigma';
%             % partial derivative of y w.r.t. lower and upper quantum interval
% %             dymdtl(:,:,o) = (dyldRl(o)*dRldtl) + (dyrdRl(o)*dRldtl);                                                %% DYDTL
% %             dymdtu(:,:,o) = (dyldRu(o)*dRudtu) + (dyrdRu(o)*dRudtu);                                                %% DYDTU
%             
%             h1 = blkdiag(h1,dydc_low(:,o));
%             h2 = blkdiag(h2,dydc_up(:,o));
%              h3 = blkdiag(h3,dydq(:,o));
% %             h4 = blkdiag(h4,dydqr(:,o));
% %             h6(:,o) = reshape(dymdtl(:,:,o),[I*ns 1]);
% %             h7(:,o) = reshape(dymdtu(:,:,o),[I*ns 1]);
%         end
% %         H=[h1;h2;h3;h4;dymdm;h6;h7];
%           H=[h1;h2;dymdm;dydsigma_low;dydsigma_up;h3];
%         
%         %% DEKF updating procedure
%         G            = P(:,:,index)*H/(R+H'*P(:,:,index)*H);
%         P(:,:,index) = (eye(Z)-G*H')*P(:,:,index);
%         theta        = theta + G*e(k,:)';
                %% DCKF updating procedure
        net.K=K;
        net.I=I;
%         net.ns=ns;
        net.m=m;
        net.sigma_low=sigma_low;
        net.sigma_up=sigma_up;
        net.b=b;
        net.omega_low=c_low;
        net.omega_up=c_up;
        net.q0=q0;
%         net.qright=qright;
        net.M=M;
        net.index=index;
        state.X=theta;
        state.P=P(:,:,index);
        state.Qk=Qk;
        state.R=R;
        msmt.Z=z(k,:);
        model1.net=net;
        model1.u=x(k,:);
        model1.msmtf=@(x,net,u)measurement_function(x,net,u);
        [state_C,~]=UKF(state,msmt,model1);
        theta=state_C.X;
        P(:,:,index)=state_C.P;
        %% Substitute back the updated parameters
        c_low(:,:,index)=reshape(theta(1:M),[M 1]);
        c_up (:,:,index)= reshape(theta(M+1:2*M),[M 1]);
        nc_up (index)= norm(c_up (:,:,index));
        nc_low(index)= norm(c_low(:,:,index));
%         qleft                = theta(2*M*(I+1)+1:2*M*(I+1)+1+(M-1));
%         qright               = theta(2*M*(I+1)+1+(M-1)+1:2*M*(I+1)+1+2*(M-1)+1);
        m(:,:,index)=theta(2*M+1:2*M+I);
%         theta_low(:,:,index) = reshape(theta(2*M*(I+1)+1+2*(M-1)+1+(I-1)+1+1:2*M*(I+1)+1+2*(M-1)+1+(I-1)+1+1+(I*ns-1)),[I ns]);
%         theta_up(:,:,index)  = reshape(theta(2*M*(I+1)+1+2*(M-1)+1+(I-1)+1+1+(I*ns-1)+1:2*M*(I+1)+1+2*(M-1)+1+(I-1)+1+1+2*(I*ns-1)+1),[I ns]);
%         sigma_low(:,:,index) = diag(min(abs(theta_low(:,:,index)),[],2).*((ns+1)/2)).^2;
%         sigma_up (:,:,index) = diag(min(abs(theta_up (:,:,index)),[],2).*((ns+1)/2)).^2;
         sigma_low(:,:,index)=theta(2*M+I+1:2*M+2*I);
         sigma_up(:,:,index)=theta(2*M+2*I+1:2*M+3*I);
         q0= theta(2*M+3*I+1:end);
        fprintf('The rule no %d is UPDATED around sample %d\n', index, k)
    end
    end
%y(1,:) = z(1,:);
%e(1,:) = 0;  
end
end
network.I = I;
network.miu = m(:,1:K);
% network.ns = ns;
network.b = b;
% network.theta_up = theta_up(:,:,1:K);
% network.theta_low = theta_low(:,:,1:K);
network.c_up = c_up(:,:,1:K);
network.c_low = c_low(:,:,1:K);
network.sigma_low = sigma_low(:,:,1:K);
network.sigma_up = sigma_up(:,:,1:K);
network.q0 = q0;
% network.qleft = qleft;
% network.qright = qright;
rule.nrule = nrule;
rule.K = K;
rule.wr = wr;
disp('eT2TFNN: finished');
time = toc;
performance.time = time;
system.network=network;
system.rule=rule;
system.performance=performance;

%{
%% Performance measurement
if mode == 3
    if M == 1
        MSEtrain = sum(e(1:fix_themodel).^2)/(fix_themodel);
        RMSEtrain = sqrt(MSEtrain);
        NDEItrain = RMSEtrain/std(z(1:fix_themodel));
        MSEtest = sum(e(fix_themodel+1:end).^2)/(N-fix_themodel);
        RMSEtest = sqrt(MSEtest);
        NDEItest = RMSEtest/std(z(fix_themodel+1:end));
        MSE = sum(e.^2)/N;
        RMSE = sqrt(MSE);
        NDEI = RMSE/std(z);
        remark = {'Number of data','MSE','RMSE','NDEI'};
        location1 = [fix_themodel MSEtrain RMSEtrain NDEItrain];
        location2 = [N-fix_themodel MSEtest RMSEtest NDEItest];
        location3 = [N MSE RMSE NDEI];
        T = table;
        T.Remark = remark';
        T.Training = location1';
        T.Validation = location2';
        T.Total = location3';
        disp(T);
        performance.RMSE_training = RMSEtrain;
        performance.NDEI_training = NDEItrain;
        performance.RMSE_validation = RMSEtest;
        performance.NDEI_validation = NDEItest;
    elseif M >= 2
        for o = 1:M
            MSEtrain = sum(e(1:fix_themodel,o).^2)/(fix_themodel);
            RMSEtrain = sqrt(MSEtrain);
            NDEItrain = RMSEtrain/std(z(1:fix_themodel,o));
            MSEtest = sum(e(fix_themodel+1:end,o).^2)/(N-fix_themodel);
            RMSEtest = sqrt(MSEtest);
            NDEItest = RMSEtest/std(z(fix_themodel+1:end,o));
            MSE = sum(e(:,o).^2)/N;
            RMSE = sqrt(MSE);
            NDEI = RMSE/std(z(:,o));
            remark = {'Number of data','MSE','RMSE','NDEI'};
            location1 = [fix_themodel MSEtrain RMSEtrain NDEItrain];
            location2 = [N-fix_themodel MSEtest RMSEtest NDEItest];
            location3 = [N MSE RMSE NDEI];
            T = table;
            T.Remark = remark';
            T.Training = location1';
            T.Validation = location2';
            T.Total = location3';
            fprintf('Output %d\n',o)
            disp(T);
            performance.RMSE_training(1,o) = RMSEtrain;
            performance.NDEI_training(1,o) = NDEItrain;
            performance.RMSE_validation(1,o) = RMSEtest;
            performance.NDEI_validation(1,o) = NDEItest;
        end
    end
    T2 = table;
    T2.Rule = K;
    T2.Computation_Time = time;
    disp(T2);
elseif mode == 1 || mode == 2
    count=0;
    for k=1:fix_themodel
        if z(k,:) == y(k,:)
            count = count+1;
        end
    end
    classification_rate_training = count/fix_themodel;
    count1=0;
    for k = fix_themodel+1:N
        if z(k,:) == y(k,:)
            count1 = count1+1;
        end
    end
    classification_rate_validation = count1/(N-fix_themodel);
    remark = {'Number of data','Classification rate'};
    location1 = [fix_themodel classification_rate_training];
    location2 = [N-fix_themodel classification_rate_validation];
    T = table;
    T.Remark = remark';
    T.Training = location1';
    T.Validation = location2';
    disp(T);
    T2 = table;
    T2.Rule = K;
    T2.Computation_Time = time;
    disp(T2);
    performance.classification_rate_training = classification_rate_training;
    performance.classification_rate_validation = classification_rate_validation;
end
%}
