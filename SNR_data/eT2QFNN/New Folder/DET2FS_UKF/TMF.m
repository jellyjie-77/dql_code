function [y, net]=TMF(net,u,~)
k=1;
x=u;
K=net.K;
I=net.I;
m=net.m;
sigma_low=net.sigma_low;
sigma_up=net.sigma_up;
b=net.b;
c_low=net.omega_low;
c_up=net.omega_up;
q0=net.q0;
%net.qright=qright;
M=net.M;
index=net.index;
alpha=net.alpha;
c_low(:,:,index)=reshape(alpha(1:M),[M 1]);
c_up (:,:,index)= reshape(alpha(M+1:2*M),[M 1]);
m(:,:,index)=alpha(2*M+1:2*M+I);
sigma_low(:,:,index)=alpha(2*M+I+1:2*M+2*I);
sigma_up(:,:,index)=alpha(2*M+2*I+1:2*M+3*I);
q0= alpha(2*M+3*I+1:end);
%% second layer: TMF layer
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
         end
     for o  = 1:M
%         yl = ((((1-qleft (o))*Rl*phi_low(o,:)')) + (qleft (o)*Ru*phi_low(o,:)'))/sumrurl;
%         yr = ((((1-qright(o))*Rl*phi_up (o,:)')) + (qright(o)*Ru*phi_up (o,:)'))/sumrurl;
         y(k,o)= q0(o)*Rl*c_low(o,:)'/(sum(Rl)+0.000001) + (1-q0(o))*Ru*c_up(o,:)'/(sum(Ru)+0.000001);%% REGRESSION OUTPUT
%        y(k,o)= yl + yr;                           %% REGRESSION OUTPUT
     end